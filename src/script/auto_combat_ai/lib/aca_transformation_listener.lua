-------------------------------------------------------------------------------------------------------------------------------
--Script Author: paperpancake/paperpancake5
-------------------------------------------------------------------------------------------------------------------------------

--This is a bit rough. It is subject to change and is not currently generalized to work in other mods.
--To use, require() this before Startup
--call requests_auto_combat_ai:add_transformation_callback during Startup
--call aca_transform_manager:setup_and_start during PrebattleWeather or PrebattleCinematic
--Ctrl + F to find other "public API functions"

--I hard-coded vanilla transformations in setup_transformations_for_this_mod, below
--For submods, use requests_auto_combat_ai:register_additional_transformation

--This transformation listener for Auto Combat AI:
--  - Only listens for friendly transformations
--  - Needs to handle cyclical transformations
--  - For compatibility with some mods, this needs to handle branched transformations, where one unit_key
--        could potentially transform into a choice of different units.
--        (This is for mods like https://steamcommunity.com/sharedfiles/filedetails/?id=2789892149)

-------------------------------------------------------------------------------------------------------------------------------
--- @section Helper functions
-------------------------------------------------------------------------------------------------------------------------------

-- Loops through all the units (allies and enemies) and calls
-- function_to_do for each one
---@param function_to_do fun(cur_unit:battle_unit) this function can optionally return true to break the loop early
---@param include_reinforcements? boolean
local function for_each_unit_in_local_army(function_to_do, include_reinforcements)

    local player_alliance = bm:alliances():item(bm:local_alliance());
    local player_army = player_alliance:armies():item(bm:local_army());
    
    --main army
    local player_units = player_army:units();
    local units_count = player_units:count();

    for unit_index = 1, units_count do
        local break_early = function_to_do(player_units:item(unit_index));
        if break_early then
            return;
        end;
    end;

    --reinforcements, if requested
    if include_reinforcements then
        for r_index = 1, player_army:num_reinforcement_units() do
            local r_units = player_army:get_reinforcement_units(r_index);
            
            if is_units(r_units) then --do I need this check? CA has it in their functions
                for unit_index = 1, r_units:count() do
                    local break_early = function_to_do(r_units:item(unit_index));
                    if break_early then
                        return;
                    end;
                end;
            end;
        end;
    end;
end;

--returns copy, count
---@param orig table
---@return table copy
---@return integer count
local function shallow_copy_simple_table(orig)
    local copy = {};
    local count = 0;
    for k, v in next, orig do
        copy[k] = v;
        count = count + 1;
    end;
    return copy, count;
end;

--Note that if a future summoned unit has an ability, this function won't know about it
--However, if the summons happens through a unit ability (not an army ability),
--this function will at least know about the ability that does the summoning
---@return table<string, boolean> all_abilities_in_this_battle indexed by the ability_key
local function enumerate_all_friendly_active_abilities_in_this_battle()
    local abilities_to_track = {};

    for_each_unit_in_local_army(
        function(current_unit)
            local current_abilities = current_unit:owned_non_passive_special_abilities();
            if is_table(current_abilities) then
                for k, ability_key in next, current_abilities do
                    abilities_to_track[ability_key] = true;
                end;
            end;
        end,
        true
    );

    return abilities_to_track;
end;

--just an internal helper function. See setup_transformations_for_this_mod
---@param transformation_table table<string, string|nil>[]
---@param allowed_abilities table<string, boolean> only include transformations that are possible based on the abilities in this battle
---@param ability_key string
---@param type_of_original_unit string
---@param type_of_transformed_unit string|nil if nil, the transformation *must* be cyclical
---@param cyclical_ability? string if the transformation can also be reversed, this parameter MUST be included. What is the ability_key for the reverse?
---@param summoned_ability? string if the transformable unit can be summoned, what is the unit ability key that summons that transformable unit?
local function _include_transformation_if_in_battle(transformation_table, allowed_abilities, ability_key, type_of_original_unit, type_of_transformed_unit, cyclical_ability, summoned_ability)
    if allowed_abilities[ability_key]
       or (is_string(cyclical_ability) and allowed_abilities[cyclical_ability])
       or (is_string(summoned_ability) and allowed_abilities[summoned_ability]) then

        local forward_transform = {
            ability_key = ability_key;
            orig_type = type_of_original_unit,
            transformed_type = type_of_transformed_unit, --Could be nil
        };
        table.insert(transformation_table, forward_transform);

        if is_string(cyclical_ability) then

                local reverse_transform = {
                    ability_key = cyclical_ability,
                    orig_type = type_of_transformed_unit, --intentionally reversed. Could be nil
                    transformed_type = type_of_original_unit, --intentionally reversed
                };
                table.insert(transformation_table, reverse_transform);

        end;
    end;
end;

--Register all possible transformations in the vanilla game
--tools/check_game_data.py (Auto Combat AI) compares this list with the game's table after a game update
--See also requests_auto_combat_ai:register_additional_transformation
---@param manager_obj aca_transform_manager 
local function setup_transformations_for_this_mod(manager_obj)

    local allowed_abilities = enumerate_all_friendly_active_abilities_in_this_battle();
    local transformations_to_register = {};

    ----------------------------------
    --WH3 Base Game
    ----------------------------------

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_main_lord_abilities_iron_dragon_dragon_form",
                                        "wh3_main_cth_cha_iron_dragon_0",
                                        "wh3_main_cth_cha_iron_dragon_1",
                                        "wh3_main_lord_abilities_iron_dragon_human_form"); --cyclical

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_main_lord_abilities_storm_dragon_dragon_form",
                                        "wh3_main_cth_cha_storm_dragon_0",
                                        "wh3_main_cth_cha_storm_dragon_1",
                                        "wh3_main_lord_abilities_storm_dragon_human_form"); --cyclical

    ----------------------------------
    --Shadows of Change DLC
    ----------------------------------

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_dlc24_lord_abilities_jade_dragon_dragon_form",
                                        "wh3_dlc24_cth_cha_yuan_bo_human",
                                        "wh3_dlc24_cth_cha_yuan_bo_dragon",
                                        "wh3_dlc24_lord_abilities_jade_dragon_human_form"); --cyclical

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_dlc24_lord_abilities_formless_horror",
                                        "wh3_dlc24_tze_cha_changeling",
                                        nil,
                                        "wh3_dlc24_lord_abilities_formless_horror_changeling"); --cyclical

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_dlc24_lord_abilities_formless_horror_quest_battle",
                                        "wh3_dlc24_tze_cha_changeling_quest_battle",
                                        "wh3_dlc24_grn_cha_grimgor_ironhide_quest_battle",
                                        "wh3_dlc24_lord_abilities_formless_horror_quest_battle_changeling_form"); --cyclical

    ----------------------------------
    --DLC27: Norsca's Dread Maw dives and comes back up (Auto Combat AI, 25/12)
    ----------------------------------

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh3_dlc27_unit_abilities_dread_maw_underground",
                                        "wh3_dlc27_nor_mon_dread_maw",
                                        "wh3_dlc27_nor_mon_dread_maw_underground",
                                        "wh3_dlc27_unit_abilities_dread_maw_surface"); --cyclical

    ----------------------------------
    --Pre-WH3 (for Immortal Empires)
    ----------------------------------

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh2_dlc14_lord_abilities_tzarkan",
                                        "wh2_dlc14_def_cha_malus_darkblade_0",
                                        "wh2_dlc14_def_cha_malus_darkblade_tzarkan_0",
                                        nil); --not cyclical

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh2_dlc14_lord_abilities_tzarkan_spite",
                                        "wh2_dlc14_def_cha_malus_darkblade_1",
                                        "wh2_dlc14_def_cha_malus_darkblade_tzarkan_1",
                                        nil); --not cyclical

    --Malus of the custom and multiplayer battles: his own unit, the same Tz'arkan (Auto Combat AI, 25/12)
    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh2_dlc14_lord_abilities_tzarkan_mp",
                                        "wh2_dlc14_def_cha_malus_darkblade_0_mp",
                                        "wh2_dlc14_def_cha_malus_darkblade_tzarkan_0",
                                        nil); --not cyclical

    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh2_dlc14_lord_abilities_tzarkan_spite_mp",
                                        "wh2_dlc14_def_cha_malus_darkblade_1_mp",
                                        "wh2_dlc14_def_cha_malus_darkblade_tzarkan_1",
                                        nil); --not cyclical

    --This transformation is in unit_set_unit_ability_junctions_table instead of land_unit_to_unit_abilities_junctions
    --(it does appear in unit_special_abilities_tables)
    _include_transformation_if_in_battle(transformations_to_register, allowed_abilities,
                                        "wh2_dlc14_lord_abilities_tzarkan_snikch",
                                        "wh2_dlc14_skv_cha_deathmaster_snikch_0",
                                        "wh2_dlc14_skv_cha_deathmaster_snikch_tzarkan_0",
                                        nil); --not cyclical

    ----------------------------------
    --Requests from other mods
    ----------------------------------
    requests_auto_combat_ai:_insert_requests_into(transformations_to_register, allowed_abilities);

    ----------------------------------
    --Register them with manager_obj
    ----------------------------------
    manager_obj:register_possible_transformations(transformations_to_register);

