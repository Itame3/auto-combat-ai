--[[
    Auto Combat AI - army abilities                                              version 1.15.0

    Our own module (not part of AI General 3). Army abilities are the faction/army powers on the
    right of the battle HUD (hud_battle > army_ability_container > army_ability_parent, one
    button_ability_<key> per ability). The game's AI planner never uses the player's army
    abilities, so when the player has given the army to the AI they were simply never cast.

    When the whole standing army is delegated (or the option says "always"), each ready army
    ability is cast once a real melee has started, at the enemy fighting the most of our units:
    heals, buffs and damage areas all hit the most units there, and summons land in the fight.
    If no melee happens for `wait_ms` after the first contact, it is cast at the enemy nearest to
    our army instead. One cast per tick at most.
    Strikes that hurt our own troops too go at enemies away from all of them (T261), and buffs made for our own
    units go on the one fighting there, heals on one that is wounded (T262): aca_army_targets.

    Loads after auto_combat_ai_tactics.lua (alphabetical order) and uses its helpers.
]]

if not auto_combat_ai or not aca_util or not aca_tactics then return; end;
if aca_abilities then return; end;

aca_abilities = {
    settings = {
        tick_ms = 2000,
        cluster_range = 40,       -- our units this close to an enemy in melee count for it
        min_cluster = 1,          -- at least this many of our units around the target
        contact_range = 240,      -- "contact": an enemy this close to one of our units
        wait_ms = 60000,          -- no melee this long after the first contact: cast anyway
        same_key_ms = 6000,       -- do not re-send the same ability while the UI catches up
        strike_margin = 10,       -- none of our units this close to the edge of a strike; 25 kept the archers on a wall safe (T261)
        ignored_after_ms = 4000,  -- still ready this long after a cast: the game ignored it
        when = "whole_army",      -- "whole_army" | "always" | "off"
        -- lords' and heroes' own abilities (T189: items such as potions, lord abilities), same
        -- option and button as the army abilities. On since T196 (nights 10-11, 04/12: Nagash
        -- with the potion of speed, 6 seeds x mixed and monsters: 12/12 wins against 10/12,
        -- monsters 596 s against 700 s, 99 against 100 units kept; the potion drunk 55 to 59 m
        -- before contact in every cast)
        unit_abilities = true,
        -- which kinds of the table (aca_self_abilities): "charge" (3: charge or speed buffs before
        -- contact, the only kind measured) or "all" (also 1: fight buffs in melee, which the
        -- game's own AI already drinks, night9; and 2: heals, also drunk first by the game's AI, night14, D032)
        unit_kinds = "charge",
        unit_heal_hp = 0.6,       -- a heal is drunk below this share of the hit points
        unit_recast_ms = 20000,   -- the same ability of the same character again after this long at least
        unit_max_casts = 3,       -- per ability and character in a battle (a cap: the uses left are read when the context gives them)
        unit_release_ms = 1500,   -- the cast holds the unit, checked this often, 3 checks at most
        unit_first_check_ms = 400, -- ...the first one sooner (T214): the 20 bench casts were all seen used at
                                   -- the first check, and a charge or speed boost cast 60 m out held the
                                   -- lord 1.5 s, where he could stop short of the contact
        unit_charge_range = 60,   -- a charge or speed buff goes when an enemy is this close, before contact
        strike_hold_ms = 4000,    -- a free strike (STRIKES) holds the unit this long: it stops, turns, 1 s of wind-up
        -- how the order is given (T194, closed: no mode changes anything, D029): "plain" (the order alone), "take"
        -- (uc:take_control() first), "halt" (uc:halt() first), "halt_take" (both), "detach" (out
        -- of the AI planner first, as a withdrawal; the control repair gives it back after),
        -- "context" (the HUD button's own action, PerformAbilityForOwner; never for an ability
        -- that needs a target)
        unit_cast_mode = "plain",
        -- spells of the casters given to the AI (T241): "all" (the game's AI casts what it wants),
        -- "no_damage" (buffs, debuffs, heals and summons only) or "none"
        ai_spells = "all",
    },
    active = false,
};

local A = aca_abilities;
local S = A.settings;
local T = aca_tactics;
local TICK_PROCESS = "aca_abilities_tick";
local BUTTON_PREFIX = "button_ability_";
-- Strikes that cost nothing (no Winds of Magic, no recharge, no limit of uses) and that the game's AI never fires (T311,
-- bench 31/12: ready for 523 s): their range in metres. The Blue Fire of a Lord of Change is the only one in the game's tables.
-- The gazes of the Cockatrice and the Basilisk, never fired either, brought nothing (T314).
local STRIKES = { wh3_main_spell_tzeentch_blue_fire_of_tzeentch_bound = 175 };

local function try(fn, fallback)
    local ok, result = pcall(fn);
    if ok then return result; end;
    return fallback;
end;

local function now_ms()
    return try(function() return bm:time_elapsed_ms(); end, 0);
end;

local function cpu_clock()
    if os and os.clock then
        local ok, t = pcall(os.clock);
        if ok and type(t) == "number" then return t; end;
    end;
    return nil;
end;

-- Per-tick caches (T195): x, z of each unit and the live enemy list, read once per abilities tick
-- (each pair of units used to cost two position() calls and a distance_xz). Outside a tick, read
-- without the cache.
local tick_cache = nil;

local function xz(unit)
    local t = tick_cache and tick_cache.xz;
    local c = t and t[unit];
    if c then return c[1], c[2]; end;
    local p = try(function() return unit:position(); end, nil);
    if not p then return nil, nil; end;
    local x = try(function() return p:get_x(); end, nil) or p.x;
    local z = try(function() return p:get_z(); end, nil) or p.z;
    if t and x and z then t[unit] = { x, z }; end;
    return x, z;
end;

-- Ground distance between two units (the same value as distance_xz); 99999 when unreadable.
local function dist(a, b)
    local ax, az = xz(a);
    local bx, bz = xz(b);
    if not ax or not az or not bx or not bz then return 99999; end;
    local dx, dz = ax - bx, az - bz;
    return math.sqrt(dx * dx + dz * dz);
end;

function A.enemies()
    if tick_cache then
        tick_cache.enemies = tick_cache.enemies or T.collect_enemy_units();
        return tick_cache.enemies;
    end;
    return T.collect_enemy_units();
end;

---------------------------------------------------------------------------------------------
-- reading the army ability bar
---------------------------------------------------------------------------------------------

