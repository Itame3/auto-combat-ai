--[[
    Auto Combat AI - army order (T309)

    Our own module (not part of AI General 3). A button in the row of the battle orders, and a hotkey, tell the units the AI
    has what to do in this battle:
    - attack (every battle starts with it): the AI fights its own way, with our tactics, as before;
    - lord: they stay around the lord the player kept, move with him and fight what comes near;
    - hold: they hold the place where they stand and fight what comes near.
    "lord" and "hold" are one rule: the game's planner defends a point, and that point follows the lord or stays.
    In a defence, "hold" leaves an army that is still where the battle found it to the game's AI: it waits for the enemy on its own
    line, and it won where our point lost (bench 31/12: 2 of 3, with a point 0 of 3). "lord" too, until the lord walks (T313).

    Loads after auto_combat_ai_tactics.lua and auto_combat_ai_tactics_abilities.lua (alphabetical order) and uses their helpers.
]]

if not auto_combat_ai or not aca_util or not aca_tactics or not aca_abilities then return; end;
if aca_order then return; end;

aca_order = {
    settings = {
        start = "attack",      -- the order a battle starts with (bench: run_e2e.ps1 -Settings "or_start=hold")
        back_at_ms = 0,        -- bench only: back to "attack" this long after the start of the battle
        lord_radius = 75,      -- metres the units keep around the lord
        hold_radius_min = 75,  -- hold: the spread of the units when the order is given + padding, clamped
        hold_radius_max = 180,
        hold_padding = 35,
        own_line = 100,        -- hold in a defence: a unit this close to its place at the start has not left its line
        follow = 25,           -- metres the lord walks before the units follow
    },
    on = false,       -- the order exists in this battle
    button = nil,
    pointed = false,  -- the game's planner has a point to defend
    start = {},       -- where the units of the player stood when the battle started
};

local O = aca_order;
local S = O.settings;
local T = aca_tactics;
local A = aca_abilities;
local BUTTON_ID = "aca_button_army_order";
local TEXTS = {
    attack = "Army order: ATTACK. The AI fights its own way (click for another order)",
    lord = "Army order: FOLLOW MY LORD. The AI's units stay around the lord you kept, move with him and fight what comes near (click for another order)",
    hold = "Army order: HOLD HERE. The AI's units keep this place (in a defence, the line the AI has chosen) and fight what comes near; they do not go to the enemy (click for another order)",
};

local function place(unit)
    local p = unit:position();
    return p:get_x(), p:get_z();
end;

-- The lord the player kept: on the field (a routing lord may come back) and not with the AI.
function O.lord()
    local with_ai = {};
    local list = T.delegated_list();
    for i = 1, #list do with_ai[T.unit_id(list[i].unit)] = true; end;
    local units = T.player_army():units();
    for i = 1, units:count() do
        local unit = units:item(i);
        if unit:is_commanding_unit() and unit:is_deployed() and not unit:is_leaving_battle() and not is_shattered_or_dead(unit, true)
            and not with_ai[T.unit_id(unit)] then return unit; end;
    end;
end;

function O.refresh()
    if not O.button then return; end;
    pcall(function()
        O.button:SetState("active");
        O.button:SetImagePath("ui/auto_combat_ai/icon_order_" .. T.order .. ".png", 0);
        O.button:SetTooltipText(A.text("auto_combat_ai_ui_order_" .. T.order, TEXTS[T.order]), true);
    end);
end;

-- The order as the player sees it, at once (clicks in pause too); the units get it at the next tick (O.apply).
function O.set(order, by)
    if order == T.order then return; end;
    T.order = order;
    O.refresh();
    T.log("ORDER " .. order .. " by=" .. by);
end;

-- True when the order just changed: nothing else this tick, a new planner takes its units 400 ms later.
function O.apply()
    if T.order == O.applied then return false; end;
    O.applied, O.x, O.z, O.given, O.count, O.retry_at, O.stays = T.order, nil, nil, nil, nil, nil, nil;
    T.clear_objective("order");
    local wave = T.state.wave;
    T.release_holds("order");
    if wave and not wave.go then T.state.wave = nil; end;   -- the assault had not begun: decided again at the next "attack"
    if T.order == "attack" then
        -- the game's planner has no way to end a "defend this point": a new one takes the units
        if O.pointed and auto_combat_ai.player_ai then
            auto_combat_ai.player_ai:release();
            auto_combat_ai.player_ai = nil;
            auto_combat_ai:setup_or_update_ai();
            O.pointed = false;
        end;
        T.force_attack_plan();
    end;
    return true;
end;

function O.next()
    if T.order == "attack" and O.lord() then return "lord"; end;
    return T.order == "hold" and "attack" or "hold";
end;

function O.click()
    if O.on and auto_combat_ai:can_use_mod_commands() and auto_combat_ai.current_phase <= aca_util.DEPLOYED then O.set(O.next(), "player"); end;
end;

-- How many of the units stand within `radius` of (x, z).
local function count_near(sus, x, z, radius)
    local near = 0;
    for i = 1, #sus do
        local ux, uz = place(sus[i].unit);
        if math.sqrt((ux - x) ^ 2 + (uz - z) ^ 2) <= radius then near = near + 1; end;
    end;
    return near;
end;