end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section Interface with other mods 
--- @desc Allow other mods to make requests, or make requests of other mods
-------------------------------------------------------------------------------------------------------------------------------

---@class requests_auto_combat_ai Externally, you should use the functions, not access the fields directly. The fields are subject to change.
requests_auto_combat_ai = {
    additional_transformations = {};
    transformation_callback_list = {};
};

--public API function
--Call this in the "Startup" phase if needed
--
--Example usage:
--
--      bm:register_phase_change_callback(
--          "Startup",
--          function()
--              if is_table(requests_auto_combat_ai) and is_function(requests_auto_combat_ai.register_additional_transformation) then
--                  requests_auto_combat_ai:register_additional_transformation("your_ability_key", "your_original_unit_type", "your_transformed_unit_type");
--              end;
--          end
--      );
---@param ability_key string
---@param type_of_original_unit string
---@param type_of_transformed_unit string|nil if using nil, the transformation *must* be cyclical. Use nil for units like the Changeling that have variable or many possible transformations
---@param cyclical_ability_key? string optional - if the transformation can also be reversed, what is the ability_key for the reverse transformation?
---@param summoned_ability_key? string optional - if the transformable unit can be summoned, what is the unit ability that summons that transformable unit?
function requests_auto_combat_ai:register_additional_transformation(ability_key, type_of_original_unit, type_of_transformed_unit, cyclical_ability_key, summoned_ability_key)

    if is_string(ability_key)
        and is_string(type_of_original_unit)
        and (is_string(type_of_transformed_unit) or type_of_transformed_unit == nil) then

            local to_add = {
                ability_key = ability_key,
                orig_type = type_of_original_unit,
                transformed_type = type_of_transformed_unit,

                cyclical_ability = cyclical_ability_key,
                summoned_ability = summoned_ability_key,
            };

            if not self:was_modded_transform_already_requested(to_add) then
                table.insert(self.additional_transformations, to_add);
            end;
    else
        out("Pancake Transformation Listener >> WARNING: requests_auto_combat_ai:register_additional_transformation was called with incorrect arguments, so is being ignored.");
    end;
