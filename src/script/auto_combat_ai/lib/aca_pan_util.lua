
--TODO: diff with aca_util in other mods. Update other mods, probably.
--(For now, I've named this pan_utils here and pan_help in other mods to avoid having to update them all simultaneously)
--Eventually, I want to find a way to share util functions between my mods without requiring users to sub to yet another mod.
--Perhaps conditional loading of functions based on a version number is the way to go?
local loaded_version = -537;
local this_version = 2;

if aca_util then
    loaded_version = aca_util.version;
else
    aca_util = {
        --this is basically an enum for the phases used. Note that MOCK_VICTORY_COUNTDOWN = 5.5 (not an int)
        NO_PHASE = 0, PREBATTLE = 2, DEPLOYMENT = 4, DEPLOYED = 5,
        MOCK_VICTORY_COUNTDOWN = 5.5, VICTORY_COUNTDOWN = 6, COMPLETE = 7,

        --additional functions declared below
    };
end;


-------------------------------------------------------------------------------------------------------------------------------
--Check version and exit if we don't need the functions below

if this_version <= loaded_version then
    return;
end;

aca_util.version = this_version;


-------------------------------------------------------------------------------------------------------------------------------

function aca_util.out(msg)
    out("&&&& paperpancake's util functions: "..tostring(msg));
end;

aca_util.BIG_NUMBER = 9999999; --about 10 million


function aca_util.is_paused()
    local is_paused = false;
    --the next line for finding the pause button is taken from battle_ui_manager:highlight_time_controls
    local uic_pause = find_uicomponent(core:get_ui_root(), "radar_holder", "speed_buttons", "pause");
    
    if not uic_pause then
        uic_pause = find_uicomponent(core:get_ui_root(), "layout", "radar_holder", "speed_buttons", "pause");
    end;
    
    if uic_pause then
        local pause_button_state = tostring(uic_pause:CurrentState());
        is_paused = pause_button_state:lower():find("selected");
    else
        --aca_util.out("Couldn't find pause button. Assuming it's not paused.");
    end;
    
    return is_paused;
end;

---@param function_to_do fun(current_unit:battle_unit, current_army:battle_army, unit_num:number)
function aca_util.for_each_unit_in_player_army(function_to_do)
    
    local player_alliance = bm:alliances():item(bm:local_alliance());
    local player_army = player_alliance:armies():item(bm:local_army());
    local player_units = player_army:units();
    local units_count = player_units:count();

    for unit_index = 1, units_count do
        local break_early = function_to_do(player_units:item(unit_index), player_army, unit_index);
        if break_early then
            return;
        end;
    end;
end;

---@param given_alliance battle_alliance
---@param function_to_do fun(current_unit:battle_unit, current_army:battle_army, unit_num:number)
function aca_util.for_each_unit_in_alliance(given_alliance, function_to_do)
	local all_armies_in_alliance = given_alliance:armies();

    for army_num = 1, all_armies_in_alliance:count() do
        local current_army = all_armies_in_alliance:item(army_num);
        local units = current_army:units();
		for unit_num = 1, units:count() do
			local current_unit = units:item(unit_num);
			if current_unit then
				function_to_do(current_unit, current_army, unit_num);
            end;
		end;
	end;
end;

---@param function_to_do fun(current_unit:battle_unit, current_army:battle_army, unit_num:number)
function aca_util.for_each_unit_in_enemy_alliance(function_to_do)
    aca_util.for_each_unit_in_alliance(bm:get_non_player_alliance(), function_to_do);
end;

function aca_util.for_each_unit_friend_or_foe(function_to_do)
    aca_util.for_each_unit_in_alliance(bm:get_player_alliance(), function_to_do);
    aca_util.for_each_unit_in_alliance(bm:get_non_player_alliance(), function_to_do);
end;

---@return table<string, boolean>
function aca_util.get_accessible_units_ids_table()

    local accessible_unit_ids = {};

    aca_util.for_each_unit_in_player_army(
        function(cur_unit, player_army, unit_index)
            if cur_unit:is_controllable() and not is_shattered_or_dead(cur_unit) then
                accessible_unit_ids[tostring(cur_unit:unique_ui_id())] = true;
            end;
        end
    );

    return accessible_unit_ids;
end;

-- Calls function_to_do(uic_card, card_id) for each unit card
-- function_to_do can optionally return break_early
---@param function_to_do fun(uic_card:UIC, card_id:string)
---@param accessible_ids_optimization? table<string, boolean> optional parameter to be used if calling this function back-to-back. Pass in what was returned from the first call so that get_accessible_units_ids_table is only called once
---@return nil|table<string, boolean> accessible_unit_ids
function aca_util.for_each_accessible_unit_card(function_to_do, accessible_ids_optimization)
    local uic_parent = find_uicomponent(core:get_ui_root(), "battle_orders", "cards_panel", "review_DY");
	
	if uic_parent then

        local accessible_unit_ids = accessible_ids_optimization or aca_util.get_accessible_units_ids_table();

		for i = 0, uic_parent:ChildCount() - 1 do
			local uic_card = uic_parent:Find(i);
			if uic_card then
                uic_card = UIComponent(uic_card);
                local card_id = tostring(uic_card:Id());

                --battle_manager checks selection through the visibility of unit cards, but that doesn't help if unit cards are hidden
                --if uic_card:CallbackId() == "UnitCard" and find_uicomponent(uic_parent, "card_image_holder") then
                if uic_card:CallbackId() == "UnitCard" and accessible_unit_ids[card_id] then
                    local break_early = function_to_do(uic_card, card_id);
                    if break_early then
                        return;
                    end;
                end;
            end;
		end;

        return accessible_unit_ids;
    end;

    return nil;
end;

--in tww2, this had to be called from a callback context
---@param ui_id string
---@return battle_unit
function aca_util.search_army_for_unit_with_id(ui_id)

    local result = nil;

    aca_util.for_each_unit_in_player_army(
        function(cur_unit, player_army, unit_index)
            if ui_id == tostring(cur_unit:unique_ui_id()) then
                result = cur_unit;
                return true; --this just breaks the for_each loop early
            end;
        end
    );

    return result;
end;

-- unique_ui_id is helpful, but it needs to be wrapped sometimes
-- UIComponent:Id is a string, but unit:unique_ui_id is an integer, even though they should correspond
-- To address this, I convert both ids to strings in this mod
-- But that means I need to convert back to an int to access bm.all_scriptunits. Blargh.
-- To allow for consistency, use this function
-- see also aca_util.force_find_su_with_id
---@param ui_id string|integer
---@return script_unit
function aca_util.get_scriptunit_for_id(ui_id)
    ui_id = tonumber(ui_id);
    return bm.all_scriptunits[ui_id];
end;

---!!!NOTE!!! For Auto Combat AI, don't use the following aca_util versions of these functions because they might not handle transformation stuff until a future version
--[[
---TOCONSIDER: sometime before calling this, consider calling check_for_transformations_and_summons
---returns the new (or retreived) script_unit
---@param unit battle_unit
---@return script_unit new_su
function aca_util.get_or_create_new_player_su(unit)

    local new_su = bm:get_scriptunit_for_unit(unit); --we could just call script_unit:new here, but I only want to supress errors when necessary
    --local is_newly_summoned_unit;

    if not new_su then
        --Creating a script_unit object for summoned units causes an error through script_error.
        --It's a known and desired possibility for this mod, so I'm supressing the error it because I worry it will cause confusion
        new_su = script_unit:new(unit); --typically a summoned or transformed unit
        --is_newly_summoned_unit = common.get_context_value("CcoBattleUnit", tostring(unit:unique_ui_id()), "IsSpawnedUnit");
    end;

    return new_su--, is_newly_summoned_unit;
end;

-- TOCONSIDER: sometime before calling this, consider calling check_for_transformations_and_summons
---finds or creates a script_unit for the unit with ui_id
---@param ui_id string
---@return script_unit|nil su_to_return su_to_return could still retun nil. The most common cause for returning null is if the player is using locked groups and this tries to create a new script_unit for a summoned unit
function aca_util.force_find_su_with_id(ui_id)

    local su_to_return = aca_util.get_scriptunit_for_id(ui_id);

    if not su_to_return then

        local unit_obj = aca_util.search_army_for_unit_with_id(ui_id);
        if unit_obj then
            su_to_return = aca_util.get_or_create_new_player_su(unit_obj);
        end;
    end;

    return su_to_return;
end;
]]--


--------------------------------------
-- added 2024-02-17
--------------------------------------

--given_list - a table of sunits, can be retrieved using script_units:get_sunit_table()
--this function could be replaced by using script_units:duplicate instead, but that has extra overhead
---@generic T
---@param given_list T[]
---@return T[]
function aca_util.shallow_copy_simple_table(given_list)
    local copy = {};
    for i = 1, #given_list do
        copy[i] = given_list[i];
    end;
    return copy;
end;

---@generic T : any
---@param list T[]
---@param item T
---@return boolean was_found
function aca_util.remove_from_list(list, item)
    local was_found = false;
    for i = 1, #list do
        if was_found then
            list[i-1] = list[i]; --the last index is handled at the end
        elseif list[i] == item then
            was_found = true;
        end;
    end;
    if was_found then
        list[#list] = nil;
    end;
    return was_found;
end;

--Takes care of the details of adding a hotkey listener based on config values
--(creating the listener's functions using this function's parameters works because of closures and upvalues, in case you wondered)
---@param listener_key string any unique string for the listener
---@param config_setting string|boolean the configured value, e.g. config.hotkey_for_set_ai_selection
---@param default_hotkey_string string a string key, e.g. "camera_bookmark_save0"
---@param function_for_hotkey function what should happen if the user presses the hotkey
function aca_util.add_configured_hotkey_listener(remove_prev, listener_key, config_setting, default_hotkey_string, function_for_hotkey)

    if remove_prev then
        core:remove_listener(listener_key);
    end;

    --Note that this listener is only added if the user has set this configuration option
    --config_setting could be set to true or to a string key indicating the hotkey
    local hotkey_string = default_hotkey_string; -- save(#) appears in the game as save(# + 1)
    if config_setting then

        if is_string(config_setting) and config_setting ~= "true" then
            hotkey_string = config_setting;
        end;

        core:add_listener(
            listener_key,
            "ShortcutTriggered",
            function(context) return context.string == hotkey_string; end,
            function_for_hotkey,
            true
        );
    end;

end;

--I don't think this is perfect, since I don't think there is a reliable way to determine which units are in melee mode
---@param attacking_unit battle_unit
---@param target_unit battle_unit
---@param attacker_could_shoot boolean Pass false if you are only considering ordering a melee attack. Otherwise, to check if it can shoot, perhaps something like attacking_unit:ammo_left() ~= 0 and not attacking_unit:has_attribute("shoot_disabled")
---@param attacker_flight_bool boolean attacking_unit:can_fly(), unless you prefer to only consider air-to-air, in which case use attacking_unit:is_currently_flying()
---@param target_flight_bool boolean target_unit:is_currently_flying(), unless you prefer to consider future flight capability by checking for target_unit:can_fly()
---@return boolean can_chase true if an attack can be ordered
function aca_util.unit_can_target(attacking_unit, target_unit, attacker_could_shoot, attacker_flight_bool, target_flight_bool)

    local can_chase = attacker_could_shoot or not attacking_unit:has_attribute("melee_disabled");

    if target_flight_bool then
        can_chase = can_chase and (attacker_could_shoot or attacker_flight_bool) and (not attacking_unit:has_attribute("always_flying") or target_unit:is_currently_flying());
    else
        can_chase = can_chase and (attacker_could_shoot or not attacking_unit:has_attribute("always_flying"));
    end;

    return can_chase;
end;

---@param unit_list battle_unit[]
function aca_util.sort_units_fastest_first(unit_list)
    table.sort(unit_list, function(unit_a, unit_b) return unit_a:fast_speed() > unit_b:fast_speed(); end);
end;

---@param unit_list battle_unit[]
function aca_util.sort_units_slowest_first(unit_list)
    table.sort(unit_list, function(unit_a, unit_b) return unit_a:fast_speed() < unit_b:fast_speed(); end);
end;

---@param su_list script_unit[]
function aca_util.sort_sus_fastest_first(su_list)
    table.sort(su_list, function(su_a, su_b) return su_a.unit:fast_speed() > su_b.unit:fast_speed(); end);
end;

---@param su_list script_unit[]
function aca_util.sort_sus_slowest_first(su_list)
    table.sort(su_list, function(su_a, su_b) return su_a.unit:fast_speed() < su_b.unit:fast_speed(); end);
end;

---@param list_to_search any[]
---@param to find any
---@return integer index -537 if not found (unset)
function aca_util.list_index_of(list_to_search, to_find)

    local index = -537;

    for i = 1, #list_to_search do
        local cur_val = list_to_search[i];
        if cur_val == to_find then
            index = i;
            break;
        end;
    end;

    return index;

end;

---@param list_to_search any[]
---@param to_remove any
---@return boolean was_found was found and removed
function aca_util.find_and_remove_from_list(list_to_search, to_remove)

    local index = aca_util.list_index_of(list_to_search, to_remove);
    local was_found = index >= 1;

    if was_found then
        table.remove(list_to_search, index);
    end;

    return was_found;
end;


--------------------------------------
-- math stuff added 2024-02-17
--------------------------------------

--finds the angle [-180, 180] degrees, inclusive, that the current_angle would need to turn in order to match desired_angle
--be sure to call this with either two bearings [0, 360] or with two angles [-180, 180]. Either is fine as long as both arguments match.
--note that a unit's bearing does not always match the direction the unit appears to be facing. It appears that the implementation is such that the
--bearing slowly approaches the ordered bearing over a few seconds, even if the unit has already visually turned and is moving in that direction
function aca_util.angle_change_needed(desired_angle, current_angle)

    local anglediff = desired_angle - current_angle;

    --force anglediff to be between -180 and 180
    if anglediff > 180 then
        anglediff = anglediff - 360;
    elseif anglediff < -180 then
        anglediff = anglediff + 360;
    end;

    return anglediff;
end;

--TWW2 used bearings between 0 and 360. Convert to -180 and 180 to match math.atan2
function aca_util.convert_to_lua_angle(bearing)
    if bearing > 180 then
        return bearing - 360;
    else
        return bearing;
    end;
end;

function aca_util.angle_between_vectors_xz(from, to)
	return math.atan2(to:get_x() - from:get_x(), to:get_z() - from:get_z());
end;

---@param rotating_unit battle_unit
---@param target_pos battle_vector
---@return number bearing_change A positive number of degrees origin_unit would need to turn to look at target_pos
function aca_util.bearing_change_needed(rotating_unit, target_pos)

    local angle_from_start_to_target = math.deg(aca_util.angle_between_vectors_xz(rotating_unit:position(), target_pos));
    return math.abs(aca_util.angle_change_needed(angle_from_start_to_target, aca_util.convert_to_lua_angle(rotating_unit:bearing())));

end;