local function ability_bar()
    return try(function()
        local root = core:get_ui_root();
        return find_uicomponent(root, "hud_battle", "army_ability_container", "army_ability_parent")
            or find_uicomponent(root, "army_ability_parent");
    end, nil);
end;

-- { { key = ..., state = ... }, ... } for every army ability button on the HUD. Seen in a real
-- battle (UI dump): army_ability_parent > button_holder_<key> > button_ability_<key>.
-- A button counts as shown only when its holder is shown too: Single Combat! (another mod) puts
-- its morale effects (shame, grief, refused...) on the army as abilities with hidden holders, and
-- casting them all made the army flee (T160, measured: 0/16 against the mixed army).
function A.read_abilities()
    local list = {};
    local function visit(uic, depth, shown)
        shown = shown and try(function() return uic:Visible(); end, true) and true or false;
        local count = try(function() return uic:ChildCount(); end, 0);
        for i = 0, count - 1 do
            local child = try(function() return UIComponent(uic:Find(i)); end, nil);
            local id = child and try(function() return child:Id(); end, nil);
            if id and string.sub(id, 1, string.len(BUTTON_PREFIX)) == BUTTON_PREFIX then
                -- uses left, when the ability has several (seen: charge_frame > dy_amount | 2)
                local charges = try(function()
                    local amount = find_uicomponent(child, "charge_frame", "dy_amount");
                    return amount and tonumber(amount:GetStateText());
                end, nil);
                table.insert(list, {
                    key = string.sub(id, string.len(BUTTON_PREFIX) + 1),
                    state = try(function() return child:CurrentState(); end, "?"),
                    visible = shown and try(function() return child:Visible(); end, true) and true or false,
                    charges = charges,
                    button = child,
                });
            elseif child and depth < 2 then
                visit(child, depth + 1, shown);
            end;
        end;
    end;
    local bar = ability_bar();
    if bar then visit(bar, 1, true); end;
    return list;
end;

-- Ready to cast: shown and in its normal clickable state (not recharging, disabled or used up).
function A.is_ready(ability)
    return ability.visible ~= false and ability.state == "active";
end;

-- Clicked, and waiting for the click on its target (the state after a cast is "selected_inactive").
function A.is_choosing(state)
    return state == "selected" or state == "selected_hover";
end;

---------------------------------------------------------------------------------------------
-- where to cast
---------------------------------------------------------------------------------------------

-- The enemy in melee with the most of our units within cluster_range.
function A.melee_cluster(friends, enemies)
    local best, best_count = nil, 0;
    for i = 1, #enemies do
        local enemy = enemies[i];
        if try(function() return enemy:is_in_melee(); end, false) then
            local count = 0;
            for j = 1, #friends do
                if dist(enemy, friends[j]) <= S.cluster_range then count = count + 1; end;
            end;
            if count > best_count then best, best_count = enemy, count; end;
        end;
    end;
    return best, best_count;
end;

-- True when a strike sent away from `from` through `enemy` runs over one of `friends` on the `travel` metres behind it.
local function runs_over(friends, enemy, from, travel, width)
    local x, z = xz(enemy);
    local fx, fz = xz(from);
    if not (x and fx) then return true; end;
    local dx, dz = x - fx, z - fz;
    local length = math.sqrt(dx * dx + dz * dz);
    for i = 1, #friends do
        local ux, uz = xz(friends[i]);
        if ux then
            local along = ((ux - x) * dx + (uz - z) * dz) / length;
            local across = ((ux - x) * dz - (uz - z) * dx) / length;
            if along > 0 and along <= travel + width and math.abs(across) <= width then return true; end;
        end;
    end;
    return false;
end;

-- Where a strike of this radius, running on for `travel` metres, hits enemies and none of our side's units (T261):
-- that enemy, how many it hits, and our unit it must run away from; nil when there is none. Among the places that hit
-- more than half as many as the best one, the nearest to us: those enemies are the ones we fight next.
-- `friends`: every unit of our side, allies included.
function A.clear_target(friends, enemies, radius, travel)
    local places, most, ground = {}, 0, {};
    for i = 1, #enemies do   -- it falls under those in the air
        if not try(function() return enemies[i]:is_currently_flying(); end, false) then table.insert(ground, enemies[i]); end;
    end;
    enemies = ground;
    local visible_to = try(function() return bm:get_player_alliance(); end, nil);
    for i = 1, #enemies do
        local enemy = enemies[i];
        local from = A.nearest_friend(friends, enemy);
        local near = from and dist(enemy, from) or 0;
        local width = radius + S.strike_margin;
        if near > width and not (travel and runs_over(friends, enemy, from, travel, width))
            and (not visible_to or try(function() return enemy:is_visible_to_alliance(visible_to); end, true)) then
            local count = 0;
            for j = 1, #enemies do
                if dist(enemy, enemies[j]) <= radius then count = count + 1; end;
            end;
            most = math.max(most, count);
            table.insert(places, { enemy = enemy, count = count, near = near, from = from });
        end;
    end;
    local best = nil;
    for i = 1, #places do
        local place = places[i];
        if place.count * 2 > most and (not best or place.near < best.near) then best = place; end;
    end;
    if not best then return nil, 0; end;
    return best.enemy, best.count, best.from;
end;