end;

---public API function
---@param callback_key string can be any unique string (if you reuse a callback_key, the existing callback will be overriden)
---@param callback fun(old_unit:battle_unit, new_unit:battle_unit)
function requests_auto_combat_ai:add_transformation_callback(callback_key, callback)
    self.transformation_callback_list[callback_key] = callback;
end;

---public API function
---@return boolean found_transformation this just reports whether any transformation was found. See also add_transformation_callback
function requests_auto_combat_ai:check_for_transformations()
    return aca_transform_manager:check_for_transformations();
end;

--internal function
--inserts the requests into the given table, overwriting any existing entries
---@param given_table table<string, string>[]
---@param allowed_abilities table<string, boolean>
function requests_auto_combat_ai:_insert_requests_into(given_table, allowed_abilities)

    for k, v in next, self.additional_transformations do --this could use a numerical for-loop, but this works as well
        _include_transformation_if_in_battle(given_table, allowed_abilities,
                                             v.ability_key, v.orig_type, v.transformed_type, v.cyclical_ability, v.summoned_ability);
    end;
end;

--This doesn't check whether requests duplicated vanilla transformations. --low impact: Should the checks instead be in the registration function, like perhaps _include_transformation_if_in_battle?
---@param request_to_check table<string, string>
function requests_auto_combat_ai:was_modded_transform_already_requested(request_to_check)

    local was_already_requested = false;

    for i = 1, #self.additional_transformations do
        local is_identical = true;
        local other_request = self.additional_transformations[i];
        
        for k, v in next, other_request do
            if request_to_check[k] ~= v then
                is_identical = false;
                break;
            end;
        end;

        if is_identical then
            was_already_requested = true;
            break;
        end;
    end;

    return was_already_requested;
