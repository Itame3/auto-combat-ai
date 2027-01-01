--[[
    Auto Combat AI - tactics module                                              version 1.15.0

    Our own module (not part of AI General 3). It runs after auto_combat_ai_main.lua (battle mod
    files load in alphabetical order) and works on the units the player gave to the AI
    (auto_combat_ai.ai_list). The AI planner stays in charge of every unit.

    What it adds, whenever the player ATTACKS (settlement assault or field battle):
      * attack plan: the player alliance's AI is told to attack (force_ai_plan_type_attack);
        AI General 3 never gives its planner an objective.
      * assistant: a delegated unit idle for a while (no melee, no target), or that has not moved
        `still_radius` metres for a while without engaging anything (some units the AI leaves
        behind are never reported idle), gets ONE order towards a target chosen to keep the army
        together (nearest + distance to the army centre, enemies already fighting us first, good
        matchups, 1 to 3 attackers per target), then is handed straight back to the AI.
      * control repair: if the hand-back left the unit with the player instead of the AI, it is
        removed from the native planner and added again.
    Sieges use short delays; field battles use longer ones (an idle unit there may be a reserve).

    History: the same logic, written for AI Army Control as a local fix (aac_siege_fix v1.4-1.9),
    turned a siege with no victory in 600 s into victories at 454-530 s.

    Settings: aca_tactics.settings (MCT options come later). run_e2e.ps1 sets
    _G.auto_combat_ai_mode = "assist" | "plan" | "observe" and turns the battle log on.
]]

if not auto_combat_ai or not aca_util then return; end;   -- tutorial, replay, or main not loaded
if aca_tactics then return; end;

aca_tactics = {
    version = "1.15.0",
    mode = "assist",              -- assist | plan | observe | off (read again at battle start)
    settings = {
        tick_ms = 2000,
        siege_idle_ms = 8000,         -- idle this long before a nudge (siege)
        siege_still_ms = 15000,       -- or: not engaging and not moved still_radius for this long (8000 rejected
                                      -- 17/12: sieges 5/6 against 6/6)
        field_idle_ms = 20000,        -- the same in field battles
        field_still_ms = 30000,
        assist_field = true,          -- help in field battles too
        assist_defence = true,        -- help in field battles the player defends, once the fight is near
        aim_infantry = true,          -- T285, field battles: until the first melee the artillery shoots the enemy's biggest infantry
                                      -- unit in its range. The game had it shoot the necrosphinx. Bench 29/12, monster army, seeds
                                      -- 0 to 7: 8 won and 62 units kept of 128, 7 and 40 without; 57 to 114 killed before the
                                      -- contact, 0 or 1 without. Halting the army at 270 m to shoot longer: 4 won, 14 kept
        aim_monster_men = 4,          -- ...only if the enemy has a "_mon_" unit of this many men or fewer (T291, 30/12)
        defence_engage_range = 120,   -- defending: an enemy this close means the fight has come
        defence_help_range = 150,     -- defending: or one of our units fighting this close
        assist_siege_defence = true,  -- also in settlement battles the player defends (T159: units
                                      -- left to AI General 3's defence stood still at a herdstone)
        siege_defence_engage_range = 60, -- settlement defence: shorter, so walls are not left early
        siege_defence_help_range = 80,
        duel_pause = true,            -- no order while a Single Combat! duel stops the armies (T160)
        duel_answer = false,          -- EXPERIMENTAL (T160b): accept a Single Combat! challenge for the
        duel_accept_share = 0.55,     -- player when one of ours has at least this share of the pair
        build_defences = true,        -- settlement defence, army with the AI: towers and barricades in deployment (T161)
        skip_wavering = true,         -- no nudge for a wavering unit (T167)
        auto_start_battle = false,    -- option auto_start_battle (T179): no click to end the deployment
        auto_start_ms = 8000,         -- battle time between the start button's appearance and the click
        auto_start_build_ms = 40000,  -- the same while the defences are still being built
        build_tick_ms = 1000,         -- one purchase per tick
        build_max_slots = 60,
        build_min_share = 0.75,       -- share of the standing army with the AI before supplies are spent
        build_in_fight = true,        -- keep buying during the fight (owner's report, 03/12)
        build_rescan_ms = 20000,      -- in the fight: the build spots read again this often
        siege_firing_detection = false, -- sieges: re-ordering firing artillery helped the breach
        cycle_charge = true,          -- field battles: cavalry bogged down in melee pulls back, then charges again
                                      -- (3 field battles: 324 s and 13/16 on average, against 441 s and 11.7
                                      -- without it, and no bad run; sieges not measured, so field only)
        cycle_after_ms = 12000,       -- in melee this long
        cycle_distance = 70,          -- metres to pull back
        cycle_cooldown_ms = 30000,
        cycle_min_hp = 0.35,          -- not with a unit about to break
        large_men_share = 0.25,       -- is_large: infantry with at most this share of the biggest infantry's men
        rest_near = 60,               -- a unit held for the wave goes back to the AI when an enemy comes this close (or in melee)
        -- T118 (reported on AI General 3 and AI Army Control): a unit chasing a routing enemy while
        -- others of ours still fight is sent back to an enemy still standing. Off until measured.
        no_chase = false,
        chase_ms = 8000,              -- on a routing target this long before the order
        -- T165: attacking walls, shooters, cavalry, monsters and fast infantry wait at the start until
        -- the melee infantry reaches the walls (in 6 sieges the first units in melee, alone for one or
        -- two minutes, were most of the losses). On since 1.8.0 with siege_push and siege_gates.
        siege_wave = true,
        wave_min_line = 4,            -- melee infantry units needed to lead the assault
        wave_share = 0.5,             -- they go once this share of the infantry is
        wave_near = 100,              -- this close to an enemy (metres)
        wave_max_ms = 240000,         -- or after this long
        wave_fast = 1.3,              -- infantry this much faster than the median one waits too
        field_objective = true,       -- field, whole army with the AI: CA's native planner marches on the enemy army
        field_objective_min_ratio = 0.75, -- ...only when the enemy has at least this share of our strength
        field_objective_ambush = true,    -- ...but always in an ambush (T238, perforin 17/12: units chasing at an
                                      -- angle; bench ambush 3/3 both ways, 239-275 s against 280 s, idle unit
                                      -- seconds about 25 against 538, all units kept). Caught in an ambush, our
                                      -- army attacks too (the attack plan, as defence_attack_ratio): bench
                                      -- ambushed 27 enemy units, 1, 2 and 10 left standing against 13, 14 and 22
                                      -- (FORCES ratio at the first try). Against a much weaker enemy the march
                                      -- cost units: ratio 0.61-0.67, 15.3/16 kept without it against 11.7/16;
                                      -- 0.81-0.94 (cavalry, monsters) it turned two defeats into victories
        objective_min_share = 0.75,   -- share of the army that must be with the AI for an army objective
                                      -- (measured: lord kept by the player, 15/16 with the AI, same result as 16/16)
        objective_hysteresis = 0.1,   -- once given, kept until the share falls this much lower (no churn)
        objective_renew_melee = 0.7,  -- attack objective given again once this share of the army is in melee
                                      -- (as measured: given again in full melee, 12 of 16 units)
        objective_renew_min_ms = 15000, -- and when CA's target is gone, at most this often
        -- T282: a field defender without a line to hold attacks with the whole army (plan and march) instead
        -- of waiting, where the game's AI sends its units in one by one: when our melee infantry units are at
        -- most this share of the enemy's (0: off), the enemy's strength at most defence_attack_ratio of ours
        -- (the FORCES ratio; 0.56 to 0.68 measured), most of our shooters reach no further than
        -- defence_attack_range metres, they are a third of our units and those are defence_attack_units at
        -- most (9 and 10 measured). Small armies on the bench, 28-29/12, victories attacking against
        -- waiting: 90 m shooters 11/15 against 0/15 (the Changeling), 4/12 and 2/12 (Iron Hail Gunners),
        -- 3/3 and 4/4 (Blunderbusses); longer ranges gain nothing (Skaven 7/12 and 7/12, Wood Elves 6/13
        -- and 7/14). An army with a line loses units by it (Nagash 36/48 kept instead of 46)
        defence_attack_line = 0.5,
        defence_attack_ratio = 0.85,
        defence_attack_range = 100,
        defence_attack_units = 12,
        control_guard = true,         -- a delegated unit left with the player for a while goes back to the AI
        control_guard_ms = 2500,
        control_guard_cooldown_ms = 6000,
        siege_push = true,            -- (T245, on since 1.8.0) sieges we attack: a unit that comes no closer to the enemy
                                      -- (out of melee, not firing) gets an order the script keeps (T.keep) until it fights
        push_stall_ms = 30000,        -- no closer for this long (19 Empire sieges: half of the army mills about 115 m in
                                      -- front of the open gate for minutes, and an ordinary order does not send it in)
        push_progress = 15,           -- metres: closer by this much is progress
        push_max_ms = 180000,         -- at most this long, then back to the AI
        push_blocked_ms = 20000,      -- or this long without a step: another target next time
        push_shoot_near = 60,         -- a shooter walks to this close of its target (metres): sent to attack an enemy "in
                                      -- range" behind a wall, it stood there without a shot
        siege_gates = true,           -- (T247, on since 1.8.0) sieges we attack: when a unit that does not climb has no enemy it
                                      -- can walk to (walls still closed), and for artillery the walls keep silent: it
                                      -- breaks the nearest gate
        gate_max_ms = 300000,         -- the script keeps a unit on a gate at most this long (one lord alone needed 180 s)
        gate_idle_ms = 40000,         -- or this long without any damage to the gate: not again for avoid_ms
        still_radius = 5,             -- metres
        melee_range = 25,             -- a melee unit this close to its target is engaging it
        cooldown_ms = 12000,          -- minimum time between two nudges of the same unit
        reattach_ms = 1500,           -- control repair check after a hand-back
        centre_weight = 0.5,          -- target choice: distance + half the distance to the army centre
        help_bonus = 60,              -- bonus (metres) for enemies already in melee...
        help_range = 250,             -- ...within this distance
        match_bonus = 40,             -- good matchup bonus (metres)
        art_character_penalty = 80,   -- T207: artillery avoids lords and heroes (one entity, often missed).
                                      -- Bench 08/12, dwarfs siege, 3 seeds: our artillery orders on lords
                                      -- 7/71 at 0, 0/74 at 80; 3/3 victories both; mean 511 s at 0, 484 s at 80;
                                      -- kept 48 at 0, 46 at 80
        focus_bonus = 15,             -- per friendly unit already attacking that enemy...
        focus_max = 4,                -- ...up to three attackers (no bonus from the fourth)
        hidden_ranged_penalty = 100,  -- shooters prefer targets they can see
        ranged_friendly_fire_care = true, -- field: shooters prefer enemies not in melee (no friendly fire)
        siege_friendly_fire_care = false, -- sieges: off. Nearly every enemy on the walls is in melee with
                                      -- our troops, and shooters sent far away stopped supporting the
                                      -- assault: seeds 1 and 2, 570 s 11/16 and 588 s 10/16 without it,
                                      -- against 735 s 9/16 and 749 s 6/16 with it
        ranged_melee_penalty = 60,    -- metres added to an enemy in melee, for shooters
        clear_shot = false,           -- T265, field, player's option (off: as many victories, fewer units kept against cavalry, D044): shots at an enemy our units fight kill our own men: the shooter
                                      -- is sent at a free enemy; without one artillery holds its fire, the others
                                      -- only if they kill as many of ours as of theirs...
        clear_window_ms = 30000,      -- ...in this time
        clear_radius_art = 30,        -- a target is clear with none of our units this close (metres): explosions...
        clear_radius = 12,            -- ...and bullets
        firing_detection = true,      -- a unit whose ammunition goes down is firing (not stuck)
        firing_window_ms = 20000,     -- ammunition went down this recently: the unit is firing
        avoid_unreachable = true,     -- field battles: try another target after a failed order
        no_progress_radius = 10,      -- moved less than this since the last order: target not reachable
        failed_target_penalty = 150,  -- metres added to a target the unit could not reach...
        avoid_ms = 60000,             -- ...for this long
        siege_centre_weight = 0.5,    -- centre_weight in sieges (higher: tighter assault)
        protect_heroes = true,        -- a hurt lord/hero fighting away from the army falls back
        protect_hp = 0.3,             -- below this share of hit points
        lord_join_ms = 15000,         -- (T218, on by default since 10/12) field battles: a lord or hero out of
                                      -- the melee this long while our units fight next to it is sent in (0: off).
                                      -- Bench 10/12, 15 s against off: mixed 6/6 both (mean 389 s against 428 s),
                                      -- cavalry 6/6 both (78/96 units kept against 71/96), monsters 7/8 against 5/8.
                                      -- Bench 09/12, monsters: Nagash 3-6 m from the enemy, no melee until
                                      -- 345-375 s in the 3 lost seeds, in melee at 227 s in the best win
        lord_join_range = 60,         -- ...our units in melee within this distance (metres)
        lord_join_min = 2,            -- ...at least this many of them
        lord_join_hp = 0.5,           -- ...and the lord above this share of hit points
        protect_min_distance = 40,    -- and farther than this from the army centre (metres)
        protect_cooldown_ms = 30000,
        state_every_ticks = 5,        -- army summary every 10 s
        units_every_ticks = 15,       -- one line per unit every 30 s
        write_log = false,
        log_file = "auto_combat_ai_log.txt",
        cpu_slow_ms = 5,              -- ticks slower than this are counted (cpu= .../...ms slow=n): os.clock is
                                      -- wall time in the game (Windows), so a rare 10-23 ms tick can be the
                                      -- thread being paused, not our work; the count tells rare from regular
        log_flush_ticks = 5,          -- the log file is written every 5 ticks (10 s), and when the battle ends
        log_flush_lines = 200,        -- or as soon as this many lines wait
        multiplayer = false,          -- tactics and army abilities in multiplayer battles (untested)
        debug_toggle_lord = false,    -- bench only (T234): the toggle test takes the lord instead
        debug_toggle_test = false,    -- bench only (T206): takes 4 units from the AI, gives them back,
                                      -- logs their control state (TOGGLE lines)
        winds_drop_min = 1,           -- winds of magic falling at least this much in a tick: spells cast
    },
    active = false,
    state = nil,
};

local T = aca_tactics;
local S = T.settings;
local TICK_PROCESS = "aca_tactics_tick";

---------------------------------------------------------------------------------------------
-- logging
---------------------------------------------------------------------------------------------

local log_started = false;
local log_file_open_mode = "a";   -- "w": this battle has written nothing yet, its first write replaces the last battle's file
local log_buffer = {};
local early_errors = {};         -- errors logged before the battle's start line: written after it
local log_handle = nil;   -- kept open between writes (see T.flush_log)

local function now_ms()
    local ok, result = pcall(function() return bm:time_elapsed_ms(); end);
    return ok and result or 0;
end;

local function cpu_clock()
    if os and os.clock then
        local ok, t = pcall(os.clock);
        if ok and type(t) == "number" then return t; end;
    end;
    return nil;
end;

-- Lines are kept in memory and written every log_flush_ticks ticks (T.flush_log): the file was
-- opened for every line (up to 20 per tick), and the slowest ticks measured in real battles (200
-- to 850 ms) were in that writing: measured apart since, the tick itself stays under 3 ms while
-- one write took 726 ms (disk or antivirus), so the file is opened as rarely as possible.
-- T252: with the option off, the lines wait in memory for one write when the battle ends (or an *_ERROR line comes), so a
-- player's report always has a log. The unit lines (UNIT, FOES), about two thirds of the file, stay for the option.
function T.log(msg, reset)
    local line = string.format("[%7.1fs] %s", now_ms() / 1000, tostring(msg));
    if out then pcall(out, ">>> Auto Combat AI tactics >>> " .. line); end;
    if not (io and io.open) then return; end;
    if reset then
        log_buffer, early_errors = early_errors, {};
        T.close_log();
        log_file_open_mode = "a";
        -- the date tells a report from an older battle's file (a crash or a closed game leaves that one in place)
        local ok, date = pcall(function() return os.date("%Y-%m-%d %H:%M"); end);
        if ok and date then line = line .. " date=" .. date; end;
        if not S.write_log then
            table.insert(log_buffer, 1, line);
            log_started, log_file_open_mode = true, "w";
            return;
        end;
        log_started = false;   -- a failed open must not append this battle to the previous one's file
        pcall(function()
            local f = io.open(S.log_file, "w");
            if f then
                f:write(line, "\n");
                f:close();
                log_started = true;
            end;
        end);
        return;
    end;
    local is_error = string.find(line, "_ERROR");
    if not log_started then
        if is_error and #early_errors < 20 then table.insert(early_errors, line); end;
        return;
    end;
    table.insert(log_buffer, line);
    if is_error or #log_buffer >= S.log_flush_lines then T.flush_log(is_error); end;
end;

-- Writes the buffered lines (one file open); its own cost is measured apart from the tick's.
-- `now`: also with the option off (end of the battle, *_ERROR line).
function T.flush_log(now)
    if #log_buffer == 0 or not (S.write_log or now) then return; end;
    local lines = log_buffer;
    log_buffer = {};
    local t0 = cpu_clock();
    -- The file stays open between writes and is only flushed: opening and closing it every 10 s
    -- still cost up to 821 ms at times (reproducible bench, 01/12: log=24/821 ms), most likely the
    -- antivirus scanning the file at each close, and the game stands still meanwhile. Closed at
    -- the end of the battle (T.close_log).
    local ok = pcall(function()
        if not log_handle then log_handle = io.open(S.log_file, log_file_open_mode); end;
        if not log_handle and log_file_open_mode == "w" then log_buffer = lines; end;   -- locked: tried again at the next write
        if log_handle then
            log_file_open_mode = "a";
            for i = 1, #lines do log_handle:write(lines[i], "\n"); end;
            log_handle:flush();
        end;
    end);
    if not ok then T.close_log(); end;
    local t1 = cpu_clock();
    if t0 and t1 then
        local w = T.log_writes or { count = 0, total = 0, max = 0 };
        local ms = (t1 - t0) * 1000;
        w.count, w.total = w.count + 1, w.total + ms;
        if ms > w.max then w.max = ms; end;
        T.log_writes = w;
    end;
end;

function T.close_log()
    if log_handle then pcall(function() log_handle:close(); end); end;
    log_handle = nil;
end;

---------------------------------------------------------------------------------------------
-- battle queries (every engine call is protected)
---------------------------------------------------------------------------------------------

local function try(fn, fallback)
    local ok, result = pcall(fn);
    if ok then return result; end;
    return fallback;
end;

-- The player's own army. CA's get_player_army() is the first army of the alliance: an AI ally's one when that ally leads
-- the battle and the player comes as a reinforcement.
function T.player_army()
    return try(function() return bm:get_player_alliance():armies():item(bm:local_army()); end, nil) or bm:get_player_army();
end;

function T.player_attacks()
    return try(function() return bm:player_is_attacker(); end, false) and true or false;
end;

function T.is_siege()
    return try(function() return bm:is_siege_battle(); end, false) and true or false;
end;

-- Whether the assistant helps in this battle. When the player defends, units waiting for the
-- enemy is the intended behaviour.
function T.assist_this_battle()
    if not T.player_attacks() then
        -- Defending: no attack plan; units wait until the fight reaches them (fight_is_near).
        -- Settlement battles too since 1.2.2: left alone, the defenders of a herdstone stood still.
        return S.assist_defence and (not T.is_siege() or S.assist_siege_defence);
    end;
    return T.is_siege() or S.assist_field;
end;

-- Per-tick cache (T190): unit facts read from the engine once per tick instead of once per pair
-- of units (pick_target, fight_is_near... loop over every enemy or friend for
-- each unit: in 80 against 80 the same positions were read thousands of times, 17 to 21 ms a tick
-- in the unit test). Set by T.tick only; nil anywhere else (abilities, builder, callbacks read the
-- engine directly). Facts an order changes at once (current target, idle) are never cached.
local memo = nil;
local NONE = {};   -- a cached nil
local function new_memo()
    return { pos = {}, xz = {}, melee = {}, shoot = {}, class = {}, id = {}, large = {}, monster = {},
             visible = {}, flying = {}, attack_flags = {}, clear = {} };
end;
-- the cache table for `kind`, or nil (no tick running, or no unit)
local function memo_of(kind, unit)
    if memo and unit ~= nil then return memo[kind]; end;
    return nil;
end;

local function standing(unit)
    return try(function()
        return unit:is_deployed() and not unit:is_leaving_battle() and not is_routing_or_dead(unit);
    end, false) and true or false;
end;
T.standing = standing;

local function unit_id(unit)
    local t = memo_of("id", unit);
    local id = t and t[unit];
    if id then return id; end;
    id = try(function() return tostring(unit:unique_ui_id()); end, tostring(unit));
    if t then t[unit] = id; end;
    return id;
end;

T.unit_id = unit_id;

local function unit_type(unit)
    return try(function() return tostring(unit:type()); end, "?");
end;

local function pos_of(unit)
    local t = memo_of("pos", unit);
    local p = t and t[unit];
    if p ~= nil then return p ~= NONE and p or nil; end;
    p = try(function() return unit:position(); end, nil);
    if t then t[unit] = p == nil and NONE or p; end;
    return p;
end;

local function dist_pos(a, b)
    if not a or not b then return 99999; end;
    return try(function() return a:distance_xz(b); end, 99999);
end;

local function coords(p)
    if not p then return nil, nil; end;
    local x = try(function() return p:get_x(); end, nil) or p.x;
    local z = try(function() return p:get_z(); end, nil) or p.z;
    return x, z;
end;

-- x, z of a unit (cached for the tick)
local function xz_of(unit)
    local t = memo_of("xz", unit);
    local c = t and t[unit];
    if c then return c[1], c[2]; end;
    local x, z = coords(pos_of(unit));
    if t and x and z then t[unit] = { x, z }; end;
    return x, z;
end;

-- Ground distance between two units: from the coordinates (the same value as distance_xz, without
-- an engine call per pair), the engine's distance_xz when a coordinate is missing.
local function distance(a, b)
    local ax, az = xz_of(a);
    local bx, bz = xz_of(b);
    if not ax or not bx then return dist_pos(pos_of(a), pos_of(b)); end;
    local dx, dz = ax - bx, az - bz;
    return math.sqrt(dx * dx + dz * dz);
end;

local function in_melee(unit)
    local t = memo_of("melee", unit);
    local m = t and t[unit];
    if m ~= nil then return m; end;
    m = try(function() return unit:is_in_melee(); end, false) and true or false;
    if t then t[unit] = m; end;
    return m;
end;

-- Not moving, not fighting, no target.
local function is_idle(unit)
    return try(function()
        return unit:is_idle() and not unit:is_in_melee() and not unit:current_target();
    end, false) and true or false;
end;

local function can_shoot(unit)
    local t = memo_of("shoot", unit);
    local m = t and t[unit];
    if m ~= nil then return m; end;
    m = try(function() return unit:ammo_left() > 0 and unit:missile_range() > 1; end, false) and true or false;
    if t then t[unit] = m; end;
    return m;
end;
T.can_shoot = can_shoot;

-- Fighting: in melee, or its target stands within reach (missile range, or melee contact).
local function is_engaging(unit)
    if in_melee(unit) then return true; end;
    local target = try(function() return unit:current_target(); end, nil);
    if not target or not standing(target) then return false; end;
    local d = distance(unit, target);
    if can_shoot(unit) then
        return d <= try(function() return unit:missile_range(); end, 0) * 1.1;
    end;
    return d <= S.melee_range;
end;
T.is_engaging = is_engaging;

local function control_state(unit)
    return try(function()
        if unit:is_ai_controlled() then return "ai"; end;
        if unit:is_player_controlled() then return "player"; end;
        return "script";
    end, "?");
end;

-- Every standing enemy battle_unit, across all enemy armies (main, garrison, reinforcements),
-- summoned units included: read live from the enemy alliance's armies (the script-unit cache
-- is built at the start of the battle and misses units summoned later: seen 15 -> 16 enemies).
-- Falls back to the script-unit cache if the live read fails.
function T.collect_enemy_units()
    local live = T.collect_live_enemy_units();
    if live and #live > 0 then return live; end;
    return T.collect_cached_enemy_units();
end;

function T.collect_live_enemy_units()
    local units, seen = {}, {};
    local function add(u)
        local id = unit_id(u);
        if not seen[id] and standing(u) then
            seen[id] = true;
            table.insert(units, u);
        end;
    end;
    local ok = pcall(function()
        local armies = bm:get_non_player_alliance():armies();
        for a = 1, armies:count() do
            local army = armies:item(a);
            local list = army:units();
            for i = 1, list:count() do add(list:item(i)); end;
            local n = try(function() return army:num_reinforcement_units(); end, 0) or 0;
            for r = 1, n do
                local reinforcements = try(function() return army:get_reinforcement_units(r); end, nil);
                if reinforcements then
                    for i = 1, reinforcements:count() do add(reinforcements:item(i)); end;
                end;
            end;
        end;
    end);
    if not ok then return nil; end;
    return units;
end;

function T.collect_cached_enemy_units()
    if memo and memo.enemies then return memo.enemies; end;
    local units = {};
    local ok, err = pcall(function()
        local alliance_num = bm:get_non_player_alliance_num();
        local num_armies = bm:num_armies_in_alliance(alliance_num) or 0;
        for army_id = 1, num_armies do
            local collections = {};
            local main_sunits = bm:get_scriptunits_for_army(alliance_num, army_id);
            if main_sunits then table.insert(collections, main_sunits); end;
            local num_reinforcements = bm:num_reinforcing_armies_for_army_in_alliance(alliance_num, army_id) or 0;
            for r = 1, num_reinforcements do
                local reinforcement_sunits = bm:get_scriptunits_for_army(alliance_num, army_id, r);
                if reinforcement_sunits then table.insert(collections, reinforcement_sunits); end;
            end;
            for c = 1, #collections do
                local collection = collections[c];
                for i = 1, collection:count() do
                    local su = collection:item(i);
                    if su and su.unit and standing(su.unit) then
                        table.insert(units, su.unit);
                    end;
                end;
            end;
        end;
    end);
    if not ok then T.log("could not read enemy armies: " .. tostring(err)); end;
    if memo then memo.enemies = units; end;
    return units;
end;

local function ground(p)
    if v_to_ground then return try(function() return v_to_ground(p); end, p); end;
    return p;
end;

-- Defending: a unit only counts as stuck once the fight has reached it (an enemy within
-- defence_engage_range, or one of our units in melee within defence_help_range). Before that,
-- waiting in position is the plan. (Defined after the helpers it uses: a local used before its
-- declaration would be looked up as a nil global.)
function T.fight_is_near(unit, friends, enemies)
    local siege = T.is_siege();
    local engage = siege and S.siege_defence_engage_range or S.defence_engage_range;
    local help = siege and S.siege_defence_help_range or S.defence_help_range;
    for i = 1, #enemies do
        if distance(unit, enemies[i]) <= engage then return true; end;
    end;
    for i = 1, #friends do
        if friends[i] ~= unit and in_melee(friends[i]) and distance(unit, friends[i]) <= help then
            return true;
        end;
    end;
    return false;
end;

function T.centre(units)
    local sx, sz, n = 0, 0, 0;
    for i = 1, #units do
        local x, z = xz_of(units[i]);
        if x and z then sx, sz, n = sx + x, sz + z, n + 1; end;
    end;
    if n == 0 or not v then return nil; end;
    return try(function() return v(sx / n, 0, sz / n); end, nil);
end;

---------------------------------------------------------------------------------------------
-- delegated units
---------------------------------------------------------------------------------------------

function T.delegated_list()
    if type(auto_combat_ai.ai_list) == "table" then return auto_combat_ai.ai_list; end;
    return {};
end;

-- Given to the AI and not under a temporary player override.
function T.is_delegated(su)
    if not su or not su.unit or not su.uc or not su.aca_ai_controlled then return false; end;
    if auto_combat_ai.units_overridden and auto_combat_ai.units_overridden[unit_id(su.unit)] then return false; end;
    return true;
end;

---------------------------------------------------------------------------------------------
-- target choice
---------------------------------------------------------------------------------------------

-- The attacker's two attributes the rule below needs, read once per tick (T195: AI General's
-- aca_util.unit_can_target read them again for every enemy).
local function attack_flags(unit)
    local t = memo_of("attack_flags", unit);
    local f = t and t[unit];
    if f then return f[1], f[2]; end;
    local ok, melee_off, always_flying = pcall(function()
        return unit:has_attribute("melee_disabled"), unit:has_attribute("always_flying");
    end);
    if not ok then return nil, nil; end;
    melee_off, always_flying = melee_off and true or false, always_flying and true or false;
    if t then t[unit] = { melee_off, always_flying }; end;
    return melee_off, always_flying;