-- Our unit an ability goes on (T262). "heal": the most wounded one in the fight; "lord": a lord or hero in the fight;
-- "caster": one that casts spells; "ammo": the one with the fewest shots left, once half of them are gone.
function A.friend_for(rule, friends)
    local best, least = nil, rule == "ammo" and 0.5 or S.unit_heal_hp;
    for i = 1, #friends do
        local unit = friends[i];
        if rule == "caster" then
            if try(function() return unit:can_use_magic(); end, false) then return unit; end;
        elseif rule == "ammo" or try(function() return unit:is_in_melee(); end, false) then
            if rule == "lord" and T.is_character(unit) then return unit; end;
            local left = rule == "lord" and 1 or try(function()
                if rule ~= "ammo" then return unit:unary_hitpoints(); end;
                local full = unit:starting_ammo();   -- (0/0 is below any number in the game's Lua)
                return full > 0 and unit:ammo_left() / full or 1;
            end, 1);
            if left < least then best, least = unit, left; end;
        end;
    end;
    return best;
end;

-- The enemy nearest to any of our units, and that distance.
function A.nearest_contact(friends, enemies)
    local best, best_d = nil, 99999;
    for i = 1, #enemies do
        for j = 1, #friends do
            local d = dist(enemies[i], friends[j]);
            if d < best_d then best, best_d = enemies[i], d; end;
        end;
    end;
    return best, best_d;
end;

---------------------------------------------------------------------------------------------
-- the loop
---------------------------------------------------------------------------------------------

-- Player units still standing, and those of them given to the AI.
local function our_units()
    local all, delegated = {}, {};
    local list = T.delegated_list();
    for i = 1, #list do
        local su = list[i];
        if T.is_delegated(su) and T.standing(su.unit) then table.insert(delegated, su.unit); end;
    end;
    try(function()
        local army = T.player_army();
        local units = army:units();
        for i = 1, units:count() do
            local u = units:item(i);
            if T.standing(u) then table.insert(all, u); end;
        end;
    end, nil);
    return all, delegated;
end;

-- Every unit of our side on the field: ours, and those of allied armies. Fleeing ones too, they may come back.
function A.our_side(all, delegated)
    local list, seen = {}, {};
    local function add(unit)
        local id = T.unit_id(unit);
        if not seen[id] and try(function()
            return unit:is_deployed() and unit:number_of_men_alive() > 0 and not unit:is_shattered();
        end, true) then
            seen[id] = true;
            table.insert(list, unit);
        end;
    end;
    for i = 1, #all do add(all[i]); end;
    for i = 1, #delegated do add(delegated[i]); end;
    try(function()
        local armies = bm:get_player_alliance():armies();
        for a = 1, armies:count() do
            local units = armies:item(a):units();
            for i = 1, units:count() do add(units:item(i)); end;
        end;
    end, nil);
    return list;
end;

-- On unless the option says "off"; the in-battle button overrides it for the current battle.
function A.enabled()
    if A.user_enabled ~= nil then return A.user_enabled; end;
    return S.when ~= "off";
end;

-- whole_army: every standing unit of the main army is with the AI. Compared unit by unit, not by
-- count: delegated allied reinforcements or summons would otherwise make up for a lord the
-- player kept, and abilities would be cast while the player is playing.
function A.allowed(all, delegated)
    if not A.enabled() or #delegated == 0 then return false; end;
    if S.when == "always" or A.user_enabled == true then return true; end;
    local ids = {};
    for i = 1, #delegated do ids[T.unit_id(delegated[i])] = true; end;
    for i = 1, #all do
        local id = T.unit_id(all[i]);
        if not ids[id] and not T.not_his(all[i]) then return false; end;
    end;
    return true;
end;

---------------------------------------------------------------------------------------------
-- in-battle button (bottom bar, next to the AI button): automatic army abilities on/off
---------------------------------------------------------------------------------------------

local BUTTON_ID = "aca_button_army_abilities";
-- The star's colour tells the state; the button itself stays in its plain state (the toggle
-- template's "selected" frame is bright blue: a player found the button too flashy).
local ICON = "ui/auto_combat_ai/icon_army_abilities";

-- Texts in the game's language (aca_i18n, loaded like AI General's own libraries).
local function load_i18n()
    if aca_i18n then return aca_i18n; end;
    local old_path = package and package.path;
    pcall(function()
        package.path = "data/script/auto_combat_ai/lib/?.lua;" .. tostring(old_path or "");
        require("aca_i18n");
    end);
    if package then package.path = old_path; end;
    return aca_i18n;
end;

local function text(key, fallback)
    local i18n = load_i18n();
    local t = i18n and try(function() return i18n.text(key); end, nil);
    if type(t) == "string" and t ~= "" and t ~= key then return t; end;
    return fallback;
end;
A.text = text;

function A.refresh_button()
    if not A.button then return; end;
    local on = A.enabled();
    local no_spells = (A.user_spells or S.ai_spells) == "none";
    pcall(function()
        A.button:SetState("active");
        A.button:SetImagePath(ICON .. (on and "" or "_off") .. (no_spells and "_no_spells" or "") .. ".png", 0);
        A.button:SetTooltipText((on
            and text("auto_combat_ai_ui_army_abilities_on", "Automatic army abilities: ON (click to cast them yourself)")
            or text("auto_combat_ai_ui_army_abilities_off", "Automatic army abilities: OFF (click to let Auto Combat AI cast them)"))
            .. (no_spells and "\n" .. text("auto_combat_ai_ui_ai_spells_off", "Spells of the AI's units: OFF") or ""), true);
    end);
end;

function A.toggle()
    -- back to the configured behaviour when the click restores it (two clicks used to turn the
    -- default "whole army" into "always": casting while the player keeps units; code review)
    local on = not A.enabled();
    if on == (S.when ~= "off") then A.user_enabled = nil; else A.user_enabled = on; end;
    A.refresh_button();
    T.log("ARMY_ABILITIES toggled " .. (on and "on" or "off") .. " by the player");
end;

-- Uses AI General's bottom-bar button helper (loaded with its own AI button).
function A.order_row_button(id, click)
    -- The helper library sets the plain global battlemod_button_ext (as the main file uses it); in
    -- the game the mods' _G is not the table it lands in (seen: the button never showed in a real
    -- battle while the AI button did), so the plain name is read too.
    local ext = _G.battlemod_button_ext;
    if not ext then ext = try(function() return battlemod_button_ext; end, nil); end;
    if not ext then return; end;
    local ok, button = pcall(function()
        return ext:add_battle_order_button(id, false, "ui/templates/square_medium_button_toggle");
    end);
    if not ok or not button then return; end;
    -- in the row of the battle orders, next to the AI button (see aca_battlemod_button_ext.lua)
    if type(ext.aca_place_after_orders) == "function" then pcall(function() ext:aca_place_after_orders(); end); end;
    core:add_listener(id, "ComponentLClickUp", function(context) return context.string == id; end, click, true);
    return button;
end;

function A.setup_button()
    if A.button then return; end;
    A.button = A.order_row_button(BUTTON_ID, A.toggle);
    A.refresh_button();
end;