end;

function requests_auto_combat_ai:notify_of_detected_transformation(old_unit, new_unit)
    for k, cur_callback in next, self.transformation_callback_list do
        cur_callback(old_unit, new_unit);
    end;
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section aca_transform_manager
--- @desc I recommend that external files interact with this through requests_auto_combat_ai
-------------------------------------------------------------------------------------------------------------------------------

---@class aca_transform_manager
---@field last_transform_check_ms number millisecond timestamp from bm:time_elapsed_ms
---@field possible_transformations table<string, nil|table<string, boolean>> possible_transformations[type_of_old_unit] = nil if it can't transform, otherwise possible_transformations[type_of_old_unit][type_of_new_unit] = true
---@field possible_final_types table<string, nil|table<string, boolean>> the reverse of possible_transformations. possible_final_types[type_of_new_unit] = nil if it's not a final type, otherwise possible_final_types[type_of_new_unit][type_of_old_unit] = true
---@field unspecified_final_types nil|table<string, string> Only cyclical transformations are currently supported for unspecified_final_types. For units like the Changeling with unspecified transformation targets. self.unspecified_final_types[key_of_original_Changeling_unit] = cyclical_ability_key_to_transform_back_into_Changeling
---@field transform_ability_keys table<string, boolean> transform_ability_keys[ability_key] = true if it exists, nil otherwise
---@field could_transform table<string, battle_unit> could_transform[ui_id] = unit
---@field known_units_with_final_form table<string, battle_unit> The important part of this is that the units are known. That is, we know they weren't just created by a transformation. When a unit transforms, it is removed from this list so that it doesn't interfere with cyclical transformations. This might also contain units that didn't transform at all, but started the battle as that way known_units_with_final_form[ui_id_of_active_unit] = currently existing battle_unit that the original transformed into (not necessarily deployed).
aca_transform_manager = {
    last_transform_check_ms = -1,
    possible_transformations = {},
    possible_final_types = {},
    unspecified_final_types = nil,
    transform_ability_keys = {},
    could_transform = {},
    known_units_with_final_form = {},
};