-- Metres between a unit and its place at the start of the battle; nil for one that arrived later.
local function walked(unit)
    local from = O.start[T.unit_id(unit)];
    if not from then return nil; end;
    local x, z = place(unit);
    return math.sqrt((x - from[1]) ^ 2 + (z - from[2]) ^ 2);
end;

-- A defence whose army is still where the battle found it, and never got an order to go anywhere.
local function on_its_line(sus)
    if T.player_attacks() or T.state.defence_attack or O.pointed then return false; end;
    local there, known = 0, 0;   -- reinforcements have no place in the line
    for i = 1, #sus do
        local d = walked(sus[i].unit);
        if d then known = known + 1; end;
        if d and d <= S.own_line then there = there + 1; end;
    end;
    return known > 0 and there * 2 >= known;
end;

-- The place to hold: of the unit nearest to the middle of them all (between two groups nobody stands).
local function choose_place(sus)
    local mx, mz, best = 0, 0, nil;
    for i = 1, #sus do
        local x, z = place(sus[i].unit);
        mx, mz = mx + x / #sus, mz + z / #sus;
    end;
    for i = 1, #sus do
        local x, z = place(sus[i].unit);
        local d = (x - mx) ^ 2 + (z - mz) ^ 2;
        if not best or d < best then best, O.x, O.z = d, x, z; end;
    end;
    local spread = 0;
    for i = 1, #sus do
        local x, z = place(sus[i].unit);
        spread = math.max(spread, math.sqrt((x - O.x) ^ 2 + (z - O.z) ^ 2));
    end;
    O.radius = math.min(math.max(spread + S.hold_padding, S.hold_radius_min), S.hold_radius_max);
    O.stays = on_its_line(sus);
end;

-- Called at every tick instead of the army march (T.update_objective) while the order is not "attack".
function T.hold_position(sus, now)
    local planner = auto_combat_ai.player_ai;
    if #sus == 0 then   -- given again to the first units that come back, on the ground they hold then
        O.given, O.stays = nil, nil;
        if T.order == "hold" then O.x = nil; end;
    end;
    if not planner or #sus == 0 then return; end;
    local radius = S.lord_radius;
    if T.order == "lord" then
        local lord = O.lord();
        if not lord then O.set("attack", "lord_lost"); return; end;
        if not O.x or T.standing(lord) then O.x, O.z = place(lord); end;   -- he routs: they stay where he was
        -- nobody to follow yet: around a lord left behind the line, 3 defences of 3 were lost (T313). The line is looked
        -- at once, as the order comes: later the army steps out of it to fight. A lord who routs has not walked.
        if O.stays == nil then O.stays = on_its_line(sus); end;
        O.stays = O.stays and (not T.standing(lord) or (walked(lord) or 99999) <= S.follow);
        if O.stays then return; end;
    else
        -- twice the units (the rest of the army given or arrived), most of them elsewhere: their place, not the first ones'
        if not O.x or #sus >= 2 * O.count and count_near(sus, O.x, O.z, O.radius) * 2 < #sus then choose_place(sus); end;
        O.count = math.max(O.count or 0, #sus);
        if O.stays then return; end;
        radius = O.radius;
    end;
    local given = O.given;
    if T.state.objective == T.order and given and math.sqrt((O.x - given[1]) ^ 2 + (O.z - given[2]) ^ 2) <= S.follow then return; end;
    if O.retry_at and now < O.retry_at then return; end;
    T.set_release_shield(true);
    O.pointed = true;
    local ok, err = pcall(function() planner:defend_position(v_to_ground(v(O.x, 0, O.z)), radius); end);
    if ok then
        T.state.objective, O.given, O.retry_at = T.order, { O.x, O.z }, nil;
    else
        T.set_release_shield(false);
        O.retry_at = now + T.settings.objective_renew_min_ms;
    end;
    T.log(string.format("ORDER %s given at=%.0f,%.0f radius=%.0f units=%d ok=", T.order, O.x, O.z, radius, #sus) .. tostring(ok)
        .. (ok and "" or (" err=" .. tostring(err))));
end;

-- The order exists while our tactics do; the options can change during the battle.
function O.update()
    O.on = T.mode ~= "off" and T.mode ~= "observe" and not T.multiplayer_off() and T.assist_this_battle();
    if O.on and not O.button then O.button = A.order_row_button(BUTTON_ID, O.click); end;
    if O.button then
        pcall(function() battlemod_button_ext.aca_no_army_order = not O.on; battlemod_button_ext:aca_place_after_orders(); end);
    end;
    O.refresh();
end;

bm:register_phase_change_callback("Deployment", function()
    T.apply_overrides(_G.auto_combat_ai_e2e_settings, S, "or_");
    T.order, O.applied, O.x, O.z, O.given = S.start, "attack", nil, nil, nil;
    O.count, O.retry_at, O.stays, O.pointed, O.start = nil, nil, nil, false, {};
    O.update();
end);
bm:register_phase_change_callback("Deployed", function()
    pcall(function()
        local units = T.player_army():units();
        for i = 1, units:count() do
            local unit = units:item(i);
            if unit:is_deployed() then O.start[T.unit_id(unit)] = { place(unit) }; end;
        end;
    end);
    if S.back_at_ms > 0 then
        bm:callback(aca_util.guarded("aca_army_order_back", function() O.set("attack", "bench"); end), S.back_at_ms, "aca_army_order_back");
    end;
end);