-- `from`: our unit the strike must run away from (volleys and tornadoes cross their target; without a direction the
-- game always sends them the same way).
function A.cast(ability, target_unit, label, from)
    if aca_army_on_unit[ability.key] then return A.cast_on_card(ability, target_unit, label); end;
    local pos = try(function() return target_unit:position(); end, nil);
    local army = try(function() return T.player_army(); end, nil);
    if not pos or not army then return false; end;
    local ok, err = pcall(function()
        if from then
            local x, z = xz(target_unit);
            local fx, fz = xz(from);
            army:use_special_ability(ability.key, pos, math.atan2(x - fx, z - fz));
        else
            army:use_special_ability(ability.key, pos);
        end;
    end);
    T.log("CAST " .. ability.key .. " at=" .. tostring(label) .. " ok=" .. tostring(ok)
        .. (ok and "" or (" err=" .. tostring(err))));
    return ok;
end;

-- Abilities the game only takes on a unit (T262). A script can only give the game a point: the use is then spent and
-- nothing happens (measured 26/12). So, as a player does: a click on the button, then one on our unit's card.
function A.cast_on_card(ability, unit, label)
    local id = T.unit_id(unit);
    local function card()
        return find_uicomponent(core:get_ui_root(), "battle_orders", "cards_panel", "review_DY", id);
    end;
    local ok = try(function()
        if not card() then return false; end;
        ability.button:SimulateLClick();
        return true;
    end, false);
    T.log("CAST " .. ability.key .. " at=" .. tostring(label) .. " card=" .. tostring(id) .. " ok=" .. tostring(ok));
    if not ok then return false; end;
    bm:callback(function() try(function() card():SimulateLClick(); end); end, 300, "aca_ability_card");
    bm:callback(function()   -- still waiting for a target: the next click would be the player's
        try(function()
            if A.is_choosing(ability.button:CurrentState()) then
                ability.button:SimulateLClick();
                A.state.refused[ability.key .. id] = now_ms();
                T.log("CAST " .. ability.key .. " called off");
            end;
        end);
    end, 1000, "aca_ability_off");
    return true;
end;

---------------------------------------------------------------------------------------------
-- lords' and heroes' own abilities (T189)
---------------------------------------------------------------------------------------------
-- The game's AI leaves many of them unused (owner's report, 03/12: a lord's flask with one
-- charge never drunk in a whole battle). Only the abilities a character casts on itself with a
-- buff or regeneration effect (A.self_abilities, generated from the game's own tables by
-- tools/gen_self_abilities.py): a fight buff once the character is in melee, a heal once it is
-- below unit_heal_hp of its hit points, a charge or speed buff when an enemy comes within
-- unit_charge_range before contact. Abilities that switch each other off, or that the game
-- switches off in melee, are left out of the table. Damage, summons and abilities aimed at other
-- units stay with the game's AI.