--call this before deployment starts
---@param transformations_to_register table<string, string>[]
function aca_transform_manager:register_possible_transformations(transformations_to_register)

    --identify unspecified_final_types
    --for example, the reverse transformation when something is changing back to the Changeling
    --this is done first so that in case we ever need to identify a known_units_with_final_form for an unspecified_final_type
    for i = 1, #transformations_to_register do
        local v = transformations_to_register[i];

        if v.orig_type == nil and v.transformed_type ~= nil and v.ability_key ~= nil then
            
            --in the Changeling example, ability_key is the Changeling's cyclical_ability type
            --                      and  transformed_type is the Changeling's unit key
            if not self.unspecified_final_types then
                self.unspecified_final_types = {};
            end;
            self.unspecified_final_types[v.transformed_type] = v.ability_key;

            --Check two things:
            --1. Handle existing units of transformed_type (e.g. the Changeling; it is type_new_unit because this is the reverse transformation; the if-statement currently excludes the forward transformation direction)
            --2. Handle existing units capable of using ability_key (the reverse transformation, e.g. something that could transform into the Changeling)
            for_each_unit_in_local_army(
                function (current_unit)
                    if current_unit:type() == v.transformed_type or self:unit_has_special_ability(current_unit, v.ability_key) then
                        self.could_transform[current_unit:unique_ui_id()] = current_unit;
                        self.known_units_with_final_form[current_unit:unique_ui_id()] = current_unit;
                    end;
                end
            );

        end;
    end;

    --now handle all other transformations
    for i = 1, #transformations_to_register do
        local v = transformations_to_register[i];
        local ability_key = v.ability_key;
        local type_of_old_unit = v.orig_type;
        local type_of_new_unit = v.transformed_type;
        
        if ability_key then

            self.transform_ability_keys[ability_key] = true;

            if type_of_old_unit and type_of_new_unit then

                --add to self.possible_transformations
                if not is_table(self.possible_transformations[type_of_old_unit]) then
                    self.possible_transformations[type_of_old_unit] = {};
                end;
                self.possible_transformations[type_of_old_unit][type_of_new_unit] = true;

                --add to self.possible_final_types
                if not is_table(self.possible_final_types[type_of_new_unit]) then
                    self.possible_final_types[type_of_new_unit] = {};
                end;
                self.possible_final_types[type_of_new_unit][type_of_old_unit] = true;

                for_each_unit_in_local_army(
                    function(current_unit)
                        if current_unit:type() == type_of_old_unit then
                            self.could_transform[current_unit:unique_ui_id()] = current_unit;
                        elseif current_unit:type() == type_of_new_unit then
                            self.known_units_with_final_form[current_unit:unique_ui_id()] = current_unit;                            
                        end;
                    end,
                    true
                );

            end;
        end;
    end;
end;

--just a helper function
---@param unit_to_check battle_unit
---@param ability_to_look_for string
function aca_transform_manager:unit_has_special_ability(unit_to_check, ability_to_look_for)
    return unit_to_check:can_perform_special_ability(ability_to_look_for); --this should check whether the unit owns the ability, not whether it is currently usable; afaik, can_perform_special_ability is just named confusingly
end;