end;

-- AI General's own rule (aca_util.unit_can_target), same result: a unit with melee disabled
-- must shoot; a flying enemy needs a shooter or a flyer; a unit that always flies cannot
-- reach a grounded enemy in melee.
local function can_attack(unit, enemy, ranged, can_fly)
    local t = memo_of("flying", enemy);
    local enemy_flying = t and t[enemy];
    if enemy_flying == nil then
        enemy_flying = try(function() return enemy:is_currently_flying(); end, false);
        if t then t[enemy] = enemy_flying and true or false; end;
    end;
    local melee_off, always_flying = attack_flags(unit);
    if melee_off == nil then return true; end;   -- unreadable: no rule
    if not ranged and melee_off then return false; end;
    if enemy_flying then return (ranged or can_fly) and true or false; end;
    return (ranged or not always_flying) and true or false;
end;

-- "inf_spr" (spearmen), "cav_...", "mon_...", "art_...", "com" (lords and heroes), ...
local function class_of(unit)
    local t = memo_of("class", unit);
    local c = t and t[unit];
    if c then return c; end;
    c = try(function() return tostring(unit:unit_class()); end, "");
    if t then t[unit] = c; end;
    return c;
end;

-- Large units: cavalry, chariots, monsters. Monstrous infantry has an infantry class (the game's
-- land units table: wh3_dlc29_vmp_mon_morghast_harbingers is class inf_mel, size large), and the
-- battle API has no entity size, so two more signs are read:
--   * CA's unit key naming: "_mon_" marks monsters, monstrous infantry included (morghasts,
--     crypt horrors);
--   * the number of men: an infantry unit with at most large_men_share of the men of the biggest
--     infantry unit of the battle (ogres, minotaurs, trolls: about 24 against 120 to 160; the
--     smallest elite infantry has about 60). Relative, because the player's unit size setting
--     scales every unit. T.reference_men is set when the battle starts.
local is_large_read;
local function is_large(unit)
    local t = memo_of("large", unit);
    local m = t and t[unit];
    if m ~= nil then return m; end;
    m = is_large_read(unit);
    if t then t[unit] = m; end;
    return m;
end;
is_large_read = function(unit)
    local class = class_of(unit);
    local prefix = string.sub(class, 1, 3);
    if prefix == "cav" or prefix == "mon" or prefix == "cha" then return true; end;
    if try(function() return unit:is_cavalry(); end, false) then return true; end;
    local key = try(function() return tostring(unit:type()); end, "");
    if string.find(key, "_mon_") ~= nil then return true; end;   -- no plain-find flag: it hangs in the game's Lua
    if prefix == "inf" and T.reference_men and T.reference_men > 0 then
        local men = try(function() return unit:initial_number_of_men(); end, nil);
        if type(men) == "number" and men > 0 and men <= T.reference_men * S.large_men_share then return true; end;
    end;
    return false;
end;

-- The most men of an infantry unit in the battle (both sides), the reference for is_large.
function T.set_reference_men(units)
    local most = 0;
    for i = 1, #units do
        local u = units[i];
        if string.sub(class_of(u), 1, 3) == "inf" then
            local men = try(function() return u:initial_number_of_men(); end, 0) or 0;
            if type(men) == "number" and men > most then most = men; end;
        end;
    end;
    T.reference_men = most;
    return most;
end;

-- Spears and pikes: the infantry that beats cavalry and monsters.
local function is_anti_large(unit)
    local class = class_of(unit);
    return class == "inf_spr" or class == "inf_pik";
end;

-- Score adjustment (metres, lower is better) for how well `unit` fights `enemy`.
function T.matchup(unit, enemy, ranged, can_fly)
    local adjust = 0;
    local enemy_shoots = can_shoot(enemy) or string.sub(class_of(enemy), 1, 3) == "art";
    if ranged then
        if enemy_shoots then adjust = adjust - S.match_bonus / 2; end;      -- counter-battery
        -- artillery against a lord or hero: one entity, most shots miss (T207)
        if S.art_character_penalty > 0 and string.sub(class_of(unit), 1, 3) == "art"
            and class_of(enemy) == "com" then
            adjust = adjust + S.art_character_penalty;
        end;
    elseif can_fly then
        if enemy_shoots then adjust = adjust - S.match_bonus; end;          -- fly over walls to shooters
    elseif is_large(unit) then
        if is_anti_large(enemy) then adjust = adjust + S.match_bonus * 2; end; -- no frontal charge into spears/pikes
        if enemy_shoots then adjust = adjust - S.match_bonus; end;          -- run down shooters
    elseif is_anti_large(unit) then
        if is_large(enemy) then adjust = adjust - S.match_bonus; end;       -- spears meet cavalry/monsters
    end;
    return adjust;
end;

T.is_large = is_large;

function T.reaches(unit, enemy)
    local p = pos_of(enemy);
    return p and try(function() return unit:can_reach_position(p); end, true);