-- The non-passive abilities a unit owns, read once per battle and unit (logged for characters).
function A.owned_abilities(unit, id)
    local state = A.state;
    local owned = state.unit_owned[id];
    if owned then return owned; end;
    owned = {};
    local list = try(function() return unit:owned_non_passive_special_abilities(); end, nil);
    if type(list) == "table" then
        for _, key in pairs(list) do
            if type(key) == "string" then table.insert(owned, key); end;
        end;
    end;
    table.sort(owned);
    state.unit_owned[id] = owned;
    local mine = 0;
    for i = 1, #owned do
        if A.self_abilities and A.self_abilities[owned[i]] then mine = mine + 1; end;
    end;
    T.log("UNIT_ABILITIES " .. id .. " " .. try(function() return tostring(unit:type()); end, "?")
        .. " self=" .. mine .. " owned=" .. (#owned > 0 and table.concat(owned, ",") or "none"));
    return owned;
end;

-- The enemy a free strike goes at: the nearest lord, monster or cavalry in range (9 shots take 7 % of 120 clanrats: not
-- worth a stop) that the army sees, out of melee if there is one (the shots can hit ours too).
function A.strike_target(unit, enemies, range)
    local best, best_d, best_free = nil, range, false;
    local visible_to = try(function() return bm:get_player_alliance(); end, nil);
    for i = 1, #enemies do
        local enemy = enemies[i];
        local d = dist(unit, enemy);
        if d <= range and (T.is_large(enemy) or T.is_character(enemy)) and (not visible_to or try(function() return enemy:is_visible_to_alliance(visible_to); end, true)) then
            local free = not try(function() return enemy:is_in_melee(); end, false);
            if not best or free and not best_free or free == best_free and d < best_d then best, best_d, best_free = enemy, d, free; end;
        end;
    end;
    return best, best_d;
end;

-- A hero walked out by protect, held for the wave or kept on an order (T.keep), keeps it: a cast would replace it.
local function is_walking(id, now)
    local ts = T.state or {};
    return (ts.resting and ts.resting[id]) or (ts.held and ts.held[id])
        or (ts.last_protect and ts.last_protect[id] and now - ts.last_protect[id] < T.settings.protect_cooldown_ms);
end;

-- "Follow my lord": a unit left behind walks to him, it does not stop to fire.
local function left_behind(unit)
    return T.order == "lord" and try(function()
        local x, z = xz(unit);
        return aca_order.pointed and math.sqrt((x - aca_order.x) ^ 2 + (z - aca_order.z) ^ 2) > aca_order.settings.lord_radius;
    end, false);
end;

-- Each unit the AI has fires its free strike as soon as it can, beside the one cast per tick of the others.
function A.free_strikes(now)
    local allowed = A.user_spells or S.ai_spells;
    if not S.unit_abilities or not T.active or allowed == "none" or allowed == "no_damage" then return; end;
    local state, list = A.state, T.delegated_list();
    for i = 1, #list do
        local su = list[i];
        local unit = su.unit;
        local id = T.unit_id(unit);
        local owned, key = A.owned_abilities(unit, id), nil;
        for k = 1, #owned do key = STRIKES[owned[k]] and owned[k] or key; end;
        if key and T.is_delegated(su) and T.standing(unit) and not state.unit_busy[id] and not is_walking(id, now)
            and not try(function() return unit:is_in_melee(); end, false) and not left_behind(unit) then
            local target, d = A.strike_target(unit, A.enemies(), STRIKES[key]);
            local slot = id .. ">" .. key;
            if target and A.ready_now(unit, key, slot) then A.cast_own(su, key, string.format("strike=%.0fm", d), slot, now, target); end;
        end;
    end;
end;

-- At most one cast per tick; true when one was sent.
function A.unit_abilities(now)
    local own = A.self_abilities;
    if own == nil then
        -- the generated data file sets a global of its own, whatever the load order
        own = try(function() return aca_self_abilities; end, nil);
        A.self_abilities = own or false;
        if not own then T.log("UNIT_ABILITIES table missing: lords' own abilities off"); end;
    end;
    if not S.unit_abilities or type(own) ~= "table" then return false; end;
    -- the cast takes the unit for a moment: only where the tactics module guards control, so the
    -- release can never leave a lord with the player (review of 03/12)
    if not T.active then return false; end;
    local state = A.state;
    local list = T.delegated_list();
    local enemies = nil;   -- read once, only if a charge buff is ready
    for i = 1, #list do
        local su = list[i];
        local unit = su.unit;
        local id = T.unit_id(unit);
        -- busy: a cast of this character still held (another order would replace it)
        if not is_walking(id, now) and not state.unit_busy[id] and T.is_delegated(su) and T.standing(unit) and T.is_character(unit) then
            local owned = A.owned_abilities(unit, id);
            local melee, hp = nil, nil;
            for k = 1, #owned do
                local key = owned[k];
                local kind = own[key];
                if kind and kind ~= 3 and S.unit_kinds ~= "all" then kind = nil; end;
                local slot = id .. ">" .. key;
                local last = state.unit_last[slot];
                -- cheap tests first; the HUD readiness (5 engine calls) only when the cast is wanted
                if kind and (state.unit_casts[slot] or 0) < S.unit_max_casts
                    and (not last or now - last >= S.unit_recast_ms) then
                    local why = nil;
                    if kind == 2 then
                        hp = hp or try(function() return unit:unary_hitpoints(); end, 1) or 1;
                        if hp < S.unit_heal_hp then why = string.format("hp=%.0f%%", hp * 100); end;
                    else
                        if melee == nil then melee = try(function() return unit:is_in_melee(); end, false) and true or false; end;
                        if kind == 1 and melee then
                            why = "melee";
                        elseif kind == 3 and not melee then
                            enemies = enemies or A.enemies();
                            local d = A.nearest_enemy_distance(unit, enemies);
                            if d <= S.unit_charge_range then why = string.format("contact=%.0fm", d); end;
                        end;
                    end;
                    if why and A.ready_now(unit, key, slot) then
                        A.cast_own(su, key, why, slot, now);
                        return true;
                    end;
                end;
            end;
        end;
    end;
    return false;
end;

function A.nearest_enemy_distance(unit, enemies)
    local best = 99999;
    for i = 1, #enemies do
        local d = dist(unit, enemies[i]);
        if d < best then best = d; end;
    end;
    return best;
end;

-- The live state of a unit's own ability, through the game's context system (the HUD's own
-- data, documented in ui/metadata.json): can = usable now, uses = uses left (-1: unlimited),
-- active = running, targeted = needs a target. A field is nil when it cannot be read.
-- unit:can_perform_special_ability only tells whether the unit owns the ability, not whether it
-- is ready (CA reloads used-up abilities after the same test; Lua review of 03/12): the
-- "still ready after the cast" of nights 5 to 7 proved nothing.
local function ability_path(key)
    return 'BattleAbilityList.FirstContext(SetupAbilityContext.RecordKey == "' .. key .. '")';
end;
local function ctx_bool(v)
    if v == nil then return nil; end;
    return v == true or v == 1 or v == "true";
end;

function A.ability_state(unit, key)
    local uid = try(function() return tostring(unit:unique_ui_id()); end, nil);
    local s = { uid = uid };
    if not uid then return s; end;
    local base = ability_path(key) .. ".";
    local function read(field)
        return try(function() return common.get_context_value("CcoBattleUnit", uid, base .. field); end, nil);
    end;
    s.can = ctx_bool(read("CanCurrentlyPerform"));
    s.uses = tonumber(read("RemainingUses"));
    s.active = ctx_bool(read("IsActive"));
    s.targeted = ctx_bool(read("IsTargettedAbility"));
    return s;
end;

function A.describe(s)
    return "can=" .. tostring(s.can) .. " uses=" .. tostring(s.uses) .. " active=" .. tostring(s.active);
end;

-- The reasons the HUD gives for an ability that cannot be used now ("in melee", ...).
function A.ability_why(s, key)
    if not s.uid then return nil; end;
    return try(function()
        return common.get_context_value("CcoBattleUnit", s.uid, ability_path(key) .. ".RechargeDisabledReasonsText");
    end, nil);
end;

-- Owned and usable now. Without the context, owning it is all that is known.
function A.ready_now(unit, key, slot)
    if not try(function() return unit:can_perform_special_ability(key); end, false) then return false; end;
    local s = A.ability_state(unit, key);
    if s.can == nil then return true; end;
    if not s.can and not A.state.unit_why[slot] then
        A.state.unit_why[slot] = true;   -- once per ability and character
        T.log("UNIT_NOT_READY " .. slot .. " " .. A.describe(s) .. " why=" .. tostring(A.ability_why(s, key)));
    end;
    return s.can;
end;

-- `target`: the enemy of a strike; nil for an ability the unit casts on itself.
function A.cast_own(su, key, why, slot, now, target)
    local state = A.state;
    local id = T.unit_id(su.unit);
    state.unit_last[slot] = now;
    state.unit_casts[slot] = (state.unit_casts[slot] or 0) + 1;
    local pre = A.ability_state(su.unit, key);
    -- the target is required, the unit itself for an ability cast on itself (as CA's own scripts
    -- do; without it the game refused every cast: night5, 03/12)
    local uc, via = su.uc, "";
    -- a strike: left to the planner, the unit keeps moving and 14 shots of 14 never left (T311, 01/01)
    local mode = target and "detach" or S.unit_cast_mode;
    local ok, err = pcall(function()
        if mode == "context" then
            if pre.targeted ~= false then error("context cast: the ability may need a target"); end;
            common.call_context_command("CcoBattleUnit", pre.uid, ability_path(key) .. ".PerformAbilityForOwner");
            return;
        end;
        if mode == "detach" then
            local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
            if native then native:remove_units(su.unit); end;
        end;
        if mode == "take" or mode == "halt_take" then uc:take_control(); end;
        if mode == "halt" or mode == "halt_take" then uc:halt(); end;
        uc:perform_special_ability(key, target or su.unit);
    end);
    if mode ~= "plain" then via = " mode=" .. tostring(mode); end;
    -- the script units of the player's army may have no army field (night7: no fallback was tried)
    local army = su.army or (not ok and try(function() return T.player_army(); end, nil)) or nil;
    if not ok and army then
        -- in melee the script unit's own controller was refused ("bad self", night6, 03/12):
        -- a controller of its own for this cast
        local fresh = try(function()
            local c = army:create_unit_controller();
            c:add_units(su.unit);
            return c;
        end, nil);
        if fresh then
            local ok2, err2 = pcall(function() fresh:perform_special_ability(key, target or su.unit); end);
            if ok2 then uc, via, ok = fresh, via .. " via=new_controller", true; else err = tostring(err) .. " / " .. tostring(err2); end;
        end;
    end;
    if not ok then
        -- refused: whatever the mode did before the order is undone at once (a halted lord under
        -- script control stood still until the control guard saw it: Lua review, 03/12)
        if mode == "detach" then
            pcall(function()
                local native = auto_combat_ai.player_ai and auto_combat_ai.player_ai.planner;
                if native then native:add_units(su.unit); end;
            end);
        elseif mode == "take" or mode == "halt" or mode == "halt_take" then
            pcall(function() su.uc:release_control(); end);
            if T.repair_control_later then T.repair_control_later(su); end;
        end;
    end;
    if ok then
        state.unit_cast_count = state.unit_cast_count + 1;
        state.unit_busy[id] = true;
        local ts = T.state;
        if ts and ts.last_nudge then ts.last_nudge[id] = now; end;   -- the tactics leave it alone meanwhile
        -- unlike a nudge, the cast needs the unit held for its cast time: held until the ability is
        -- used, checked every unit_release_ms, 3 times at most; never released during a Single
        -- Combat! duel (the duel holds every unit, T160)
        local checks, held_ms = 0, 0;
        local function release()
            state.unit_busy[id] = nil;
            -- the HUD button takes no control: releasing would hand the AI's unit to the player
            if mode == "context" and via == " mode=context" then return; end;
            if auto_combat_ai.current_phase ~= aca_util.DEPLOYED then
                -- after the victory the chase drives su.uc (order, then its own release): releasing
                -- it here cancelled the chase's order until its next pass, 6.1 s later (T197).
                -- A controller made for this cast is still ours to release.
                if uc ~= su.uc then pcall(function() uc:release_control(); end); end;
                return;
            end;
            pcall(function() uc:release_control(); end);
            if uc ~= su.uc then pcall(function() su.uc:release_control(); end); end;
            if T.repair_control_later then T.repair_control_later(su); end;
        end;
        local check;
        -- the next check, or the release at once if the game refuses the callback (else the lord
        -- stayed busy, never cast again: T197)
        local function again()
            local wait = target and S.strike_hold_ms or checks == 0 and S.unit_first_check_ms or S.unit_release_ms;
            held_ms = held_ms + wait;
            local ok_cb = try(function()
                bm:callback(check, wait, "aca_unit_ability_release_" .. id);
                return true;
            end, false);
            if not ok_cb then release(); end;
        end;
        local check_body;
        -- a failing check released nothing: the lord stayed busy for the whole battle, never cast
        -- again nor sent back hurt by T.protect (T198; review after 1.5.6)
        check = function()
            local ok_check, err_check = pcall(check_body);
            if ok_check then return; end;
            T.log("UNIT_CAST_ERROR " .. id .. " " .. key .. " " .. tostring(err_check));
            pcall(release);
        end;
        check_body = function()
            if not A.active then release(); return; end;   -- victory, or option off: never left out of the AI
            if T.paused() then
                again();
                return;
            end;
            if target then release(); return; end;   -- ready again at once: nothing to read, the kills tell
            checks = checks + 1;
            local s = A.ability_state(su.unit, key);
            local used;
            if s.uses ~= nil and pre.uses ~= nil and pre.uses >= 0 then
                used = s.uses < pre.uses or s.active == true;
            elseif s.active ~= nil or s.can ~= nil then
                used = s.active == true or s.can == false;
            else
                -- no context: the ownership test (its old meaning, kept for want of better)
                used = not try(function() return su.unit:can_perform_special_ability(key); end, false);
            end;
            if not used and checks < 3 then
                if ts and ts.last_nudge then ts.last_nudge[id] = now_ms(); end;
                again();
                return;
            end;
            if not used then
                -- not seen used: an on/off ability (a stance) or a cast that did not go; another
                -- order would switch a stance off, so it is not cast again this battle
                state.unit_casts[slot] = S.unit_max_casts;
                T.log("UNIT_CAST_DONE " .. id .. " " .. key .. " not_used " .. A.describe(s)
                    .. (s.can == false and (" why=" .. tostring(A.ability_why(s, key))) or ""));
            else
                state.unit_used = (state.unit_used or 0) + 1;
                T.log("UNIT_CAST_DONE " .. id .. " " .. key .. " used after " .. held_ms .. "ms " .. A.describe(s));
            end;
            release();
        end;
        again();
    end;
    T.log("UNIT_CAST " .. id .. " " .. key .. " " .. why .. " ok=" .. tostring(ok) .. via
        .. " pre(" .. A.describe(pre) .. ")" .. (ok and "" or (" err=" .. tostring(err))));
    return ok;
end;

-- Spells the option keeps from the game's AI (T241), switched off on the unit itself: given back
-- as soon as the player takes the unit back, so he can cast them.
function A.limit_spells()
    local off = A.state.spells_off;
    local with_ai = {};
    local allowed = A.user_spells or S.ai_spells;
    if allowed ~= A.state.spells_for then   -- the hotkey
        A.respell();
        off, A.state.spells_for = A.state.spells_off, allowed;
    end;
    if allowed ~= "all" then
        local list = T.delegated_list();
        for i = 1, #list do
            local unit = list[i].unit;
            if T.is_delegated(list[i]) and T.standing(unit) then
                local id = T.unit_id(unit);
                with_ai[id] = true;
                if not off[id] then
                    off[id] = { unit = unit, keys = {} };
                    local owned = A.owned_abilities(unit, id);   -- not only casters: an item can carry a bound spell
                    for k = 1, #owned do
                        local damage = aca_winds_spells[owned[k]];   -- nil: not a spell
                        if damage == nil and allowed ~= "no_winds" then damage = aca_bound_spells[owned[k]]; end;
                        if damage or damage == false and allowed ~= "no_damage" then table.insert(off[id].keys, owned[k]); end;
                    end;
                    A.set_spells(id, off[id], true);
                end;
            end;
        end;
    end;
    for id, entry in pairs(off) do
        if not with_ai[id] then
            A.set_spells(id, entry, false);
            off[id] = nil;
        end;
    end;
end;

function A.respell()   -- chosen again at the next tick
    for id, entry in pairs(A.state.spells_off) do A.set_spells(id, entry, false); end;
    A.state.spells_off = {};
end;

-- The hotkey (T310): none of the AI's spells for this battle, or the option's choice again ("all" when the option is "none").
function A.toggle_spells()
    if not A.wanted() or not auto_combat_ai:can_use_mod_commands() or auto_combat_ai.current_phase > aca_util.DEPLOYED then return; end;
    if (A.user_spells or S.ai_spells) == "none" then
        A.user_spells = S.ai_spells == "none" and "all" or nil;
    else
        A.user_spells = S.ai_spells ~= "none" and "none" or nil;
    end;
    A.refresh_button();
    T.log("AI_SPELLS " .. (A.user_spells or S.ai_spells) .. " by the player");
end;

function A.set_spells(id, entry, disabled)
    if #entry.keys == 0 then return; end;
    local failed = 0;
    local before = A.describe(A.ability_state(entry.unit, entry.keys[1]));   -- the HUD's view, before the change
    for i = 1, #entry.keys do
        if not pcall(function() entry.unit:disable_special_ability(entry.keys[i], disabled); end) then failed = failed + 1; end;
    end;
    T.log("AI_SPELLS " .. id .. (disabled and " off " or " back ") .. table.concat(entry.keys, ",") .. " failed=" .. failed .. " before: " .. before);
end;

function A.tick()
    if not A.active or auto_combat_ai.current_phase ~= aca_util.DEPLOYED then
        A.stop("battle_state");
        return;
    end;
    local state = A.state;
    local now = now_ms();
    if A.overrides_line and T.active then T.log(A.overrides_line); A.overrides_line = nil; end;
    A.limit_spells();
    -- a Single Combat! duel stops both armies, army abilities included (T160)
    if T.paused() then state.cast_seen, state.cast_charges = {}, {}; return; end;

    local all, delegated = our_units();
    if not A.allowed(all, delegated) then state.cast_seen, state.cast_charges = {}, {}; return; end;
    A.free_strikes(now);
    if A.unit_abilities(now) then return; end;   -- lords' and heroes' own abilities (T189); one cast per tick

    local abilities = A.read_abilities();
    if not state.listed then
        state.listed = true;
        local names = {};
        for i = 1, #abilities do table.insert(names, abilities[i].key .. "=" .. tostring(abilities[i].state)); end;
        T.log("ARMY_ABILITIES " .. (#names > 0 and table.concat(names, " ") or "none"));
    end;
    if #abilities == 0 then return; end;
    local choosing = false;   -- the player clicked an ability and looks for its target: no click of ours then
    -- The game prepares one ability at a time: a cast during another one's wind-up cancels that one, the player's own too
    -- (T264, measured 26/12: two of them then cancelled each other to the end of the battle).
    local preparing = false;
    for i = 1, #abilities do
        local key = abilities[i].key;
        choosing = choosing or A.is_choosing(abilities[i].state);
        if abilities[i].state == "selected_inactive" then   -- cast: it prepares, then acts
            state.cast_seen[key] = state.cast_seen[key] or now;
            state.cast_charges = {};   -- the earlier casts were taken, or cancelled by this one: none was ignored
            preparing = preparing or now - state.cast_seen[key] < (aca_army_windup[key] or 10) * 1000;
        else
            state.cast_seen[key] = nil;
        end;
    end;
    if preparing then return; end;

    local enemies = A.enemies();
    if #enemies == 0 then return; end;

    local target, fighters = A.melee_cluster(delegated, enemies);
    local label;
    if target and fighters >= S.min_cluster then
        label = "melee_cluster_" .. fighters;
        state.contact_since = state.contact_since or now;
    else
        local nearest, d = A.nearest_contact(delegated, enemies);
        if not nearest or d > S.contact_range then return; end;
        state.contact_since = state.contact_since or now;
        -- wait for a real melee, strikes too (T261): on an enemy still taking his place they won slower (3 sieges of 3)
        if now - state.contact_since < S.wait_ms then return; end;
        target, label = nearest, "nearest_contact";
    end;
    local side;

    for i = 1, #abilities do
        local ability = abilities[i];
        local key = ability.key;
        local last = state.last_cast[key];
        -- A cast the game ignored (the button is still ready a while later): some abilities need
        -- a friendly target (buffs, heals). Next try: at our unit fighting nearest that enemy.
        -- Only when the uses left are readable on the button: an ability with several uses stays
        -- ready after a cast (seen in a real battle: Nagash's Grave Call, uses not readable, was
        -- taken for an ignored cast and its second use sent to our own units).
        local charges_known = type(ability.charges) == "number" and type(state.cast_charges[key]) == "number";
        local used_a_charge = charges_known and ability.charges < state.cast_charges[key];
        local rule = aca_army_targets[key];   -- the reach of a strike, "friend", "heal", "caster", false or nil
        if last and charges_known and A.is_ready(ability) and not used_a_charge and now - last >= S.ignored_after_ms
            and not state.retried[key] then
            state.retried[key] = true;
            state.ignored = state.ignored + 1;
            T.log("CAST_IGNORED " .. key .. " (still ready " .. string.format("%.0f", (now - last) / 1000) .. " s after the cast)");
        end;
        if rule == false and A.is_ready(ability) and not state.waits[key] then
            state.waits[key] = true;
            T.log("ARMY_ABILITY left to the player " .. key);
        end;
        if rule ~= false and not (choosing and aca_army_on_unit[key]) and A.is_ready(ability) and (not last or now - last >= S.same_key_ms) then
            local cast_target, cast_label, from = target, label, nil;
            local takers = {};   -- a unit whose card refused this ability is not clicked again for a minute
            for j = 1, #delegated do
                if now - (state.refused[key .. T.unit_id(delegated[j])] or -60000) >= 60000 then table.insert(takers, delegated[j]); end;
            end;
            if type(rule) == "number" then
                side = side or A.our_side(all, delegated);
                local hits;
                cast_target, hits, from = A.clear_target(side, enemies, rule, aca_army_travel[key]);
                cast_label = "clear_strike_" .. hits;
            elseif rule and rule ~= "friend" then
                cast_target, cast_label = A.friend_for(rule, takers), rule .. "_" .. label;
            elseif rule == "friend" or state.retried[key] then
                cast_target, cast_label = A.nearest_friend(takers, target), "friend_" .. label;
            end;
            if cast_target then
                state.last_cast[key] = now;
                state.cast_charges[key] = ability.charges;
                if A.cast(ability, cast_target, cast_label, from) then state.casts = state.casts + 1; end;
                return;   -- one cast per tick
            end;
            if rule and not state.waits[key] then state.waits[key] = true; T.log("ARMY_ABILITY waits " .. key .. " " .. tostring(rule)); end;
        end;
    end;
end;

-- Our unit nearest to `enemy` (for abilities that need a friendly target).
function A.nearest_friend(friends, enemy)
    local best, best_d = nil, 99999;
    for i = 1, #friends do
        local d = dist(enemy, friends[i]);
        if d < best_d then best, best_d = friends[i], d; end;
    end;
    return best;
end;

function A.stop(reason)
    bm:remove_process(TICK_PROCESS);
    if A.active and A.state then
        T.log("abilities stopped reason=" .. tostring(reason) .. " casts=" .. tostring(A.state.casts)
            .. " ignored=" .. tostring(A.state.ignored) .. " unit_casts=" .. tostring(A.state.unit_cast_count)
            .. " unit_used=" .. tostring(A.state.unit_used or 0)
            .. string.format(" cpu=%.2f/%.2fms", (A.state.cpu_sum or 0) / math.max(1, A.state.cpu_n or 0), A.state.cpu_max or 0));
    end;
    A.active = false;
    T.flush_log(true);
    -- the tactics module closed the log at its own stop (it stops first); this summary opened it
    -- again, so close it too (else the file stays open until the next battle)
    if not T.active and T.close_log then T.close_log(); end;
end;

function A.read_config()
    local cfg = try(function() return auto_combat_ai:get_config(); end, nil);
    if type(cfg) == "table" and (cfg.army_abilities == "off" or cfg.army_abilities == "always"
        or cfg.army_abilities == "whole_army") then
        S.when = cfg.army_abilities;
    elseif type(cfg) == "table" and cfg.army_abilities == false then
        S.when = "off";
    end;
    if type(cfg) == "table" and (cfg.ai_spells == "all" or cfg.ai_spells == "no_damage" or cfg.ai_spells == "no_winds"
        or cfg.ai_spells == "none") then
        S.ai_spells = cfg.ai_spells;
    end;
    -- tactics_mode off keeps the abilities out too; read here because during the deployment the
    -- tactics module has not read the options yet
    A.tactics_off = type(cfg) == "table" and (cfg.tactics_mode == "off" or cfg.tactics_mode == false);
end;

-- The player changed an option during the battle (MCT panel); after the tactics module's options_changed.
function A.options_changed()
    local before, spells = S.when, S.ai_spells;
    A.read_config();
    if S.ai_spells ~= spells then A.user_spells = nil; end;
    if S.when ~= before then A.user_enabled = nil; end;   -- the newer choice wins over the star button
    if auto_combat_ai.current_phase ~= aca_util.DEPLOYED then A.refresh_button(); return; end;   -- read again at the start of the battle
    if A.active then
        A.respell();
        if not A.wanted() then A.stop("option"); end;
    else
        A.start();
    end;
    A.refresh_button();
end;

-- Army abilities are ours to cast in this battle (not in multiplayer, not in observe/off modes).
function A.wanted()
    -- the e2e mode is read directly: with a seed the tactics module may start after this one
    local mode = _G.auto_combat_ai_mode or T.mode;
    if not _G.auto_combat_ai_mode and A.tactics_off then mode = "off"; end;
    if mode == "off" or mode == "observe" then return false; end;
    return not T.multiplayer_off();   -- the HUD read is this player's own (see the tactics module)
end;

-- The button is there from the deployment on, so the player can choose before the battle starts
-- (it used to appear only once the battle had started).
function A.deployment()
    A.read_config();
    if A.wanted() then A.setup_button(); end;
end;

function A.start()
    if A.active then return; end;
    A.read_config();
    -- bench variants for this module (ab_ keys); the tactics module is loaded first
    -- logged at the first tick: with a seed of 2 or more the tactics module starts its log later
    -- and would wipe the line (Lua review, 03/12)
    local applied = try(function() return T.apply_overrides(_G.auto_combat_ai_e2e_settings, S, "ab_"); end, {});
    A.overrides_line = (applied and #applied > 0) and ("abilities settings " .. table.concat(applied, " ")) or nil;
    if not A.wanted() then return; end;
    -- runs even with the option "off": the player can switch it on with the button
    A.active = true;
    A.tick_errors = 0;   -- the 20 logged errors are counted per battle
    A.state = { last_cast = {}, casts = 0, retried = {}, waits = {}, refused = {}, cast_seen = {}, ignored = 0, cast_charges = {},
                unit_owned = {}, unit_last = {}, unit_casts = {}, unit_cast_count = 0,
                unit_busy = {}, unit_why = {}, spells_off = {} };
    A.setup_button();
    bm:remove_process(TICK_PROCESS);
    -- never thrown on: an error in a game timer can stop every timer of the battle (see T.tick)
    bm:repeat_callback(function()
        local t0 = cpu_clock();
        tick_cache = { xz = {} };
        local ok, err = pcall(A.tick);
        tick_cache = nil;
        local t1 = cpu_clock();
        if t0 and t1 and A.state then
            local ms = (t1 - t0) * 1000;
            A.state.cpu_n, A.state.cpu_sum = (A.state.cpu_n or 0) + 1, (A.state.cpu_sum or 0) + ms;
            if ms > (A.state.cpu_max or 0) then A.state.cpu_max = ms; end;
        end;
        if not ok then
            A.tick_errors = (A.tick_errors or 0) + 1;
            if A.tick_errors <= 20 then T.log("ABILITIES_TICK_ERROR " .. tostring(err)); end;
        end;
    end, S.tick_ms, TICK_PROCESS);   -- its log lines: written with the tactics ones
end;

bm:register_phase_change_callback("Deployment", function()
    bm:callback(function() A.deployment(); end, 500, "aca_abilities_deployment");
end);
bm:register_phase_change_callback("Deployed", function()
    bm:callback(function() A.start(); end, 1500, "aca_abilities_start");
end);
bm:register_phase_change_callback("VictoryCountdown", function() A.stop("victory"); end);
bm:register_phase_change_callback("Complete", function() A.stop("complete"); end);