---@param old_unit battle_unit
---@param new_unit battle_unit
function aca_transform_manager:handle_transformation(old_unit, new_unit)

    local old_id = old_unit:unique_ui_id();
    local new_id = new_unit:unique_ui_id();

    self.known_units_with_final_form[old_id] = nil; --in case of a cyclical transformation, clear this if it already exists
    self.known_units_with_final_form[new_id] = new_unit;

    self.could_transform[old_id] = nil;

    --Check to see whether new_unit can transform
    --(it doesn't matter how many things the new_unit could tranform into. Just whether or not it can transform.)
    if self:has_any_registered_transformation(new_unit, new_unit:type()) then
        self.could_transform[new_id] = new_unit;
    end;

    requests_auto_combat_ai:notify_of_detected_transformation(old_unit, new_unit);
end;

---Assumes self.unspecified_final_types ~= nil. Check this before calling
---@param unit_to_check battle_unit
---@return nil|string orig_unit_type nil if not a final form, otherwise returns the type of unit that can transform into unit_to_check
function aca_transform_manager:is_final_form_of_unspecified_registered_transform(unit_to_check)
    for orig_unit_type, abil in next, self.unspecified_final_types do
        if self:unit_has_special_ability(unit_to_check, abil) then
            return orig_unit_type;
        end;
    end;

    return nil;
end;

---@param unit battle_unit
---@param unit_type string
function aca_transform_manager:has_any_registered_transformation(unit, unit_type)
    return self.possible_transformations[unit_type] or (self.unspecified_final_types and (self.unspecified_final_types[unit_type] or self:is_final_form_of_unspecified_registered_transform(unit)));
end;

---@param unit battle_unit
---@param unit_type string
function aca_transform_manager:is_possible_final_type(unit, unit_type)
    return self.possible_final_types[unit_type] or (self.unspecified_final_types and (self.unspecified_final_types[unit_type] or self:is_final_form_of_unspecified_registered_transform(unit)));
end;

--this is hackish
--check that everything that is in the could_transform list is still in the army lists somewhere
--if there's one that's not in the army list but is still deployed and is not shattered_or_dead, then assume it transformed and match it with the new ones
--in case multiple transform at once, also match the units based on positions
--this function does nothing (returns immediately) if there are no units in the battle that have registered transformations
---@return boolean found_transformation this just reports whether any transformation was found. See also add_transformation_callback
function aca_transform_manager:check_for_transformations()

    --optimizations
    if not next(self.could_transform, nil) then --if table.is_empty(self.could_transform) then
        --we know of nothing that can transform, so no need to continue
        --will this skip summoned units that can transform? (there are no vanilla ones that I know of)
        return false;
    elseif bm:time_elapsed_ms() - self.last_transform_check_ms < (bm:model_tick_time_ms() - 1) then
        --we've already checked this tick, so don't continue
        --note: checking bm:time_elapsed_ms assumes that no transformations will take place while the game is paused
        --      if that ever changes, I'll need to revisit this to be sure I'm not delaying some checks while the game is paused
        --      While paused, this function should only be getting called on demand by was_unit_created_through_transformation
        --      So perhaps I could use a real_timer callback from TimerManager or something
        return false;
    end;

    local originals_transformed, num_originals = shallow_copy_simple_table(self.could_transform); --start originals_transformed assuming everything transformed
                                                                                                  --and remove the ones that didn't
    local final_forms = {}; --start final_forms with nothing and add as we go
    local num_finals = 0;

    for_each_unit_in_local_army(
        function(current_unit)

            local ui_id = current_unit:unique_ui_id();

            --To consider: unit has no transformation
            --             unit is not yet transformed
            --             unit is transformed and it's final
            --             unit is transformed and it's cyclical
            --             unit is dead or not deployed

            --This assumes that if a ui_id is still in self.could_transform, then it hasn't transformed yet
            --If CA ever has any transformations reuse the same ui_id, this will need to be revisited
            if current_unit:is_deployed() then

                if self.could_transform[ui_id] then
                    --since it's still in the army list, remove it from the originals_transformed
                    originals_transformed[ui_id] = nil;
                    num_originals = num_originals - 1;
                
                elseif self:is_possible_final_type(current_unit, current_unit:type()) then

                    if not self.known_units_with_final_form[ui_id] then

                        --A note to myself because I keep forgetting: in elseif check above,
                        --self.known_units_with_final_form is necessary to check. It doesn't mistakenly filter out
                        --cyclical transformations because the only units in this list were already known to exist previous to this transformation check,
                        --so they shouldn't be added to this final_forms table here anyway. (And if a known unit transforms again, it is
                        --removed from self.known_units_with_final_forms, so that it won't be filtered out later.)

                        final_forms[ui_id] = current_unit;
                        num_finals = num_finals + 1;

                    elseif not is_shattered_or_dead(current_unit) then
                        --we don't know about this unit yet (maybe it was a summoned unit?)
                        --add it to the could_transform list
                        --(don't add it to the originals_transformed, since it's still in the army list)
                        self.could_transform[ui_id] = current_unit;
                    end;

                end;

            else --not deployed
                if self.could_transform[ui_id] then
                    originals_transformed[ui_id] = nil;
                    num_originals = num_originals - 1;
                end;
            end;
        end,
        true --include reinforcements
    );

    local found_transformation = false;

    if num_originals == 1 and num_finals == 1 then --this just optimizes so we don't need to do the loop if there is just one to match
        local _, old_unit = next(originals_transformed, nil);
        local _, closest_final_form = next(final_forms, nil);
        found_transformation = true;
        self:handle_transformation(old_unit, closest_final_form);

    elseif num_originals > 1 and num_finals > 1 then

        --we need some way to match the old units with new ones if there were multiple transform at once
        --right now, I'm trying to do that with based on positions
        for old_ui_id, old_unit in next, originals_transformed do
            
            local old_position = old_unit:position();
            local min_distance = 999999999;
            local closest_final_form = nil;

            local old_type = old_unit:type();
            local available_final_types_to_check = self.possible_transformations[old_type];

            --check specified transformations
            if is_table(available_final_types_to_check) then

                for final_type, _ in next, available_final_types_to_check do

                    --look for the final form with closest position
                    for new_ui_id, new_unit in next, final_forms do
                        if new_unit:type() == final_type then
                            local new_position = new_unit:position();
                            local dist = old_position:distance_xz(new_position);
                            if dist < min_distance then
                                closest_final_form = new_unit;
                                min_distance = dist;
                            end;
                        end;
                    end;

                end;
            end;

            --also check unspecified transformations
            if self.unspecified_final_types then

                --check for unspecified forward transform
                if self.unspecified_final_types[old_type] then
                    
                    local ability_to_look_for = self.unspecified_final_types[old_type];

                    for new_ui_id, new_unit in next, final_forms do
                        if self:unit_has_special_ability(new_unit, ability_to_look_for) then
                            local new_position = new_unit:position();
                            local dist = old_position:distance_xz(new_position);
                            if dist < min_distance then
                                closest_final_form = new_unit;
                                min_distance = dist;
                            end;
                        end;
                    end;

                --check for unspecified reverse transformation
                else
                    local orig_form_type = self:is_final_form_of_unspecified_registered_transform(old_unit);
                    if orig_form_type then

                        for new_ui_id, new_unit in next, final_forms do
                            if new_unit:type() == orig_form_type then
                                local new_position = new_unit:position();
                                local dist = old_position:distance_xz(new_position);
                                if dist < min_distance then
                                    closest_final_form = new_unit;
                                    min_distance = dist;
                                end;
                            end;
                        end;

                    end;
                end;

            end;

            if closest_final_form then

                found_transformation = true;
                self:handle_transformation(old_unit, closest_final_form);

            elseif not self.no_match_found_warning_given then
                out("&&& Mod Transform Manager: Warning: no transformation was found for "..tostring(old_unit:name()).." -> "..tostring(old_unit:type())..
                    ". Please tell paperpancake (the modder).");
                self.no_match_found_warning_given = true; --don't keep spamming the log file
            end;
        end;
    end;

    --if there is a mismatch, output a warning to the log file
    if num_originals ~= num_finals and not self.mismatched_warning_given then
        out("&&& Mod Transform Manager: Warning: "..tostring(num_originals).." original transformation forms were found, which doesn't match the "
            ..tostring(num_finals).." final forms that were found. Please tell paperpancake (the modder).");
        self.mismatched_warning_given = true; --don't keep spamming the log file
    end;

    return found_transformation;
end;

function aca_transform_manager:phase_prebattle()
    setup_transformations_for_this_mod(self);

    --initialize self.last_transform_check_ms to anything that won't interfere with our first check
    self.last_transform_check_ms = bm:time_elapsed_ms() - 5000;
end;

function aca_transform_manager:phase_deployed()
    --for now, only check upon request?
    --[[
    bm:repeat_callback(
        function()
            if not self.is_battle_complete then
                aca_transform_manager:check_for_transformations();
            end;
        end,
        700,
        "aca_transform_check_repeated_callback"
    );
    ]]--
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section Register listeners
-------------------------------------------------------------------------------------------------------------------------------

--This gets called when the ability starts the wind up, so I don't think this is helping.
--Also, note that the command handler isn't triggered when the AI uses a transformation ability (in CA's implementation at the time of writing)
--[[
bm:register_command_handler_callback(
    "Special Ability",
    function(context)
        local ability_name = context:get_string1();

        if aca_transform_manager.transform_ability_keys[tostring(ability_name)] then
            aca_transform_manager:check_for_transformations();
        end;
    end,
    "aca_transform_ability_listener"
);
]]--

--Public API function
--call this during PrebattleWeather
function aca_transform_manager:setup_and_start()
    aca_transform_manager:phase_prebattle();
    bm:register_phase_change_callback("Deployed", function() aca_transform_manager:phase_deployed(); end);
    bm:register_phase_change_callback("Complete", function() aca_transform_manager.is_battle_complete = true; end);
end;