end;

-- avoid: enemy ids this unit already failed to reach (penalised, still allowed if nothing else).
function T.pick_target(unit, enemies, centre, player_alliance, targeted_by, avoid, reach_only)
    local ranged = can_shoot(unit);
    local can_fly = try(function() return unit:can_fly(); end, false);
    local cx, cz = coords(centre);
    local visible_of = memo_of("visible", unit);
    local best, best_score, best_visible = nil, nil, false;
    local ff_care;
    if T.is_siege() then ff_care = S.siege_friendly_fire_care; else ff_care = S.ranged_friendly_fire_care; end;

    for i = 1, #enemies do
        local enemy = enemies[i];
        if can_attack(unit, enemy, ranged, can_fly) then
            local d = distance(unit, enemy);
            local score = d;
            if centre then
                local ex, ez = xz_of(enemy);
                local dc;
                if cx and ex then dc = math.sqrt((ex - cx) ^ 2 + (ez - cz) ^ 2); else dc = dist_pos(centre, pos_of(enemy)); end;
                score = score + (T.centre_weight_now or S.centre_weight) * dc;
            end;
            if in_melee(enemy) then
                if ranged and ff_care then
                    -- shooting into a melee hits our own units: prefer free targets
                    score = score + S.ranged_melee_penalty;
                elseif d <= S.help_range then
                    score = score - S.help_bonus;
                end;
            end;
            score = score + T.matchup(unit, enemy, ranged, can_fly);
            -- concentrate: join an enemy one to three of our units already attack, not a fourth
            local attackers = targeted_by and targeted_by[unit_id(enemy)] or 0;
            if attackers > 0 and attackers < S.focus_max then
                score = score - S.focus_bonus * attackers;
            elseif attackers >= S.focus_max then
                score = score + S.focus_bonus;   -- already focus_max attackers: go elsewhere if close
            end;

            -- (cached for the tick: the player's alliance is the same for every unit)
            local visible = visible_of and visible_of[enemy];
            if visible == nil then
                visible = player_alliance and try(function()
                    return enemy:is_visible_to_alliance(player_alliance);
                end, false) and true or false;
                if visible_of and player_alliance then visible_of[enemy] = visible; end;
            end;
            if ranged and not visible then score = score + S.hidden_ranged_penalty; end;
            if avoid and avoid[unit_id(enemy)] then score = score + S.failed_target_penalty; end;

            if (not best_score or score < best_score) and (not reach_only or T.reaches(unit, enemy)) then
                best, best_score, best_visible = enemy, score, visible;
            end;
        end;
    end;
    return best, best_visible;
end;

---------------------------------------------------------------------------------------------
-- nudging a stuck unit, and giving it back to the AI
---------------------------------------------------------------------------------------------

-- After uc:release_control() a unit of the player's army can end up with the player instead of
-- the AI planner. Then: remove it from the native planner and add it again (the native planner
-- refuses add_units for a unit it still lists).
-- A cast holds the unit (aca_abilities): its own release repairs the control.
local function casting(id)
    return try(function() return aca_abilities.state.unit_busy[id]; end, nil);
end;

function T.repair_control_later(su)
    local unit = su.unit;
    local id = unit_id(unit);
    try(function() bm:callback(function()
        -- not after the victory (the chase releases the units: taking one back would steal it from
        -- the chase), nor during a Single Combat! duel (it holds them); tactics turned off meanwhile
        -- (options): still done, nobody else would give the unit back to the AI
        if auto_combat_ai.current_phase ~= aca_util.DEPLOYED or T.duel_on() or T.paused() then return; end;
        if not standing(unit) or not T.is_delegated(su) then return; end;
        if T.state and (T.state.resting[id] or T.state.held[id]) or casting(id) then return; end;   -- the script holds it again
        if try(function() return unit:is_ai_controlled(); end, true) then return; end;
        local planner = auto_combat_ai.player_ai;
        local native = planner and planner.planner;
        local ok, err = false, "no planner";
        if native then
            ok, err = pcall(function()
                native:remove_units(unit);
                native:add_units(unit);
            end);
        end;
        T.log("REATTACH " .. id .. " ok=" .. tostring(ok) .. (ok and "" or (" err=" .. tostring(err)))
            .. " ctrl=" .. control_state(unit));
        if T.state then T.state.reattached = (T.state.reattached or 0) + 1; end;
    end, S.reattach_ms, "aca_tactics_repair_" .. id); end);
end;

-- Targets this unit was already sent to without getting anywhere (moved less than
-- no_progress_radius since that order): e.g. cavalry sent at enemies standing on a wall.
-- Field battles only: in a siege, switching an attacker to another wall section split the
-- assault (measured: 1/16 units left and no victory, against a victory at 493 s without it).
local function targets_to_avoid(unit, id, now)
    local state = T.state;
    local siege = T.is_siege();
    if not state or not S.avoid_unreachable or (siege and not S.siege_push) then return nil; end;
    local avoid = state.avoid[id] or {};
    state.avoid[id] = avoid;
    local last = state.last_order[id];
    if last and not siege then   -- sieges: only the targets a whole push could not get closer to (T.holding)
        local x, z = xz_of(unit);
        if x and z and math.sqrt((x - last.x) ^ 2 + (z - last.z) ^ 2) < S.no_progress_radius then
            avoid[last.target] = now;
        end;
    end;
    local list = {};
    for target_id, since in pairs(avoid) do
        if now - since <= S.avoid_ms then list[target_id] = true; else avoid[target_id] = nil; end;
    end;
    return list;
end;

-- An order the script keeps (T245): given back to the AI at once, a unit often stops again or turns round.
-- It leaves the AI planner, and T.holding gives it back when the order has done its work. `hold` says when:
-- melee (true: once it fights), target (no longer standing; the unit wavers), near (this close to the target,
-- metres), fires (true: once it shoots), blocked (ms without a step; on a ladder, ms idle), done(now, hold) (a reason of its own), max (ms, always
-- given); `label` for the log; `after(why)`, called at the end, may return a text for the log.
function T.keep(su, now, hold, order)
    local unit = su.unit;
    local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
    hold.x, hold.z = xz_of(unit);
    hold.t = now;
    hold.sx, hold.sz, hold.step = hold.x, hold.z, now;   -- its last step of no_progress_radius
    local ok, err = pcall(function()
        if native then native:remove_units(unit); end;
        order(su.uc);
    end);
    if ok then
        T.state.held[unit_id(unit)] = hold;
    elseif native then
        pcall(function() native:add_units(unit); end);   -- the order failed: an ordinary AI unit again
    end;
    return ok, err;
end;

-- True while the script keeps the unit on its order.
function T.holding(su, now)
    local state, unit = T.state, su.unit;
    local id = unit_id(unit);
    local hold = state.held[id];
    if not hold then return false; end;
    local x, z = xz_of(unit);
    local moved = 0;
    if x and hold.x then
        moved = math.sqrt((x - hold.x) ^ 2 + (z - hold.z) ^ 2);
        if math.sqrt((x - hold.sx) ^ 2 + (z - hold.sz) ^ 2) >= S.no_progress_radius then
            hold.sx, hold.sz, hold.step = x, z, now;
        end;
    end;
    local shot = state.last_shot[id];
    local idle = state.idle_since[id];   -- a unit standing on the wall still says it is on a ladder
    local why = hold.melee and in_melee(unit) and "melee"
        or hold.target and not standing(hold.target) and "target"
        or hold.target and try(function() return unit:is_wavering(); end, false) and "wavering"   -- T167
        or hold.near and distance(unit, hold.target) <= hold.near and "near"
        or hold.fires and shot and shot > hold.t and "fires"
        or hold.done and hold.done(now, hold)
        or hold.blocked and (idle and now - math.max(idle, hold.t) >= hold.blocked   -- even if its men sway along the wall
            or now - hold.step >= hold.blocked and not try(function() return unit:is_climbing_ladder(); end, false))
            and "blocked"
        or now - hold.t >= hold.max and "time" or nil;
    if not why then return true; end;
    local text = hold.after and hold.after(why) or "";
    if why == "blocked" then   -- T289
        text = text .. " ladder=" .. tostring(try(function() return unit:is_climbing_ladder(); end, "?")) .. " idle=" .. tostring(idle ~= nil);
    end;
    T.log(hold.label .. " end " .. id .. " " .. why .. string.format(" moved=%.0f after=%.0fs", moved, (now - hold.t) / 1000)
        .. text .. " ok=" .. tostring(T.back_to_planner(su, now)));
    return false;
end;

-- Sieges we attack: the enemies the unit has a way to. Ordered at any other it does not move at all: cavalry
-- and Nagash until a gate is open, infantry until the ladders stand against the walls (about 110 s).
function T.within_reach(unit, enemies)
    for i = 1, #enemies do
        if T.reaches(unit, enemies[i]) then return true; end;
    end;
    return false;
end;

-- A gate is shut while it stands and keeps the owner it had at the start (a sieged city: the enemy). Not
-- compared with our alliance number: buildings count alliances from 0, capture points from 1.
function T.gate_shut(gate)
    local owner = try(function() return gate:alliance_owner_id(); end, nil);
    return owner == T.state.gate_owner[gate] and try(function() return gate:health(); end, 0) > 0;
end;

function T.nearest_gate(unit)
    local gates = try(function() return bm:get_fort_gate_buildings(); end, {});
    local best, best_d;
    for i = 1, #gates do
        local d = T.gate_shut(gates[i]) and try(function() return unit:position():distance_xz(gates[i]:central_position()); end, nil);
        if d and (not best_d or d < best_d) then best, best_d = gates[i], d; end;
    end;
    return best, best_d;
end;

-- The unit goes and breaks that gate, for as long as the gate gives way.
function T.break_gate(su, gate, now, reason)
    local unit = su.unit;
    local id = unit_id(unit);
    local hp0 = try(function() return gate:health(); end, 1);
    local low, low_t = hp0, now;
    local ok, err = T.keep(su, now, { label = "GATE", max = S.gate_max_ms,   -- not melee: hitting the gate counts as one
        done = function(t, hold)
            local hp = try(function() return gate:health(); end, 0);
            if hp < low then
                low = hp;
                -- its own blows, not those of others while it stands in a jam 80 m away
                if can_shoot(unit) or dist_pos(pos_of(unit), try(function() return gate:central_position(); end, nil)) <= 40 then low_t = t; end;
            end;
            -- the way in, not the health: a gatehouse at 0 can stay closed to pathfinding
            if t - hold.t >= 2000 and T.within_reach(unit, T.collect_cached_enemy_units()) then return "open"; end;
            if not T.gate_shut(gate) then
                hold.fell = hold.fell or t;
                return t - hold.fell >= 20000 and "closed";
            end;
            return t - math.max(low_t, hold.step) >= S.gate_idle_ms and "nodamage";
        end,
        after = function(why)
            if why ~= "open" then T.state.gate_avoid[id] = now_ms(); end;
            return string.format(" hp=%.2f->%.2f", hp0, low);
        end,
    }, function(uc)
        uc:attack_building(gate, 2, true);   -- piece 2: the whole building (1) can fall and stay closed (23/12)
    end);
    T.log("GATE " .. id .. " " .. unit_type(unit) .. string.format(" dist=%.0f hp=%.2f ",
        try(function() return unit:position():distance_xz(gate:central_position()); end, 0), hp0) .. tostring(reason)
        .. (ok and "" or (" FAILED " .. tostring(err))));
    return ok;
end;

-- T245: how close to the enemy has the unit come, and when? Out of melee, not firing, and no closer for
-- push_stall_ms: its next order is a push. Not artillery nor steam tanks: they stand because they fire (their
-- volleys can be more than 20 s apart), and a push only stops them.
function T.track_progress(unit, id, enemies, now)
    if string.sub(class_of(unit), 1, 3) == "art" or (is_large(unit) and can_shoot(unit)) then return; end;
    local d = 99999;
    for i = 1, #enemies do d = math.min(d, distance(unit, enemies[i])); end;
    local best = T.state.progress[id];
    local shot = T.state.last_shot[id];
    if not best or in_melee(unit) or (shot and now - shot <= S.firing_window_ms) or d <= best.d - S.push_progress
        or d > best.d + 3 * S.push_progress then   -- that enemy fell, the next one is farther
        T.state.progress[id] = { d = d, t = now };
    end;
end;

function T.stalled(id, now)
    local best = T.state and T.state.progress[id];
    return best ~= nil and now - best.t >= S.push_stall_ms;
end;

-- push (true): the script keeps the order whatever the unit has done so far.
function T.nudge(su, enemies, centre, player_alliance, reason, targeted_by, push)
    local unit, uc = su.unit, su.uc;
    local id = unit_id(unit);
    local now = now_ms();

    local assault = T.state and not T.waiting() and (S.siege_push or S.siege_gates) and T.is_siege() and T.player_attacks();
    local open = assault and T.within_reach(unit, enemies);
    if assault and S.siege_gates and not open and (is_large(unit) or T.is_character(unit) or string.sub(class_of(unit), 1, 3) == "art") then
        local shot, last = T.state.last_shot[id], T.state.gate_avoid[id];
        local gate = not (shot and now - shot <= S.firing_window_ms) and not (last and now - last <= S.avoid_ms)
            and T.nearest_gate(unit);
        if gate then return T.break_gate(su, gate, now, reason); end;
    end;
    push = push or (assault and S.siege_push and T.stalled(id, now)) or false;
    if assault and not open then push = false; end;   -- nowhere to go: held, it would only stand there
    local avoid = targets_to_avoid(unit, id, now);
    local target, visible = T.pick_target(unit, enemies, centre, player_alliance, targeted_by, avoid, open);
    if not target then return false; end;
    if T.state then
        local x, z = xz_of(unit);
        T.state.last_order[id] = { target = unit_id(target), x = x or 0, z = z or 0, t = now };
    end;

    -- closer: an attack order. Not at an enemy up on the wall, although told to walk there most shooters stand still for
    -- 20 s and then go back to the AI: attack orders made the own-army sieges slower (TESTING.md, `sw`)
    local walks = push and can_shoot(unit) and distance(unit, target) > S.push_shoot_near;
    local kind = visible and not walks and "attack" or "march";
    local function order()
        if visible and not walks then
            -- shooters only: hybrid units (javelins, throwing axes) keep their melee mode
            local class = class_of(unit);
            if can_shoot(unit) and (class == "inf_mis" or class == "cav_mis" or string.sub(class, 1, 3) == "art") then
                uc:melee(false);
            end;
            uc:attack_unit(target, true, true);
        else
            uc:goto_location(walks and pos_of(target) or ground(pos_of(target)), true);
        end;
    end;
    local ok, err;
    if push then
        -- a lord coming from afar is given back 60 m before contact: his boosts wait for that (abilities file)
        local boosts = T.is_character(unit) and distance(unit, target) > 60;
        ok, err = T.keep(su, now, { label = "PUSH", melee = true, fires = true, target = target,
            near = walks and S.push_shoot_near or boosts and 60 or nil,
            blocked = S.push_blocked_ms, max = S.push_max_ms,
            after = function(why)
                if why ~= "blocked" then return; end;
                T.state.avoid[id] = T.state.avoid[id] or {};
                T.state.avoid[id][unit_id(target)] = now_ms();
            end,
        }, order);
    else
        ok, err = pcall(function() order(); uc:release_control(); end);
        if ok then T.repair_control_later(su); end;
    end;
    if ok then
        -- units nudged later in the same tick see this one as an attacker of that enemy
        if targeted_by then targeted_by[unit_id(target)] = (targeted_by[unit_id(target)] or 0) + 1; end;
    end;

    T.log((push and "PUSH " or "NUDGE ") .. unit_id(unit) .. " " .. unit_type(unit) .. " " .. kind
        .. " target=" .. unit_id(target)
        .. " dist=" .. string.format("%.0f", distance(unit, target))
        .. " " .. tostring(reason)
        .. (assault and (" reach=" .. (open and 1 or 0)) or "")
        .. (ok and "" or (" FAILED " .. tostring(err))));
    return ok;
end;

---------------------------------------------------------------------------------------------
-- lords, heroes and casters
---------------------------------------------------------------------------------------------

-- Lords and heroes: commanding units and the "com" class.
function T.is_character(unit)
    return try(function() return unit:is_commanding_unit(); end, false)
        or class_of(unit) == "com";
end;

-- A delegated lord or hero below protect_hp of its hit points, fighting away from the army, is
-- walked back to the middle of our army once, then given back to the AI, so it is not finished
-- off alone (losing the general also hits the whole army's morale).
function T.protect(su, centre)
    local unit, uc = su.unit, su.uc;
    if not centre then return false; end;
    local hp = try(function() return unit:unary_hitpoints(); end, 1);
    if hp >= S.protect_hp or not in_melee(unit) then return false; end;
    if dist_pos(pos_of(unit), centre) < S.protect_min_distance then return false; end;
    -- T198: a lord held by the army abilities for a cast is not sent back in the middle of it
    if try(function() return aca_abilities.state.unit_busy[unit_id(unit)]; end, nil) then return false; end;
    local ok = pcall(function()
        uc:goto_location(ground(centre), true);
        uc:release_control();
    end);
    if T.state then T.state.held[unit_id(unit)] = nil; end;
    if ok then T.repair_control_later(su); end;
    T.log("PROTECT " .. unit_id(unit) .. " " .. unit_type(unit)
        .. " hp=" .. string.format("%.0f%%", hp * 100) .. " ok=" .. tostring(ok));
    if T.state then T.state.protects = (T.state.protects or 0) + 1; end;
    return ok;
end;

-- Ends a rest: the unit goes back to the AI planner.
function T.back_to_planner(su, now)
    local state = T.state;
    local id = unit_id(su.unit);
    state.resting[id], state.held[id] = nil, nil;
    -- timers that ran while it rested would nudge it at once (code review): it starts afresh
    state.idle_since[id], state.anchor[id], state.last_nudge[id] = nil, nil, now;
    local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
    local ok = pcall(function()
        su.uc:release_control();
        if native then native:add_units(su.unit); end;
    end);
    if ok then T.repair_control_later(su); end;
    return ok;
end;

-- T265: how far the nearest unit of our side is from this enemy (0: it is in melee).
local function room_around(enemy)
    local cache = memo_of("clear", enemy);
    local nearest = cache and cache[enemy];
    if not nearest then
        nearest = in_melee(enemy) and 0 or 99999;
        for i = 1, nearest > 0 and #T.state.our_side or 0 do
            nearest = math.min(nearest, distance(enemy, T.state.our_side[i]));
        end;
        if cache then cache[enemy] = nearest; end;
    end;
    return nearest;
end;

-- T265: one of ours stands between the shooter and the enemy, this close to the line of fire (metres).
local function someone_between(unit, enemy, radius)
    local ax, az = xz_of(unit);
    local bx, bz = xz_of(enemy);
    if not ax or not bx then return false; end;
    local dx, dz = bx - ax, bz - az;
    local len2 = dx * dx + dz * dz;
    local id, spots, radius2 = unit_id(unit), T.state.our_xz, radius * radius;
    for i = 1, len2 > 0 and #spots or 0 do   -- shooters x enemies x our side: no function call in here
        local spot = spots[i];
        local x, z = spot[1] - ax, spot[2] - az;
        local k = (x * dx + z * dz) / len2;
        if k > 1 then k = 1; end;
        x, z = k * dx - x, k * dz - z;
        if k > 0 and x * x + z * z <= radius2 and spot[3] ~= id then return true; end;   -- k <= 0: behind the shooter
    end;
    return false;
end;

-- T265: this shooter has just killed at least three of ours, and as many as of theirs.
local function kills_friends(unit, id, now)
    local friends = tonumber(try(function()
        return common.get_context_value("CcoBattleUnit", id, "BattleResultUnitContext.NumKillsFriendlies");
    end, 0)) or 0;
    local enemies = try(function() return unit:number_of_enemies_killed(); end, 0);
    local from = T.state.kills[id];
    if from and now - from.t > S.clear_window_ms + 5000 then from = nil; end;   -- not asked for a while: too old to judge
    if from and friends - from.friends >= 3 and friends - from.friends >= enemies - from.enemies then
        T.state.kills[id] = nil;
        return true;
    end;
    if not from or now - from.t >= S.clear_window_ms then T.state.kills[id] = { t = now, friends = friends, enemies = enemies }; end;
    return false;
end;

-- T265: a shooter of ours fires at an enemy our units fight: it is sent at a clear one in range (or it
-- stops shooting), out of the AI planner until that is over. The game's AI chooses such targets by itself.
-- Lords, heroes and chariots that shoot are left to the AI: they fight and cast too.
function T.clear_shot(su, centre, player_alliance, targeted_by, now)
    local unit = su.unit;
    local id, class = unit_id(unit), class_of(unit);
    local art = string.sub(class, 1, 3) == "art";
    if not art and class ~= "inf_mis" and class ~= "cav_mis" or not can_shoot(unit)
        or S.skip_wavering and try(function() return unit:is_wavering(); end, false) then return false; end;
    local radius = art and S.clear_radius_art or S.clear_radius;
    local range = try(function() return unit:missile_range(); end, 0);
    local aim = try(function() return unit:current_target(); end, nil);
    -- an enemy about to charge the shooter: the AI answers it
    local function charged()
        local x, z = xz_of(unit);
        local spots, reach = T.state.enemy_xz, art and 60 or radius;
        for i = 1, x and #spots or 0 do   -- shooters x enemies: no function call before the distance test
            local dx, dz = spots[i][1] - x, spots[i][2] - z;
            local d2 = dx * dx + dz * dz;
            if d2 <= reach * reach and (d2 <= S.clear_radius * S.clear_radius or not in_melee(spots[i][3])) then return "close"; end;
        end;
    end;
    if not aim or not standing(aim) or distance(unit, aim) > range or room_around(aim) > radius or charged() then
        return false;
    end;
    local function clear_targets(t)   -- the lists of the current tick: an order lasts longer than one
        local list, avoid, enemies = {}, T.state.avoid[id] or {}, T.state.enemies;
        for i = 1, #enemies do
            local e = enemies[i];
            local d = distance(unit, e);
            if d <= range * 0.95 and (not art or d >= 60) and room_around(e) > radius
                and t - (avoid[unit_id(e)] or -S.avoid_ms) >= S.avoid_ms and (art or not someone_between(unit, e, radius))
                and try(function() return e:is_visible_to_alliance(player_alliance); end, false) then
                table.insert(list, e);
            end;
        end;
        return list;
    end;
    local none, target = T.state.no_clear[id], nil;
    if not none or now - none >= 6000 then   -- the search is long in a big battle: not at every tick
        target = T.pick_target(unit, clear_targets(now), centre, player_alliance, targeted_by);
        T.state.no_clear[id] = not target and now or nil;
    end;
    local ok;
    if target then
        ok = T.keep(su, now, { label = "CLEAR", target = target, melee = true, max = S.push_max_ms,
            done = function(t, hold)
                if not can_shoot(unit) then return "ammo"; end;
                if charged() then return "close"; end;
                if room_around(target) <= radius then return "unclear"; end;
                if distance(unit, target) > range then return "range"; end;
                return t - math.max(hold.t, T.state.last_shot[id] or 0) >= 30000 and "silent";
            end,
            after = function(why)
                if why == "silent" then
                    T.state.avoid[id] = T.state.avoid[id] or {};
                    T.state.avoid[id][unit_id(target)] = now_ms();
                end;
            end,
        }, function(uc) uc:melee(false); uc:attack_unit(target, true, true); end);
    elseif art or kills_friends(unit, id, now) then
        ok = T.keep(su, now, { label = "HOLD_FIRE", melee = true, max = 30000,
            done = function(t)
                if charged() then return "close"; end;
                return #clear_targets(t) > 0 and "clear";
            end,
            after = function() try(function() su.uc:change_behaviour_active("fire_at_will", true); end); end,
        }, function(uc) uc:change_behaviour_active("fire_at_will", false); uc:halt(); end);
    else
        return false;
    end;
    T.log((target and "CLEAR " or "HOLD_FIRE ") .. id .. " from=" .. unit_id(aim)
        .. (target and " to=" .. unit_id(target) or "") .. " ok=" .. tostring(ok));
    return ok;
end;

-- Taken back from the AI (main file): given again, even before the next tick, it gets orders like the others.
function T.forget(unit)
    if not T.state then return; end;
    local id = unit_id(unit);
    T.state.resting[id], T.state.held[id], T.state.kills[id] = nil, nil, nil;
end;

-- T165: sieges we attack, the melee infantry leads. Decided once, on the first tick with units; a
-- waiting unit rests (T.rest gives it back at once when an enemy comes near) until the infantry
-- reaches the walls.
function T.siege_wave(sus, enemies, now, player_alliance, targeted_by)
    local state = T.state;
    if state.wave == false or #sus == 0 then return; end;
    if state.wave == nil then
        state.wave = false;
        if not T.is_siege() or not T.player_attacks() then return; end;
        if #try(function() return bm:get_fort_gate_buildings(); end, {}) == 0 then return; end;   -- no walls, nothing to wait for
        local line, held, speeds = {}, {}, {};
        for i = 1, #sus do
            local unit = sus[i].unit;
            local class = class_of(unit);
            if not T.is_character(unit) and string.sub(class, 1, 3) ~= "art" then
                if class == "inf_mis" or is_large(unit) or try(function() return unit:can_fly(); end, false) then
                    table.insert(held, sus[i]);
                else
                    local speed = tonumber(try(function() return unit:fast_speed(); end, 0)) or 0;
                    table.insert(line, { su = sus[i], speed = speed });
                    table.insert(speeds, speed);
                end;
            end;
        end;
        table.sort(speeds);
        local median = speeds[math.ceil(#speeds / 2)] or 0;
        for i = #line, 1, -1 do
            if median > 0 and line[i].speed > median * S.wave_fast then
                table.insert(held, table.remove(line, i).su);
            end;
        end;
        if #line < S.wave_min_line or #held == 0 then
            T.log("WAVE none line=" .. #line .. " waiting=" .. #held);
            return;
        end;
        -- the army given to the AI in the middle of the assault: the infantry is already there, nothing to wait for
        local there = 0;
        for i = 1, #line do
            for j = 1, #enemies do
                if distance(line[i].su.unit, enemies[j]) <= S.wave_near then there = there + 1; break; end;
            end;
        end;
        if there >= #line * S.wave_share then return; end;
        state.wave = { line = line, held = held, t = now };
        local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
        local ids = {};
        for i = 1, #held do
            local su = held[i];
            local ok = pcall(function()
                if native then native:remove_units(su.unit); end;
                su.uc:halt();
            end);
            if ok then
                state.resting[unit_id(su.unit)] = now;
            else
                pcall(function() if native then native:add_units(su.unit); end; end);
            end;
            table.insert(ids, unit_id(su.unit) .. (ok and "" or "(failed)"));
        end;
        T.log("WAVE start line=" .. #line .. " waiting=" .. table.concat(ids, ","));
        return;
    end;
    local wave = state.wave;
    local up, near = {}, 0;
    for i = 1, #wave.line do
        local unit = wave.line[i].su.unit;
        if standing(unit) and T.is_delegated(wave.line[i].su) then   -- taken back by the player: nobody waits for it
            table.insert(up, unit);
            for j = 1, #enemies do
                if distance(unit, enemies[j]) <= S.wave_near then near = near + 1; break; end;
            end;
        end;
    end;
    local late = now - wave.t >= S.wave_max_ms;
    wave.go = wave.go or late or near >= #up * S.wave_share;
    if not wave.go then return; end;
    local centre = T.centre(up);
    local back, follow, waiting, ladders = 0, 0, {}, nil;
    for i = 1, #wave.held do
        local su = wave.held[i];
        local id = unit_id(su.unit);
        if T.is_delegated(su) and standing(su.unit) and state.resting[id] then
            -- infantry added late to the planner went round the city, 400 m, to another wall (12 units of 12, own
            -- army): the script takes it to the enemies our line fights, and cavalry and monsters to the gate (T247)
            local flies = try(function() return su.unit:can_fly(); end, false);   -- (harpies are infantry: no ladder needed)
            local infantry = not flies and string.sub(class_of(su.unit), 1, 3) == "inf" and not is_large(su.unit);
            local walks_in = infantry or S.siege_gates and not flies;
            -- one unit asked for all of them (a path query per enemy)
            if infantry and ladders == nil then ladders = late or T.within_reach(su.unit, enemies); end;
            if infantry and not ladders then
                table.insert(waiting, su);
            else
                state.resting[id] = nil;
                if walks_in and centre then T.nudge(su, enemies, centre, player_alliance, "wave", targeted_by, true); end;
                if state.held[id] then
                    follow = follow + 1;
                    state.last_nudge[id] = now;
                elseif T.back_to_planner(su, now) then
                    back = back + 1;
                end;
            end;
        end;
    end;
    wave.held = waiting;
    if #waiting == 0 then state.wave = false; end;
    if follow + back > 0 then
        T.log("WAVE go near=" .. near .. "/" .. #up .. " follow=" .. follow .. " back=" .. back .. " waiting=" .. #waiting);
    end;
end;

-- A unit held back for the assault wave goes back to the AI planner when an enemy comes within rest_near (or fights
-- it in melee). True while it waits (no other order for it this tick).
function T.rest(su, enemies)
    local state = T.state;
    local unit = su.unit;
    local id = unit_id(unit);
    if not state or not state.resting[id] then return false; end;
    local now = now_ms();
    -- (a unit of the wave that was routing when the others left goes back as soon as it stands again)
    local threat = in_melee(unit) or state.wave == false;
    if not threat then
        for i = 1, #enemies do
            if distance(unit, enemies[i]) <= S.rest_near then threat = true; break; end;
        end;
    end;
    if not threat then return true; end;
    local ok = T.back_to_planner(su, now);
    state.rejoins = (state.rejoins or 0) + 1;
    T.log("REJOIN " .. id .. " " .. unit_type(unit) .. " enemy near, back to the AI ok=" .. tostring(ok)
        .. " hp=" .. string.format("%.0f%%", (try(function() return unit:unary_hitpoints(); end, 0) or 0) * 100));
    return true;
end;

---------------------------------------------------------------------------------------------
-- cavalry: cycle charge
---------------------------------------------------------------------------------------------

function T.is_cavalry(unit)
    return string.sub(class_of(unit), 1, 3) == "cav"
        or try(function() return unit:is_cavalry(); end, false) and true or false;
end;

-- Cavalry loses most of its strength once its charge is spent and it stays in a long melee.
-- Pull back cycle_distance metres straight away from the nearest enemy, then hand back to the
-- AI, which charges again. Not with a unit about to break (it would rout while turning).
-- The point `metres` metres straight away from the nearest enemy: tx, tz, then the unit's ux, uz.
local function away_from_enemy(unit, enemies, metres)
    local ux, uz = xz_of(unit);
    local nearest, best_d = nil, 99999;
    for i = 1, #enemies do
        local d = distance(unit, enemies[i]);
        if d < best_d then nearest, best_d = enemies[i], d; end;
    end;
    if not nearest or not ux or not v then return nil; end;
    local ex, ez = xz_of(nearest);
    if not ex then return nil; end;
    local dx, dz = ux - ex, uz - ez;
    local len = math.sqrt(dx * dx + dz * dz);
    if len < 0.1 then dx, dz, len = 1, 0, 1; end;
    return ux + dx / len * metres, uz + dz / len * metres, ux, uz;
end;

-- Walks the unit to (tx, tz), hands it back to the AI at once, logs `label`. (Kept until it had walked there, T249: rejected
-- by the bench 23/12.)
local function fall_back(su, label, tx, tz, ux, uz)
    local unit, uc = su.unit, su.uc;
    local ok = pcall(function()
        uc:goto_location(ground(v(tx, 0, tz)), true);
        uc:release_control();
    end);
    if ok then T.repair_control_later(su); end;
    T.log(label .. " " .. unit_id(unit) .. " " .. unit_type(unit)
        .. string.format(" from=%.0f,%.0f to=%.0f,%.0f", ux, uz, tx, tz) .. " ok=" .. tostring(ok));
    return ok;
end;

function T.cycle(su, enemies)
    local unit = su.unit;
    local hp = try(function() return unit:unary_hitpoints(); end, 1);
    if hp < S.cycle_min_hp then return false; end;
    local tx, tz, ux, uz = away_from_enemy(unit, enemies, S.cycle_distance);
    if not tx then return false; end;
    local ok = fall_back(su, "CYCLE", tx, tz, ux, uz);
    if ok and T.state then T.state.cycles = (T.state.cycles or 0) + 1; end;
    return ok;
end;

---------------------------------------------------------------------------------------------
-- army objective (CA's native planner) and control guard
---------------------------------------------------------------------------------------------

-- A unit of the army that obeys neither the player nor us (reinforcements left to the game's AI): not one he kept.
function T.not_his(unit)
    return try(function() return not unit:is_controllable() and not unit:is_rampaging(); end, false) and true or false;
end;

-- Share of the standing units of the player's main army that are delegated (not overridden).
function T.delegated_share(sus)
    local ids = {};
    for i = 1, #sus do ids[unit_id(sus[i].unit)] = true; end;
    local total, inside = 0, 0;
    local ok = pcall(function()
        local units = T.player_army():units();
        for i = 1, units:count() do
            local u = units:item(i);
            if standing(u) then
                if ids[unit_id(u)] then total, inside = total + 1, inside + 1;
                elseif not T.not_his(u) then total = total + 1; end;
            end;
        end;
    end);
    if not ok or total == 0 or #sus == 0 then return 0; end;
    return inside / total;
end;

-- CA's high-level planner orders (move_to_force, defend_position) call ensure_units_are_released(),
-- which hands the player's units back to the player even though the planner still lists them: the
-- army then stands still (seen in our first tests with move_to_force). While the whole army is
-- delegated, that release is skipped on our planner only; the units stay under AI control.
function T.set_release_shield(on)
    local planner = auto_combat_ai.player_ai;
    if not planner then return; end;
    if on and not planner.aca_shield then
        planner.aca_shield = true;
        planner.aca_original_release = rawget(planner, "ensure_units_are_released");
        planner.ensure_units_are_released = function() end;
        T.log("release shield on");
    elseif not on and planner.aca_shield then
        planner.aca_shield = nil;
        planner.ensure_units_are_released = planner.aca_original_release;   -- nil: back to the class method
        planner.aca_original_release = nil;
        T.log("release shield off");
    end;
end;

-- Enemy script units (move_to_force needs script units, not battle units).
function T.enemy_sunits()
    local list = {};
    pcall(function()
        local alliance_num = bm:get_non_player_alliance_num();
        for army_id = 1, bm:num_armies_in_alliance(alliance_num) or 0 do
            local collections = { bm:get_scriptunits_for_army(alliance_num, army_id) };
            for r = 1, bm:num_reinforcing_armies_for_army_in_alliance(alliance_num, army_id) or 0 do
                table.insert(collections, bm:get_scriptunits_for_army(alliance_num, army_id, r));
            end;
            for c = 1, #collections do
                local collection = collections[c];
                if collection then
                    for i = 1, collection:count() do
                        local su = collection:item(i);
                        if su and su.unit then table.insert(list, su); end;
                    end;
                end;
            end;
        end;
    end);
    return list;
end;

-- CA's move_to_force sends the army towards the enemy nearest at the time of the order, and only
-- orders again when that target routs or dies; once no unit of the force it was given stands,
-- it stops for good (an enemy rallying later is never targeted). The order is given again:
--   * once, when the lines meet (objective_renew_melee of our units in melee). Measured on the
--     same field battle: given again at contact, victory at 341 s with 1 real loss; not given
--     again, 429 s with 4 losses and units standing still behind the fight for 2 minutes;
--   * when CA's current target no longer stands while enemies do (at most every 15 s).
function T.renew_attack_objective(sus, planner, now)
    local state = T.state;
    local reason = nil;
    if not state.objective_renewed and #sus > 0 then
        local melee = 0;
        for i = 1, #sus do if in_melee(sus[i].unit) then melee = melee + 1; end; end;
        if melee / #sus >= S.objective_renew_melee then
            reason = "contact";
            state.objective_renewed = true;
        end;
    end;
    local current = planner.current_target;
    if not reason and current and current.unit and not standing(current.unit)
        and now - (state.objective_at or 0) >= S.objective_renew_min_ms then
        reason = "target_lost";
    end;
    if not reason then return; end;
    local targets = {};
    local all = T.enemy_sunits();
    for i = 1, #all do
        if standing(all[i].unit) then table.insert(targets, all[i]); end;
    end;
    if #targets == 0 then return; end;
    state.objective_at = now;
    local ok, err = pcall(function() planner:move_to_force(targets); end);
    T.log("OBJECTIVE renewed reason=" .. reason .. " enemies=" .. #targets .. " ok=" .. tostring(ok)
        .. (ok and "" or (" err=" .. tostring(err))));
end;

local function is_gun(unit) return string.sub(class_of(unit), 1, 3) == "art" and can_shoot(unit); end;

-- Our whole side, the units the player keeps and the allies too: has the fight begun?
local function side_fights(friends)
    local ours = aca_abilities and aca_abilities.our_side({}, friends) or friends;
    for i = 1, #ours do if in_melee(ours[i]) then return true; end; end;
    return false;
end;

local function single_monster(unit)
    return string.find(unit_type(unit), "_mon_") ~= nil and try(function() return unit:initial_number_of_men(); end, 99) <= S.aim_monster_men;
end;

-- T285: each gun shoots the biggest infantry unit it can see and reach, until the first melee; then the AI has it back.
-- Only against an army with a single monster (T291): the AI spends the whole approach on it. Trolls or ushabti do not count.
-- shortcut: cannons too, which do more damage to a single monster; choose by gun type if an army of cannons loses by it.
function T.aim_guns(sus, friends, enemies, alliance, now)
    local state = T.state;
    if not S.aim_infantry or state.aim_over or T.mode ~= "assist" then return; end;
    if side_fights(friends) then state.aim_over = true; return; end;   -- T.holding gives the guns back in this very tick
    if not state.aim_monster then
        for j = 1, #enemies do state.aim_monster = state.aim_monster or single_monster(enemies[j]) and unit_id(enemies[j]); end;
        if not state.aim_monster then return; end;
        T.log("AIM_ON monster=" .. state.aim_monster);
    end;
    local seen_by = {};
    local function seen(e)
        if seen_by[e] == nil then
            seen_by[e] = not alliance or try(function() return e:is_visible_to_alliance(alliance); end, true) and true or false;
        end;
        return seen_by[e];
    end;
    for i = 1, #sus do
        local unit = sus[i].unit;
        local id = unit_id(unit);
        if is_gun(unit) and not state.held[id] and not state.resting[id]
            and not (S.skip_wavering and try(function() return unit:is_wavering(); end, false)) then
            local range = try(function() return unit:missile_range(); end, 0);
            local avoid = state.avoid[id] or {};
            state.avoid[id] = avoid;
            local target, most = nil, 0;
            for j = 1, #enemies do
                local e = enemies[j];
                if string.sub(class_of(e), 1, 3) == "inf" and not is_large(e) and distance(unit, e) <= range
                    and now - (avoid[unit_id(e)] or -S.avoid_ms) >= S.avoid_ms then
                    local men = try(function() return e:number_of_men_alive(); end, 0);
                    if men > most and seen(e) then target, most = e, men; end;
                end;
            end;
            if target then
                local ok = T.keep(sus[i], now, { label = "AIM", target = target, max = 300000, done = function(at, hold)
                    if state.aim_over then return "fight"; end;
                    if not can_shoot(unit) then return "ammo"; end;
                    if distance(unit, target) > range * 1.05 then return "range"; end;   -- it would walk there alone
                    if at - math.max(hold.t, state.last_shot[id] or 0) >= 30000 then   -- no line of fire: another one
                        avoid[unit_id(target)] = at;
                        return "silent";
                    end;
                    return not try(function() return not alliance or target:is_visible_to_alliance(alliance); end, true) and "hidden";
                end }, function(uc) uc:attack_unit(target, true, true); end);
                T.log("AIM " .. id .. " " .. unit_type(unit) .. " target=" .. unit_id(target) .. " " .. unit_type(target) .. " men=" .. most
                    .. string.format(" dist=%.0f range=%.0f ok=", distance(unit, target), range) .. tostring(ok));
            end;
        end;
    end;
end;

function T.clear_objective(why)
    if not T.state.objective then return; end;
    T.set_release_shield(false);
    pcall(function() bm:remove_process(auto_combat_ai.player_ai.name); end);   -- stop CA's re-issued orders
    T.log("OBJECTIVE cleared (" .. why .. ")");
    T.state.objective = nil;
end;

-- Field battles we attack with the whole army delegated: the native planner marches on the enemy
-- army (move_to_force, CA's own choice over attack_force which ignores hidden enemies). Sieges keep
-- the attack plan and the nudges; so do defences (a position held first lost units: D024).
function T.update_objective(sus, now)
    local state = T.state;
    if T.mode ~= "assist" and T.mode ~= "plan" then return; end;
    if T.waiting() then T.hold_position(sus, now); return; end;
    if T.is_siege() then return; end;
    local attacking = T.player_attacks() or state.defence_attack;   -- T223: a defence turned into an attack
    local wanted = attacking and S.field_objective;
    -- enough of the army with the AI; an objective already given stays until the share falls
    -- objective_hysteresis lower (seen: cleared and re-given 4 s later when one unit dropped out)
    local needed = S.objective_min_share - (state.objective and S.objective_hysteresis or 0);
    local whole = wanted and T.delegated_share(sus) >= needed - 0.0001;
    local planner = auto_combat_ai.player_ai;

    if not whole or not planner then
        T.clear_objective("army no longer entirely with the AI");
        return;
    end;
    if state.objective == "attack" then
        T.renew_attack_objective(sus, planner, now);
        return;
    end;

    if state.objective_ratio and state.objective_ratio < state.objective_min then return; end;   -- skipped once for all
    -- with the reinforcements still to come: only those on the field (29/12) changed nothing on the way to the enemy and lost
    -- both ambushes that had been held for 900 s
    local targets = T.enemy_sunits();
    if #targets == 0 then return; end;
    if not state.objective_ratio then   -- decided once: switching mid-fight lost faster (log_forces)
        local ours, enemy = T.forces();
        state.objective_ratio = ours > 0 and enemy / ours or 99;
        state.objective_min = S.field_objective_min_ratio;
        if state.thin_line then
            state.objective_min = 0;   -- a defence turned into an attack marches as one army (T282)
        elseif S.field_objective_ambush and T.is_ambush() then
            state.objective_min = 0;   -- an ambush: the march whatever the strength (T238)
            T.log(string.format("OBJECTIVE ambush: given whatever the strength, ratio=%.2f", state.objective_ratio));
        elseif state.objective_ratio < state.objective_min then
            T.log(string.format("OBJECTIVE skipped (enemy much weaker) ratio=%.2f min=%.2f",
                state.objective_ratio, state.objective_min));
        end;
    end;
    if state.objective_ratio < state.objective_min then return; end;
    if state.objective_retry_at and now < state.objective_retry_at then return; end;
    T.set_release_shield(true);
    local ok, err = pcall(function() planner:move_to_force(targets); end);
    if ok then
        state.objective = "attack";
        state.objective_at = now;
    else
        -- given again later (it was never given again: review 03/12)
        T.set_release_shield(false);
        state.objective_retry_at = now + S.objective_renew_min_ms;
    end;
    T.log("OBJECTIVE move_to_force enemies=" .. #targets .. " ok=" .. tostring(ok) .. (ok and "" or (" err=" .. tostring(err))));
end;

-- A delegated unit that stays with the player (not overridden by the player's hotkey) goes back
-- to the native planner; our own hand-backs are repaired by repair_control_later already.
-- Single Combat! (Workshop 3831075966, another author) stops both armies during a duel: it takes
-- script control of every unit, halts it and makes it invulnerable, then releases it. Our guard
-- gave those units back to the AI within seconds and the nudges sent them on, the duellist lord
-- too (Workshop report, 02/12: "the armies flee after a few seconds"). Its state is public
-- (_G.we1tall_single_combat: duel() during a duel, lull() during the pause after it).
function T.duel_on()
    -- read under pcall: an undefined global throws under the game's strict globals
    local sc = rawget(_G, "we1tall_single_combat") or try(function() return we1tall_single_combat; end, nil);
    if type(sc) ~= "table" then return false; end;
    return try(function()
        return (type(sc.duel) == "function" and sc.duel() ~= nil)
            or (type(sc.lull) == "function" and sc.lull() ~= nil);
    end, false) and true or false;
end;

-- Why our orders wait: a cutscene (quest battles: CA's script holds both armies until its end), or a duel.
function T.paused()
    if try(function() return bm:is_any_cutscene_running(); end, false) then return "cutscene"; end;
    return S.duel_pause and T.duel_on() and "duel" or nil;
end;

-- While a duel or its pause is on: no order at all (guard, nudges, rules). Afterwards the waiting
-- times start again, so the whole army is not nudged at once when the battle goes on.
function T.duel_hold(now)
    local state = T.state;
    local on = T.paused();
    if on and not state.duel_since then
        state.duel_since = now;
        if on == "duel" then state.duels = (state.duels or 0) + 1; end;
        T.log(on == "duel" and "DUEL Single Combat! duel: our orders paused" or "CUTSCENE our orders paused");
    elseif not on and state.duel_since then
        T.log(string.format("PAUSE over after %.0fs: our orders again", (now - state.duel_since) / 1000));
        if state.wave then state.wave.t = state.wave.t + now - state.duel_since; end;
        state.duel_since = nil;
        state.idle_since, state.player_since, state.anchor, state.melee_since = {}, {}, {}, {};
        state.progress = {};
        for _, hold in pairs(state.held) do hold.step, hold.max = now, 0; end;   -- the duel cancelled their orders
    end;
    return on;
end;

-- A Single Combat! challenge to one of our characters while the AI has the army (T160b, option):
-- nobody answers, and its silence is a refusal (-10 morale, the battle at normal speed for 10 s).
-- The best of ours who may fight it (the one challenged, or a champion of his army within 120 m,
-- as Single Combat!'s own "send a champion" rule) accepts when Single Combat! gives him at least
-- duel_accept_share of the pair's strength; otherwise the silence stays. The answer is a press of
-- the character's Challenge ability, the way the player's own button sends it (Single Combat!'s
-- exported press()).
-- Our delegated script units still standing (the player's override excluded).
function T.delegated_now()
    local sus, all = {}, T.delegated_list();
    for i = 1, #all do
        if T.is_delegated(all[i]) and standing(all[i].unit) then table.insert(sus, all[i]); end;
    end;
    return sus;
end;

function T.duel_answer(state)
    if not S.duel_answer or T.mode ~= "assist" then return; end;
    local sus = T.delegated_now();
    if T.delegated_share(sus) < S.objective_min_share then return; end;   -- the army is the player's
    local delegated = {};
    for i = 1, #sus do delegated[unit_id(sus[i].unit)] = true; end;
    local sc = rawget(_G, "we1tall_single_combat") or try(function() return we1tall_single_combat; end, nil);
    local pending = sc and try(function() return sc.pending(); end, nil);
    if type(pending) ~= "table" or type(pending.p) ~= "table" or type(pending.c) ~= "table" then return; end;
    local p, c = pending.p, pending.c;
    -- once per challenge (keys, not the table: pending() may build a new one each call)
    local answer_key = tostring(c.key) .. ">" .. tostring(p.key) .. "@" .. tostring(pending.ends);
    if not p.human or state.duel_answered == answer_key then return; end;
    state.duel_answered = answer_key;
    local best, best_share = nil, -1;
    local chars = try(function() return sc.chars(); end, {}) or {};
    for i = 1, #chars do
        local e = chars[i];
        local fit = type(e) == "table" and e.human and e.ai == p.ai and e ~= c
            and delegated[tostring(e.uid)]   -- only a character the AI commands answers
            and not try(function() return sc.why_not(e); end, "?")
            and (e == p or try(function() return e.u:unit_distance(p.u) <= 120; end, false));
        if fit then
            local s = try(function() return sc.share(e, c); end, 0) or 0;
            if s > best_share then best, best_share = e, s; end;
        end;
    end;
    if not best or best_share < S.duel_accept_share then
        T.log(string.format("DUEL challenge to %s left unanswered (best share %.2f)", tostring(p.key), best_share));
        return;
    end;
    local ok = try(function() sc.press(best, "we1tall_sc_challenge"); return true; end, false);
    T.log(string.format("DUEL challenge to %s accepted by %s (share %.2f) ok=%s", tostring(p.key),
        tostring(best.key), best_share, tostring(ok and true or false)));
end;

function T.guard_control(su, now)
    local state = T.state;
    if not S.control_guard then return; end;
    local unit = su.unit;
    local id = unit_id(unit);
    if casting(id) or try(function() return unit:is_ai_controlled(); end, true) then
        state.player_since[id] = nil;
        return;
    end;
    state.player_since[id] = state.player_since[id] or now;
    local last = state.last_guard[id];
    if now - state.player_since[id] < S.control_guard_ms or (last and now - last < S.control_guard_cooldown_ms) then return; end;
    if state.last_nudge[id] and now - state.last_nudge[id] < S.control_guard_ms then return; end;
    state.last_guard[id] = now;
    local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
    local ok = native and pcall(function()
        native:remove_units(unit);
        native:add_units(unit);
    end);
    state.guards = (state.guards or 0) + 1;
    T.log("GUARD " .. id .. " " .. unit_type(unit) .. " back to the AI ok=" .. tostring(ok and true or false));
end;

---------------------------------------------------------------------------------------------
-- the loop
---------------------------------------------------------------------------------------------

function T.stop(reason)
    -- a victory within the start delay: the delayed start must not run (and reset the log) after it
    bm:remove_process("aca_tactics_start");
    bm:remove_process(TICK_PROCESS);
    bm:remove_process("aca_build_defences");   -- the defence builder (T161) stops with the battle
    T.set_release_shield(false);   -- the chase after victory releases the units normally
    if T.active then
        local s = T.state or {};
        T.log("tactics stopped reason=" .. tostring(reason)
            .. " nudges=" .. tostring(s.nudges or 0) .. " reattached=" .. tostring(s.reattached or 0)
            .. " protects=" .. tostring(s.protects or 0) .. " cycles=" .. tostring(s.cycles or 0)
            .. " guards=" .. tostring(s.guards or 0)
            .. " rejoins=" .. tostring(s.rejoins or 0)
            .. " objective=" .. tostring(s.objective or "none")
            .. " winds_spent=" .. string.format("%.0f", s.winds_spent or 0)
            .. " winds_drops=" .. tostring(s.winds_drops or 0)
            .. " cpu=" .. T.cpu_text());
    end;
    T.active = false;
    T.flush_log(true);   -- also lines logged after the last tick (control repairs, army abilities)
    T.close_log();   -- a later line (army abilities' summary) opens it once more
end;

-- Strength of a list of battle units: the game's own strategic value of each standing (or not yet
-- deployed) unit, times the share of its men still alive. 1 per unit when the value is not readable.
local function strength_of(units)
    local total = 0;
    for i = 1, #units do
        local u = units[i];
        local gone = try(function() return is_routing_or_dead(u) or u:is_leaving_battle(); end, false);
        if not gone then
            local value = try(function() return u:strategic_value(); end, nil);
            if type(value) ~= "number" or value <= 0 then value = 1; end;
            local alive = try(function() return u:number_of_men_alive(); end, nil);
            local initial = try(function() return u:initial_number_of_men(); end, nil);
            local share = (type(alive) == "number" and type(initial) == "number" and initial > 0) and alive / initial or 1;
            total = total + value * share;
        end;
    end;
    return total;
end;

-- Our side: every army of the player's alliance (allies too), else the player's army and the
-- delegated units. The enemy: every enemy script unit. Both sides with the reinforcements still to come.
function T.forces()
    local ours, seen = {}, {};
    local function add(u) local id = unit_id(u); if not seen[id] then seen[id] = true; table.insert(ours, u); end; end;
    local ok = pcall(function()
        local armies = bm:get_player_alliance():armies();
        for a = 1, armies:count() do
            local army = armies:item(a);
            local list = army:units();
            for i = 1, list:count() do add(list:item(i)); end;
            for r = 1, try(function() return army:num_reinforcement_units(); end, 0) or 0 do
                local coming = try(function() return army:get_reinforcement_units(r); end, nil);
                for i = 1, coming and coming:count() or 0 do add(coming:item(i)); end;
            end;
        end;
    end);
    if not ok or #ours == 0 then
        pcall(function()
            local list = T.player_army():units();
            for i = 1, list:count() do add(list:item(i)); end;
        end);
        local delegated = T.delegated_list();
        for i = 1, #delegated do if delegated[i].unit then add(delegated[i].unit); end; end;
    end;
    local enemy = {};
    local sunits = T.enemy_sunits();
    for i = 1, #sunits do table.insert(enemy, sunits[i].unit); end;
    return strength_of(ours), strength_of(enemy), ours, enemy;
end;

-- Both sides' strength at the start of the battle, in the log (FORCES): what a fight looked like
-- on paper. An earlier try held the army back once the enemy was 1.5 times stronger; switched
-- in the middle of the fight it lost faster (field spot 3: 410 s and 25 enemy units left, against
-- 507 s and 22 without it), so the comparison is only logged for now.
-- T145 (15/12): `ours` is the whole alliance on purpose (an allied army makes the enemy weaker for
-- the objective's threshold too); `army` is the player's own army alone, for reading the log (an
-- army arriving as a reinforcement next to an AI ally: army=0 at the start).
function T.log_forces()
    local ours, enemy = T.forces();
    local own = {};
    pcall(function()
        local list = T.player_army():units();
        for i = 1, list:count() do table.insert(own, list:item(i)); end;
    end);
    -- T146: the game attaches reinforcing armies to the army they join (num_reinforcement_units);
    -- armies= above 1 in a player's log means other armies on his side that the mod does not read
    local armies = try(function() return bm:get_player_alliance():armies():count(); end, "?");
    local waiting = try(function() return T.player_army():num_reinforcement_units(); end, "?");
    T.log(string.format("FORCES ours=%.0f enemy=%.0f ratio=%.2f army=%.0f armies=%s reinforcing=%s mine=%s", ours, enemy,
        ours > 0 and enemy / ours or 99, strength_of(own), tostring(armies), tostring(waiting),
        tostring(try(function() return bm:local_army(); end, "?"))));
end;

function T.is_ambush()
    return try(function() return bm:battle_type() == "land_ambush"; end, false);
end;

local function melee_infantry(units)
    local n = 0;
    for i = 1, #units do
        local class = class_of(units[i]);
        if string.sub(class, 1, 3) == "inf" and class ~= "inf_mis" and standing(units[i]) then n = n + 1; end;
    end;
    return n;
end;

-- A small army of shooters who must come close to fire: it gains nothing by waiting.
local function short_ranged(units)
    local total, shooters, short = 0, 0, 0;
    for i = 1, #units do
        if standing(units[i]) then
            total = total + 1;
            if can_shoot(units[i]) then
                shooters = shooters + 1;
                if units[i]:missile_range() <= S.defence_attack_range then short = short + 1; end;
            end;
        end;
    end;
    return short * 2 > shooters and shooters * 3 >= total and total <= S.defence_attack_units, short, shooters, total;
end;

-- Part of our side still to come: waiting for it is right.
local function reinforcements_coming(our_units)
    for i = 1, #our_units do
        if not try(function() return our_units[i]:is_deployed(); end, true) then return true; end;
    end;
    return try(function()
        local armies = bm:get_player_alliance():armies();
        for a = 1, armies:count() do
            if armies:item(a):num_reinforcement_units() > 0 then return true; end;
        end;
        return false;
    end, false);
end;

-- Most of the army with the AI, now: a few units alone would be sent to die.
local function enough_delegated(sus, margin)
    return T.delegated_share(sus) >= S.objective_min_share - (margin or 0) - 0.0001;
end;

-- Field battles only: sieges keep their walls.
function T.defence_attack_now()
    if T.is_siege() then return false; end;
    if S.field_objective_ambush and T.is_ambush() then return true; end;   -- caught in an ambush (T238)
    if S.defence_attack_line <= 0 then return false; end;
    -- T282, decided once, with the armies as they start: losses and summons do not change the plan in the middle of the fight
    if T.state.thin_line == nil then
        local ours, enemy, our_units, enemy_units = T.forces();   -- the units the player keeps count too
        local line, their_line = melee_infantry(our_units), melee_infantry(enemy_units);
        local ratio = ours > 0 and enemy / ours or 99;
        local close, short, shooters, total = short_ranged(our_units);
        T.state.thin_line = their_line > 0 and line <= their_line * S.defence_attack_line and ratio <= S.defence_attack_ratio
            and close and not reinforcements_coming(our_units);
        T.log(string.format("DEFENCE %s melee infantry ours=%d enemy=%d ratio=%.2f short-range shooters=%d/%d units=%d",
            T.state.thin_line and "attacks" or "waits", line, their_line, ratio, short, shooters, total));
    end;
    return T.state.thin_line and enough_delegated(T.delegated_list());
end;

-- A defender who attacks, for the nudges: no longer once the player has taken most of the army back.
function T.defence_attacking(sus)
    local state = T.state;
    return state.defence_attack and (not state.thin_line or enough_delegated(sus, S.objective_hysteresis)) or false;
end;

-- The player's order (auto_combat_ai_tactics_order.lua, T309): his units stay around his lord or hold their place.
function T.waiting() return T.order == "lord" or T.order == "hold"; end;

function T.force_attack_plan()
    if T.mode == "observe" or T.waiting() or not (T.player_attacks() or T.defence_attack_now()) then return; end;
    local alliance = try(function() return bm:get_player_alliance(); end, nil);
    if alliance then
        local ok = pcall(function() alliance:force_ai_plan_type_attack(); end);
        if ok and not T.player_attacks() then T.state.defence_attack = true; end;   -- T223
        T.log("attack plan forced ok=" .. tostring(ok));
    end;
end;

local function unit_line(su, idle_since, now, enemies)
    local unit = su.unit;
    local nearest = 99999;
    for i = 1, #enemies do
        local d = distance(unit, enemies[i]);
        if d < nearest then nearest = d; end;
    end;
    local target = try(function() return unit:current_target(); end, nil);
    local x, z = xz_of(unit);
    local ammo = try(function() return unit:ammo_left(); end, nil);
    return "UNIT " .. unit_id(unit) .. " " .. unit_type(unit)
        .. " class=" .. class_of(unit) .. (is_large(unit) and " large=1" or "")
        .. " ctrl=" .. control_state(unit)
        .. " ammo=" .. tostring(ammo)
        .. " idle=" .. (idle_since and string.format("%.0fs", (now - idle_since) / 1000) or "0")
        .. " melee=" .. (in_melee(unit) and 1 or 0)
        .. " target=" .. (target and unit_id(target) or "-")
        .. " nearest_enemy=" .. string.format("%.0f", nearest)
        .. " pos=" .. string.format("%.0f,%.0f", tonumber(x) or 0, tonumber(z) or 0)
        .. " hp=" .. string.format("%.0f%%", (try(function() return unit:unary_hitpoints(); end, 1) or 1) * 100)
        .. (target and (" target_class=" .. class_of(target)) or "")
        .. " kills=" .. tostring(try(function() return unit:number_of_enemies_killed(); end, "?"));
end;

-- One tick, timed: the cost shows in the STATE lines (cpu=average/max ms per tick, without the
-- log writing, measured apart: log=average/max ms per write).
function T.tick()
    local t0 = cpu_clock();
    -- unit facts cached for this tick only (T190), dropped even when the tick fails
    memo = new_memo();
    local ok, err = pcall(T.tick_body);
    memo = nil;
    -- never thrown on: the game's timer list calls callbacks without pcall, and an error there
    -- can stop every timer of the battle, other mods' and CA's included (Lua review, 03/12)
    if not ok then
        T.tick_errors = (T.tick_errors or 0) + 1;
        if T.tick_errors <= 20 then T.log("TICK_ERROR " .. tostring(err)); end;
        return;
    end;
    local t1 = cpu_clock();
    local state = T.state;
    if state and t0 and t1 then
        local ms = (t1 - t0) * 1000;
        state.cpu_total = (state.cpu_total or 0) + ms;
        state.cpu_ticks = (state.cpu_ticks or 0) + 1;
        if ms > (state.cpu_max or 0) then state.cpu_max = ms; end;
        if ms > S.cpu_slow_ms then state.cpu_slow = (state.cpu_slow or 0) + 1; end;
    end;
    if not state or state.ticks % S.log_flush_ticks == 0 or now_ms() < (state.flush_until or 0) then T.flush_log(); end;
end;

function T.cpu_text()
    local state = T.state;
    if not state or not state.cpu_ticks or state.cpu_ticks == 0 then return "n/a"; end;
    local text = string.format("%.2f/%.2fms slow=%d/%d", state.cpu_total / state.cpu_ticks, state.cpu_max or 0,
        state.cpu_slow or 0, state.cpu_ticks);
    local w = T.log_writes;
    if w and w.count > 0 then text = text .. string.format(" log=%.2f/%.2fms", w.total / w.count, w.max); end;
    return text;
end;

-- T243 (FreddieM: the buttons vanish during a battle): a line when the AI button changes, written at once when it is gone.
function T.watch_button(state)
    local button = auto_combat_ai.button_ai;
    if not button or (state.button_lines or 0) >= 20 then return; end;
    local seen = try(function() return button:VisibleFromRoot() and "visible" or "hidden"; end, "lost");
    if seen == state.button_seen then return; end;
    local first = state.button_seen == nil;
    state.button_seen, state.button_lines = seen, (state.button_lines or 0) + 1;
    T.log("AI_BUTTON " .. seen .. " " .. try(function()
        local x, y = button:Position();
        local w, h = core:get_screen_resolution();
        return string.format("at=%d,%d screen=%dx%d", x, y, w, h);
    end, "at=?"));
    if not first and seen ~= "visible" then T.flush_log(true); end;
end;

function T.tick_body()
    if not T.active or auto_combat_ai.current_phase ~= aca_util.DEPLOYED or not T.assist_this_battle() then
        T.stop("battle_state");
        return;
    end;

    local state = T.state;
    state.ticks = state.ticks + 1;
    local now = now_ms();
    if now < (state.flush_until or 0) then T.log("ALIVE"); end;
    T.watch_button(state);
    T.duel_answer(state);
    if T.duel_hold(now) then return; end;
    if T.order and aca_order.apply() then return; end;

    local sus, friends = {}, {};
    local all = T.delegated_list();
    for i = 1, #all do
        local su = all[i];
        local id = unit_id(su.unit);
        if T.is_delegated(su) and standing(su.unit) then
            table.insert(sus, su);
            table.insert(friends, su.unit);
        elseif state.held[id] then
            state.held[id].max = 0;   -- it routs, its order is lost: back to the AI once it stands
        end;
    end;

    if #sus ~= state.last_count then
        if state.last_count and #sus > state.last_count then
            -- the player's army arriving as a reinforcement (T206) or summons
            if state.last_count == 0 and not state.army_seen then
                T.log("ARMY arrived delegated=" .. #sus);
                state.flush_until = now + 60000;   -- T234: a line at every tick, written at once, for a minute
            end;
            state.army_seen = true;
            T.force_attack_plan();
        end;
        state.last_count = #sus;
    end;

    local siege = T.is_siege();
    local enemies = T.collect_enemy_units();
    -- every enemy once (summons too, when they appear): which unit is which in the log
    for i = 1, #enemies do
        local eid = unit_id(enemies[i]);
        if not state.enemy_seen[eid] then
            state.enemy_seen[eid] = true;
            T.log("ENEMY " .. eid .. " " .. unit_type(enemies[i]) .. " class=" .. class_of(enemies[i]));
        end;
    end;
    if S.clear_shot and T.mode == "assist" and not siege then   -- all our side: units the player keeps, allies, those that run
        state.enemies, state.our_side = enemies, aca_abilities and aca_abilities.our_side({}, friends) or friends;
        state.our_xz = {};
        for i = 1, #state.our_side do
            local x, z = xz_of(state.our_side[i]);
            if x then table.insert(state.our_xz, { x, z, unit_id(state.our_side[i]) }); end;
        end;
        state.enemy_xz = {};
        for i = 1, #enemies do
            local x, z = xz_of(enemies[i]);
            if x then table.insert(state.enemy_xz, { x, z, enemies[i] }); end;
        end;
    end;
    local centre = (T.mode == "assist") and T.centre(friends) or nil;
    T.centre_weight_now = siege and S.siege_centre_weight or S.centre_weight;
    local acting = T.mode == "assist" or T.mode == "plan";
    if acting then T.update_objective(sus, now); end;

    -- how many of our units already attack each enemy (to concentrate the nudged units)
    local targeted_by = {};
    for i = 1, #friends do
        local target = try(function() return friends[i]:current_target(); end, nil);
        if target then
            local id = unit_id(target);
            targeted_by[id] = (targeted_by[id] or 0) + 1;
        end;
    end;
    local player_alliance = try(function() return bm:get_player_alliance(); end, nil);
    -- not in an ambush (30/12, caught in one): the mortar held 42 s behind while the army marched, and the army was
    -- lost at 574 s where it holds the 900 s without
    if not siege and not T.is_ambush() then T.aim_guns(sus, friends, enemies, player_alliance, now); end;
    -- one of ours still fighting: the fight is not over, chasing the routed can wait (T118)
    local fighting = false;
    if S.no_chase then
        for i = 1, #friends do
            if in_melee(friends[i]) then fighting = true; break; end;
        end;
    end;

    if S.siege_wave and T.mode == "assist" and not T.waiting() then T.siege_wave(sus, enemies, now, player_alliance, targeted_by); end;
    local assault = S.siege_push and siege and T.mode == "assist" and T.player_attacks() and not T.waiting();

    local defending = T.waiting() or not T.player_attacks() and not T.defence_attacking(sus);
    local idle_after = siege and S.siege_idle_ms or S.field_idle_ms;
    local still_after = siege and S.siege_still_ms or S.field_still_ms;
    local idle, stuck, melee, nudged = 0, 0, 0, 0;
    local states = { ai = 0, player = 0, script = 0, ["?"] = 0 };

    for i = 1, #sus do
        local su = sus[i];
        local unit = su.unit;
        local id = unit_id(unit);
        local s = control_state(unit);
        states[s] = (states[s] or 0) + 1;
        if in_melee(unit) then melee = melee + 1; end;
        -- held for the wave, or by an order of the script: no other order (its own rule brings it back)
        local resting = T.mode == "assist" and (T.rest(su, enemies) or T.holding(su, now));
        if acting and not resting then T.guard_control(su, now); end;

        -- where the unit stands, and since when
        local x, z = xz_of(unit);
        local anchor = state.anchor[id];
        if x and z and (not anchor or math.sqrt((x - anchor.x) ^ 2 + (z - anchor.z) ^ 2) > S.still_radius) then
            anchor = { x = x, z = z, t = now };
            state.anchor[id] = anchor;
        end;

        -- A shooter whose ammunition went down recently is firing, even when the game reports
        -- no current target (seen in a real siege: a mortar firing over the walls for minutes).
        local ammo = try(function() return unit:ammo_left(); end, nil);
        if ammo then
            local previous = state.ammo[id];
            if previous and ammo < previous then state.last_shot[id] = now; end;
            state.ammo[id] = ammo;
        end;
        local detect_firing = (siege and S.siege_firing_detection) or (not siege and S.firing_detection);
        local firing = detect_firing and state.last_shot[id] ~= nil
            and now - state.last_shot[id] <= S.firing_window_ms;

        if S.clear_shot and T.mode == "assist" and not siege and not resting and not in_melee(unit)
            and (not state.last_nudge[id] or now - state.last_nudge[id] >= S.cooldown_ms)
            and T.clear_shot(su, centre, player_alliance, targeted_by, now) then
            resting = true;   -- no other order this tick
        end;

        if T.mode == "assist" and S.protect_heroes and T.is_character(unit) then
            local last = state.last_protect[id];
            if (not last or now - last >= S.protect_cooldown_ms) and T.protect(su, centre) then
                state.last_protect[id] = now;
                state.last_nudge[id] = now;   -- no nudge right after: let it walk back
                if anchor then anchor.t = now; end;
            end;
        end;

        -- cavalry stuck in a long melee: pull back, the AI charges again (cycle charge)
        if in_melee(unit) then
            state.melee_since[id] = state.melee_since[id] or now;
        else
            state.melee_since[id] = nil;
        end;
        if not resting and T.mode == "assist" and S.cycle_charge and state.melee_since[id]
            and not siege and now - state.melee_since[id] >= S.cycle_after_ms and T.is_cavalry(unit) then
            local last = state.last_cycle[id];
            if (not last or now - last >= S.cycle_cooldown_ms) and T.cycle(su, enemies) then
                state.last_cycle[id] = now;
                state.last_nudge[id] = now;
                state.melee_since[id] = nil;
                if anchor then anchor.t = now; end;
            end;
        end;

        local reason = nil;
        if firing then
            state.idle_since[id] = nil;
        elseif is_idle(unit) then
            idle = idle + 1;
            state.idle_since[id] = state.idle_since[id] or now;
            if now - state.idle_since[id] >= idle_after then
                reason = string.format("idle=%.0fs", (now - state.idle_since[id]) / 1000);
            end;
        else
            state.idle_since[id] = nil;
        end;
        if not reason and not firing and anchor and now - anchor.t >= still_after and not is_engaging(unit) then
            reason = string.format("still=%.0fs", (now - anchor.t) / 1000);
        end;
        -- it moves, but comes no closer to the enemy (milling about in front of a gate)
        if assault and not resting then
            T.track_progress(unit, id, enemies, now);
            if not reason and T.stalled(id, now) then
                reason = string.format("stall=%.0fs", (now - state.progress[id].t) / 1000);
            end;
        end;
        if not reason and fighting and not in_melee(unit) then
            local target = try(function() return unit:current_target(); end, nil);
            if target and not standing(target) then
                state.chase_since[id] = state.chase_since[id] or now;
                if now - state.chase_since[id] >= S.chase_ms then
                    reason = string.format("chase=%.0fs", (now - state.chase_since[id]) / 1000);
                end;
            else
                state.chase_since[id] = nil;
            end;
        end;
        -- T218: a lord or hero that stays out of a melee our units fight next to it joins it (a strong
        -- fighter left out loses the fight; a caster is still cast for by the AI between orders)
        -- (not while it shoots: a fresh order every 15 s would break off a hero's or lord's fire)
        if not reason and S.lord_join_ms > 0 and not siege and not firing and not in_melee(unit) and T.is_character(unit)
            and try(function() return unit:unary_hitpoints(); end, 0) >= S.lord_join_hp then
            local near = 0;
            for i = 1, #friends do
                local f = friends[i];
                if f ~= unit and in_melee(f) and distance(unit, f) <= S.lord_join_range then near = near + 1; end;
            end;
            if near >= S.lord_join_min then
                state.join_since[id] = state.join_since[id] or now;
                if now - state.join_since[id] >= S.lord_join_ms then
                    reason = string.format("join=%.0fs", (now - state.join_since[id]) / 1000);
                end;
            else
                state.join_since[id] = nil;
            end;
        else
            state.join_since[id] = nil;
        end;
        if resting then reason = nil; end;
        -- a wavering unit is not sent into a fight again: it would break (T167, idea seen in
        -- Unified Tactics); the AI keeps it, our nudge waits until its morale holds
        if reason and S.skip_wavering and try(function() return unit:is_wavering(); end, false) then
            reason = nil;
        end;
        if reason and defending and not T.fight_is_near(unit, friends, enemies) then
            reason = nil;   -- defending: waiting in position until the fight comes is the plan
        end;

        if reason then
            stuck = stuck + 1;
            local last = state.last_nudge[id];
            if T.mode == "assist" and #enemies > 0
                and (not last or now - last >= S.cooldown_ms)
                and T.nudge(su, enemies, centre, player_alliance, reason, targeted_by) then
                state.last_nudge[id] = now;
                if anchor then anchor.t = now; end;   -- give the order time to move the unit
                nudged = nudged + 1;
                state.nudges = state.nudges + 1;
                state.chase_since[id] = nil;
                state.join_since[id] = nil;
            end;
        end;
    end;

    -- Winds of magic of the player's army: a drop between two ticks means spells were cast (by
    -- the game's AI when it has the casters). Logged: does the AI cast the lord's and heroes' spells?
    local winds = try(function() return T.player_army():winds_of_magic_current(); end, nil);
    if type(winds) == "number" then
        if state.winds and state.winds - winds >= S.winds_drop_min then
            state.winds_spent = (state.winds_spent or 0) + (state.winds - winds);
            state.winds_drops = (state.winds_drops or 0) + 1;
        end;
        state.winds = winds;
    end;

    if nudged > 0 or state.ticks % S.state_every_ticks == 1 then
        T.log("STATE units=" .. #sus .. " idle=" .. idle .. " stuck=" .. stuck .. " melee=" .. melee
            .. " nudged=" .. nudged .. " enemies=" .. #enemies
            .. " control ai/player/script=" .. states.ai .. "/" .. states.player .. "/" .. states.script
            .. (state.winds and string.format(" winds=%.0f spent=%.0f drops=%d", state.winds,
                state.winds_spent or 0, state.winds_drops or 0) or "")
            .. " cpu=" .. T.cpu_text());
    end;
    -- one line per unit: about 8 engine calls and an enemy loop each, so only when the log is written
    if S.write_log and state.ticks % S.units_every_ticks == 1 then
        for i = 1, #sus do
            T.log(unit_line(sus[i], state.idle_since[unit_id(sus[i].unit)], now, enemies));
        end;
        local foes = {};
        for i = 1, #enemies do
            foes[i] = unit_id(enemies[i]) .. string.format("=%.0f%%", (try(function() return enemies[i]:unary_hitpoints(); end, 0) or 0) * 100);
        end;
        T.log("FOES " .. table.concat(foes, " "));
    end;
end;

-- MCT / config file options (aca_config_manager defaults: tactics_*). A run_e2e.ps1 battle
-- chooses its own mode and always writes the log. Read at battle start, not at load: the e2e
-- driver (zz_aac_e2e_battle.lua) loads after this file.
-- run_e2e.ps1 -Settings "key=value,key=value": test one variant of the settings without editing
-- the code. Only existing keys are changed; true/false and numbers are converted.
-- Bench variants (`run_e2e.ps1 -Settings "key=value,..."`): `into` is the settings table (the
-- tactics' own by default); `prefix` picks the keys meant for another module ("ab_" for the
-- abilities: ab_unit_abilities=true).
function T.apply_overrides(text, into, prefix)
    local applied = {};
    local dst = into or S;
    if type(text) ~= "string" then return applied; end;
    for name, value in string.gmatch(text, "([%w_]+)=([%w_%.%-]+)") do
        local key = name;
        if prefix then
            key = string.sub(name, 1, string.len(prefix)) == prefix and string.sub(name, string.len(prefix) + 1) or nil;
        end;
        -- converted to the setting's own type; a value of another type is left out
        local kind = key and type(dst[key]);
        local v = nil;
        if kind == "boolean" and (value == "true" or value == "false") then v = value == "true";
        elseif kind == "number" then v = tonumber(value);
        elseif kind == "string" then v = value; end;
        if v ~= nil then
            dst[key] = v;
            table.insert(applied, name .. "=" .. tostring(v));
        end;
    end;
    return applied;
end;

local function apply_player_options(e2e_mode)
    local cfg = try(function() return auto_combat_ai:get_config(); end, nil);
    if type(cfg) ~= "table" then return; end;
    if not e2e_mode then
        if cfg.tactics_mode == "assist" or cfg.tactics_mode == "plan" then
            T.mode = cfg.tactics_mode;
        elseif cfg.tactics_mode == "off" or cfg.tactics_mode == false then
            T.mode = "off";
        end;
        S.write_log = cfg.tactics_write_log == true;
    end;
    if cfg.tactics_in_field ~= nil then S.assist_field = cfg.tactics_in_field and true or false; end;
    if cfg.tactics_in_defence ~= nil then S.assist_defence = cfg.tactics_in_defence and true or false; end;
    if cfg.tactics_build_defences ~= nil then S.build_defences = cfg.tactics_build_defences and true or false; end;
    if cfg.auto_start_battle ~= nil then S.auto_start_battle = cfg.auto_start_battle and true or false; end;
    if cfg.tactics_spare_own_men ~= nil then S.clear_shot = cfg.tactics_spare_own_men and true or false; end;
    if cfg.tactics_cavalry_cycle ~= nil then S.cycle_charge = cfg.tactics_cavalry_cycle and true or false; end;
    if cfg.tactics_protect_heroes ~= nil then S.protect_heroes = cfg.tactics_protect_heroes and true or false; end;
    local siege_s = tonumber(cfg.tactics_siege_idle_seconds);
    if siege_s and siege_s > 0 then
        S.siege_idle_ms = siege_s * 1000;
        S.siege_still_ms = S.siege_idle_ms + 7000;
    end;
    local field_s = tonumber(cfg.tactics_field_idle_seconds);
    if field_s and field_s > 0 then
        S.field_idle_ms = field_s * 1000;
        S.field_still_ms = S.field_idle_ms + 10000;
    end;
end;

function T.apply_config()
    local e2e_mode = _G.auto_combat_ai_mode;
    if e2e_mode then
        T.mode = e2e_mode;
        S.write_log = true;
    end;
    apply_player_options(e2e_mode);
    T.overrides = T.apply_overrides(_G.auto_combat_ai_e2e_settings);   -- last: test variants win
end;

-- Units on an order of the script: back to the planner, nobody else would do it.
function T.release_holds(why)
    local all = T.delegated_list();
    for i = 1, #all do
        local id = unit_id(all[i].unit);
        local hold = T.state.held[id];
        if hold and hold.after then pcall(hold.after, why); end;   -- fire at will again (HOLD_FIRE)
        if hold or T.state.resting[id] then T.back_to_planner(all[i], now_ms()); end;
    end;
    if T.state.wave then T.state.wave = false; end;
end;

-- The player changed an option during the battle (MCT panel): it counts from now on.
function T.options_changed()
    T.apply_config();
    if aca_order and auto_combat_ai.current_phase >= aca_util.DEPLOYMENT then aca_order.update(); end;
    if auto_combat_ai.current_phase ~= aca_util.DEPLOYED then return; end;   -- read again at the start of the battle
    local on = T.mode ~= "off" and T.assist_this_battle();   -- field and defence options count too
    if T.active and (not on or T.mode ~= "assist") then   -- the other modes keep no unit on an order
        T.release_holds("option");
    end;
    if T.active and not on then
        if T.waiting() then aca_order.set("attack", "option"); end;
        if T.order then aca_order.apply(); end;
        T.clear_objective("option");
        T.stop("option");
    elseif not T.active and on then
        T.start("option");
    end;
end;

-- Multiplayer: every player's script reads its own side (player army, attacker or defender, HUD),
-- and these orders were never tested between two players. AI General 3's own control (tested
-- in multiplayer by its players) stays; our tactics and army abilities stay off.
function T.multiplayer_off()
    return not S.multiplayer and try(function() return bm:is_multiplayer(); end, false) and true or false;
end;

function T.start(reason)
    if T.active then return; end;
    T.apply_config();
    -- started again in the same battle (options): the log goes on, and what was decided with the armies as they stood stays
    local fresh = not T.begun;
    T.begun = true;
    local before = not fresh and T.state or {};
    if T.mode == "off" then T.log("tactics off: option", fresh); return; end;
    if T.multiplayer_off() then
        T.log("tactics off: multiplayer battle", fresh);
        return;
    end;
    T.log_writes = nil;
    if not T.assist_this_battle() then
        T.log("tactics idle: player_attacks=" .. tostring(T.player_attacks()) .. " siege=" .. tostring(T.is_siege()), fresh);
        return;
    end;
    T.active = true;
    T.tick_errors, T.build_tick_errors = 0, 0;   -- the 20 logged errors are counted per battle
    T.state = { ticks = 0, idle_since = {}, last_nudge = {}, anchor = {}, nudges = 0, reattached = 0,
                ammo = {}, last_shot = {}, kills = {}, no_clear = {}, last_order = {}, avoid = {}, last_protect = {}, protects = 0,
                melee_since = {}, last_cycle = {}, cycles = 0,
                player_since = {}, last_guard = {}, guards = 0,
                enemy_seen = {}, resting = {}, rejoins = 0, chase_since = {}, join_since = {},
                held = {}, progress = {}, gate_avoid = {}, gate_owner = before.gate_owner or {},   -- a gate we took since is not shut again
                aim_over = before.aim_over,
                thin_line = before.thin_line, defence_attack = before.defence_attack,
                objective_ratio = before.objective_ratio, objective_min = before.objective_min };
    if before.wave ~= nil then T.state.wave = false; end;   -- the assault is under way: nobody waits for a second one
    T.log("tactics " .. T.version .. " started mode=" .. tostring(T.mode)
        .. " reason=" .. tostring(reason)
        .. " siege=" .. tostring(T.is_siege())
        .. " battle_type=" .. try(function() return tostring(bm:battle_type()); end, "?")
        .. " delegated=" .. tostring(#T.delegated_list())
        .. " overrides=" .. ((T.overrides and #T.overrides > 0) and table.concat(T.overrides, ",") or "none"), fresh);
    -- T206 (Xherdos, 14/12: his army reinforcing an AI lord, the log kept only the line above): the
    -- rest of the start cannot keep the tick from starting, and an error there is written at once
    local ok, err = pcall(T.start_rest);
    if not ok then T.log("START_ERROR " .. tostring(err)); end;
    T.flush_log();
    bm:remove_process(TICK_PROCESS);
    bm:repeat_callback(function() T.tick(); end, S.tick_ms, TICK_PROCESS);
    if T.build and T.build.fight and not T.build.broken then   -- T.stop ended the building
        bm:remove_process("aca_build_defences");
        bm:repeat_callback(function() T.build_tick(); end, S.build_tick_ms, "aca_build_defences");
    end;
    if S.debug_toggle_test then T.toggle_test(); end;
end;

-- Each step on its own (analysis 15/12): an error in one no longer skips the others.
local function start_step(name, fn)
    local ok, err = pcall(fn);
    if not ok then T.log("START_ERROR " .. name .. " " .. tostring(err)); end;
end;

function T.start_rest()
    start_step("forces", T.log_forces);
    start_step("build_notes", function()
        if T.flush_build_notes then T.flush_build_notes(); end;
    end);
    T.build_notes = nil;   -- even after an error: later BUILD lines go to the log directly
    start_step("large", T.set_large_reference);
    start_step("gates", function()
        if next(T.state.gate_owner) then return; end;   -- read at the start of the battle
        for _, gate in pairs(bm:get_fort_gate_buildings()) do T.state.gate_owner[gate] = gate:alliance_owner_id(); end;
    end);
    -- T234: whether every battle timer runs through the main file's guard (TIMER_ERROR lines)
    start_step("timers", function() T.log("TIMERS guarded=" .. tostring(bm.aca_timers_guarded == true)); end);
    -- no delegated unit yet (the player's army arriving as a reinforcement, T206): the plan is
    -- forced when it arrives (tick_body), not now on the allied army alone
    start_step("attack_plan", function()
        -- the defender's choice with the armies as they start, even when the units are given to the AI later (T282)
        if not T.player_attacks() then T.defence_attack_now(); end;
        local here = 0;
        local list = T.delegated_list();
        for i = 1, #list do
            if standing(list[i].unit) then here = here + 1; end;
        end;
        T.state.last_count = here;   -- units given before the first tick count as arriving
        if here > 0 then T.force_attack_plan(); end;
    end);
end;

-- reference for "large" infantry (ogres, minotaurs...): the biggest infantry unit of the battle
function T.set_large_reference()
    if S.large_men_share > 0 then
        local all = {};
        pcall(function()
            local units = T.player_army():units();
            for i = 1, units:count() do table.insert(all, units:item(i)); end;
        end);
        local enemies = T.collect_enemy_units();
        for i = 1, #enemies do table.insert(all, enemies[i]); end;
        T.log("LARGE reference_men=" .. tostring(T.set_reference_men(all)));
    else
        T.reference_men = nil;
    end;
end;

---------------------------------------------------------------------------------------------
-- T206 (bench only, debug_toggle_test): a player reported units that stay idle after being taken
-- back with the AI button, given an order and handed back, and other units he could no longer take
-- back. This replays it: at 40 s, 4 delegated units are taken back (set_ai_enabled, as the button
-- does) and walked 40 m (as a player order would); at 60 s they are handed back; until 120 s their
-- state is logged every 5 s; at 90 s two other delegated units are taken back, to check that the
-- button still works on units that moved on their own.
---------------------------------------------------------------------------------------------
local function toggle_state(su)
    local u = su.unit;
    local in_planner = false;
    local planner = auto_combat_ai.player_ai;
    for i = 1, #((planner and planner.sunit_list) or {}) do
        if planner.sunit_list[i] == su then in_planner = true; break; end;
    end;
    local id = unit_id(u);
    -- the AI button only sees the units whose card it finds (more than 20 units: Adjustable Army Size)
    local card = false;
    pcall(function()
        aca_util.for_each_accessible_unit_card(function(_, card_id)
            if card_id == id then card = true; return true; end;
        end);
    end);
    return id .. " card=" .. tostring(card) .. " aca=" .. tostring(su.aca_ai_controlled and true or false)
        .. " ai=" .. tostring(try(function() return u:is_ai_controlled(); end, "?"))
        .. " planner=" .. tostring(in_planner)
        .. " overridden=" .. tostring(auto_combat_ai.units_overridden ~= nil and auto_combat_ai.units_overridden[id] ~= nil)
        .. " idle=" .. tostring(try(function() return u:is_idle(); end, "?"));
end;

function T.toggle_test()
    local test = { picked = {}, others = {}, last_pos = {} };
    local function ids_of(list)
        local ids = {};
        for i = 1, #list do ids[i] = unit_id(list[i].unit); end;
        return ids;
    end;
    local function step(name, fn)
        if not T.active then return; end;   -- the battle ended: no order after the victory
        local ok, err = pcall(fn);
        if not ok then T.log("TOGGLE " .. name .. " error=" .. tostring(err)); end;
    end;
    bm:callback(function() step("off", function()
        -- the last units of the army: beyond the 20th with a bigger army (T206)
        local list = T.delegated_list();
        for i = #list, 1, -1 do
            local su = list[i];
            local lord = try(function() return su.unit:is_commanding_unit(); end, true);
            -- debug_toggle_lord (T234, Xherdos 15/12: taking the lord back stopped everything): the lord only
            if #test.picked < 4 and ((S.debug_toggle_lord and lord) or (not S.debug_toggle_lord and not lord)) then
                table.insert(test.picked, su);
            end;
        end;
        T.log("TOGGLE army delegated=" .. #list);
        auto_combat_ai:set_ai_enabled(ids_of(test.picked), false, true, false);
        for i = 1, #test.picked do
            local su = test.picked[i];
            local p = pos_of(su.unit);
            -- what a player order does: the unit walks, then stays with the player
            pcall(function()
                su.uc:goto_location(ground(v(p:get_x() + 40, 0, p:get_z())), false);
                su.uc:release_control();
            end);
            T.log("TOGGLE off " .. toggle_state(su));
        end;
    end); end, 40000, "aca_toggle_test_off");
    bm:callback(function() step("on", function()
        auto_combat_ai:set_ai_enabled(ids_of(test.picked), true, true, false);
        for i = 1, #test.picked do T.log("TOGGLE on " .. toggle_state(test.picked[i])); end;
    end); end, 60000, "aca_toggle_test_on");
    bm:callback(function() step("others", function()
        local list = T.delegated_list();
        for i = 1, #list do
            local su = list[i];
            local mine = false;
            for j = 1, #test.picked do if test.picked[j] == su then mine = true; end; end;
            if #test.others < 2 and not mine and not try(function() return su.unit:is_commanding_unit(); end, true) then
                table.insert(test.others, su);
            end;
        end;
        auto_combat_ai:set_ai_enabled(ids_of(test.others), false, true, false);
        for i = 1, #test.others do T.log("TOGGLE others_off " .. toggle_state(test.others[i])); end;
    end); end, 90000, "aca_toggle_test_others");
    for t = 65000, 120000, 5000 do
        bm:callback(function() step("watch", function()
            for i = 1, #test.picked do
                local su = test.picked[i];
                local id = unit_id(su.unit);
                local p = pos_of(su.unit);
                local moved = test.last_pos[id] and p and dist_pos(test.last_pos[id], p) or -1;
                test.last_pos[id] = p;
                T.log(string.format("TOGGLE watch t=%d moved=%.0f ", t / 1000, moved) .. toggle_state(su));
            end;
            for i = 1, #test.others do T.log("TOGGLE watch_others " .. toggle_state(test.others[i])); end;
        end); end, t, "aca_toggle_test_watch_" .. t);
    end;
end;

---------------------------------------------------------------------------------------------
-- settlement defence: towers and barricades (T161)
---------------------------------------------------------------------------------------------
-- In a settlement battle the player defends, with the army with the AI, the supplies buy towers
-- and barricades: the build spots nearest the enemy first, a spot that can take a tower before the
-- others, on each the dearest option the supplies still pay for. During the deployment, then all
-- battle long (the supplies grow during the fight, and a destroyed tower or barricade can be built
-- again: the spots are read again every build_rescan_ms; a spot the game does not let us use now,
-- enemies near it, waits for the next reading). Through the game's context system (the same calls
-- as the deployment panel; the idea came from AI Generalissimus, a player asked for it). One
-- purchase per tick, checked at the next one.
local BUILD_SLOTS = "ToggleableSlotList(PlayerArmyContext)";
local BUILD_SUPPLIES = 'BattleCurrencyManagerContext.GetArmyCurrencyForType(PlayerArmyContext, "supplies_currency")';
local BUILD_PROCESS = "aca_build_defences";

local function ctx(expr)
    return try(function() return common.get_context_value("CcoBattleRoot", "", expr); end, nil);
end;
local function ctx_on(value) return value == true or value == 1 or value == "true"; end;

-- the battle still answers after a context call (a context read during a battle state change
-- could break it): otherwise no more building this battle
local function battle_ok()
    return type(try(function() return bm:time_elapsed_ms(); end, nil)) == "number";
end;

-- The battle log is started over when the tactics start (Deployed): the deployment's lines wait
-- here and are written right after the start line; later lines go straight to the log.
function T.build_note(msg)
    if T.active and not T.build_notes then T.log(msg); return; end;
    local line = string.format("[%7.1fs] %s", now_ms() / 1000, tostring(msg));
    if out then pcall(out, ">>> Auto Combat AI tactics >>> " .. line); end;
    T.build_notes = T.build_notes or {};
    table.insert(T.build_notes, msg);
end;

function T.flush_build_notes()
    local notes = T.build_notes or {};
    T.build_notes = nil;
    for i = 1, #notes do T.log(notes[i]); end;
end;

function T.build_scan()
    local n = tonumber(ctx(BUILD_SLOTS .. ".Size")) or 0;
    local slots = {};
    for i = 0, math.min(n, S.build_max_slots) - 1 do
        local at = string.format("%s.At(%d)", BUILD_SLOTS, i);
        local ok, x, y, z = pcall(function() return common.get_context_value("CcoBattleRoot", "", at .. ".WorldPosition"); end);
        local slot = { i = i, at = at, x = ok and tonumber(x) or nil, z = ok and tonumber(z) or nil, options = {},
                       can = ctx_on(ctx(at .. ".CanInteract(PlayerArmyContext)")), built = ctx_on(ctx(at .. ".IsAnyEnabled")) };
        local count = tonumber(ctx(at .. ".BuildablesList.Size")) or 0;
        for j = 0, math.min(count, 6) - 1 do
            local cost = tonumber(ctx(string.format("%s.BuildablesList.At(%d).Cost(PlayerArmyContext.UniqueID)", at, j)));
            local icon = ctx(string.format("%s.BuildablesList.At(%d).IconPath(PlayerArmyContext)", at, j));
            icon = type(icon) == "string" and (string.match(icon, "([%w_]+)%.%a+$") or icon) or "?";
            if cost and cost >= 0 then
                table.insert(slot.options, { j = j, cost = cost, icon = icon, tower = string.match(icon, "tower") ~= nil });
            end;
        end;
        for k = 1, #slot.options do
            if slot.options[k].tower then slot.tower = true; end;
        end;
        if not battle_ok() then return nil; end;
        table.insert(slots, slot);
    end;
    return slots;
end;

-- the order: spots that take a tower first, then by distance to the enemy army
function T.build_plan(slots, ex, ez)
    local plan = {};
    for i = 1, #slots do
        local s = slots[i];
        if s.can and not s.built and #s.options > 0 then
            s.d = (s.x and ex) and math.sqrt((s.x - ex) ^ 2 + (s.z - ez) ^ 2) or 99999;
            table.insert(plan, s);
        end;
    end;
    table.sort(plan, function(a, b)
        if a.tower ~= b.tower then return a.tower == true; end;
        return a.d < b.d;
    end);
    return plan;
end;

-- the last purchase: built or not (at the next tick, or when the deployment ends)
function T.build_confirm(b)
    local s = b and b.sent;
    if not s then return; end;
    b.sent = nil;
    local built = ctx_on(ctx(s.at .. ".IsAnyEnabled"));
    if built then b.bought = (b.bought or 0) + 1; end;
    T.build_note(string.format("BUILD spot %d %s cost=%d %dm from the enemy: %s, supplies left %s", s.i, s.choice.icon,
        s.choice.cost, math.floor(s.d), built and "built" or "NOT built", tostring(ctx(BUILD_SUPPLIES))));
end;

-- Never thrown on, like T.tick: the game's timer list calls callbacks without pcall (T199).
function T.build_tick()
    local ok, err = pcall(T.build_tick_body);
    if not ok then
        T.build_tick_errors = (T.build_tick_errors or 0) + 1;
        if T.build_tick_errors <= 20 then T.log("BUILD_TICK_ERROR " .. tostring(err)); end;
    end;
end;

function T.build_tick_body()
    local b = T.build;
    if not b or b.done then return; end;
    if T.mode ~= "assist" or not S.build_defences then return; end;   -- option changed since: paused
    -- the AI must have the army (the player's own supplies are not ours to spend otherwise)
    -- (standing units only, the player's override excluded: review 03/12)
    if T.delegated_share(T.delegated_now()) < S.build_min_share then return; end;
    local now = now_ms();
    T.build_confirm(b);
    -- in the fight: the spots read again every build_rescan_ms (supplies grew, a tower fell)
    if b.fight and b.plan and now >= (b.next_scan or 0) then b.plan = nil; end;
    if not b.plan then
        local enemies = T.collect_enemy_units();
        local c = #enemies > 0 and T.centre(enemies) or nil;
        local ex, ez = coords(c);
        local slots = T.build_scan();
        if not slots then
            b.done, b.broken = true, true;
            T.build_note("BUILD stopped: the battle did not answer after a context read");
            return;
        end;
        b.plan, b.next = T.build_plan(slots, ex, ez), 1;
        b.next_scan = now + S.build_rescan_ms;
        local supplies = tonumber(ctx(BUILD_SUPPLIES)) or 0;
        b.supplies0 = b.supplies0 or supplies;
        if not b.fight or #b.plan ~= (b.free_noted or -1) then
            b.free_noted = #b.plan;
            T.build_note(string.format("BUILD %s spots=%d free=%d supplies=%d", b.fight and "fight" or "deployment",
                #slots, #b.plan, supplies));
        end;
        return;
    end;
    local supplies = tonumber(ctx(BUILD_SUPPLIES)) or 0;
    while b.next <= #b.plan do
        local s = b.plan[b.next];
        b.next = b.next + 1;
        local best = nil;
        for k = 1, #s.options do
            local o = s.options[k];
            if o.cost <= supplies and (not best or o.cost > best.cost) then best = o; end;
        end;
        -- in the fight the spot may be in enemy hands or built meanwhile: the next reading sees it
        local usable = best and (not b.fight or (ctx_on(ctx(s.at .. ".CanInteract(PlayerArmyContext)"))
            and not ctx_on(ctx(s.at .. ".IsAnyEnabled"))));
        if usable then
            s.choice = best;
            local ok = pcall(function()
                common.call_context_command("CcoBattleRoot", "", string.format("%s.BuildablesList.At(%d).PrimaryAction", s.at, best.j));
            end);
            if not battle_ok() then
                b.done, b.broken = true, true;
                T.build_note("BUILD stopped: the battle did not answer after a build command");
                return;
            end;
            if ok then b.sent = s; end;
            return;   -- one purchase per tick
        end;
    end;
    if not b.fight then
        b.done = true;
        T.build_note(string.format("BUILD deployment done: %d built, supplies %d -> %d", b.bought or 0, b.supplies0 or 0, supplies));
    end;
end;

-- Option auto_start_battle (T179): with the whole army with the AI, the battle starts without a click. One unit taken
-- back, a pause or a cutscene: the wait starts again.
local START_PROCESS = "aca_auto_start_battle";
function T.auto_start_tick(a)
    local function button(...)
        local uic = find_uicomponent(core:get_ui_root(), ...);
        return uic and uic:VisibleFromRoot() and uic:CurrentState() ~= "inactive" and uic or nil;
    end;
    local t = now_ms();
    if t == a.last then a.since = nil; return; end;   -- the game is paused: battle time stands still
    a.last = t;
    if not S.auto_start_battle or T.paused() or T.delegated_share(T.delegated_now()) < 1 then a.since = nil; return; end;
    local start = button("finish_deployment", "deployment_end_sp", "button_battle_start");
    if not start then
        a.since = nil;
        local winds = button("winds_of_magic", "pre_deployment_parent", "button_start_deployment");
        if winds then winds:SimulateLClick(); end;
        return;
    end;
    a.since = a.since or now_ms();
    local building = T.build and not T.build.done;
    if now_ms() - a.since < (building and S.auto_start_build_ms or S.auto_start_ms) then return; end;
    a.since = nil;   -- a click without effect: again after the same wait
    T.build_note("AUTO START the battle starts by itself");
    start:SimulateLClick();
end;

bm:register_phase_change_callback("Deployment", function()
    T.build, T.build_notes = nil, nil;   -- nothing left from an earlier battle
    T.begun, T.state = nil, nil;
    T.apply_config();
    if not T.multiplayer_off() then
        local a = {};
        bm:remove_real_callback(START_PROCESS);
        bm:repeat_real_callback(function() try(function() T.auto_start_tick(a); end); end, 1000, START_PROCESS);
    end;
    if T.mode ~= "assist" or not S.build_defences or T.multiplayer_off() then return; end;
    if T.player_attacks() or not T.is_siege() then return; end;
    T.build = { bought = 0 };
    bm:remove_process(BUILD_PROCESS);
    bm:repeat_callback(function() T.build_tick(); end, S.build_tick_ms, BUILD_PROCESS);
end);
bm:register_phase_change_callback("Deployed", function()
    bm:remove_real_callback(START_PROCESS);
    local b = T.build;
    if not b then return; end;
    T.build_confirm(b);
    T.build_note(string.format("BUILD deployment over: %d built", b.bought or 0));
    -- the fight: building goes on (stopped with the tactics, T.stop)
    if S.build_in_fight and not b.broken then
        b.fight, b.done, b.plan = true, false, nil;
    else
        bm:remove_process(BUILD_PROCESS);
    end;
end);

-- AI General gives the units to the AI during Deployment/Deployed (handle_config_starting_mode);
-- start a little later, once that is done.
-- run_e2e.ps1 -Seed n shifts the start by n x 300 ms: battles are deterministic, so this is how
-- the test bench samples several outcomes of the same build.
bm:register_phase_change_callback("Deployed", function()
    local seed = tonumber(_G.auto_combat_ai_seed) or 0;
    bm:callback(function() T.start("deployed"); end, 1000 + seed * 300, "aca_tactics_start");
end);
bm:register_phase_change_callback("VictoryCountdown", function() T.stop("victory"); end);
bm:register_phase_change_callback("Complete", function() T.stop("complete"); end);
