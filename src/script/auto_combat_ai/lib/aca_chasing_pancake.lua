-- T234: timer callbacks run under pcall once Auto Combat AI's guard is loaded (aca_util.guarded)
local function aca_guarded(name, fn)
    if aca_util and aca_util.guarded then return aca_util.guarded(name, fn); end;
    return fn;
end;

require("aca_pan_unit_data");
--require("aca_pan_util"); --this should already be available from aca_iii_main

aca_chasing = {
    is_debug = false,

    --TOCONSIDER: implement this? (CTRL+F for chasers_counter)
    --chasers_counter = {} --chasers_counter[ui_id] = integer count of how many have been assigned to shoot or melee attack --TODO: I could take better advantage of this
    --chasers_surround = {};
};

---@param msg string
function aca_chasing:debug(msg)
    if self.is_debug then
        out(">>> Auto Combat AI -> aca_chasing >>> "..tostring(msg));
    end;
end;

--------------------------------------------


local config;

local prev_ranged_target_table = {}; --prev_ranged_target_table[friend_su.unit:unique_ui_id()] = enemy_unit or nil
local prev_melee_target_table = {}; -- we can't rely on unit:current_target, because it might not match range and melee, and ranged units seem to sometimes switch current_target without orders
local prev_halted_table = {};

--initializing function
function aca_chasing:start_chasing_mode()

    --uncomment this debugging block if trying to track down a script break
    --see https://www.lua.org/pil/23.1.html
    --[[
    local function call_hook(event)

        local info = debug.getinfo(2, "Sn");
        if info ~= nil and info.name ~= nil then
            if info.short_src and info.short_src == "[string \"script\\auto_combat_ai\\lib\\aca_chasing_pancake.lua\"]" then
                out(string.format("&& @@ in aca_chasing, %s %s", tostring(event), tostring(info.name)));
            end;
        end;
    end;
    debug.sethook(call_hook, "cr");
    ]]--

    config = auto_combat_ai:get_config();

    --T286: orders given before a change of channel no longer hold
    prev_ranged_target_table, prev_melee_target_table, prev_halted_table = {}, {}, {};

    config.ms_between_chase_logic = 6100; --TOCONSIDER: this currently isn't a config option. Should it be?

    config.RANGE_FACTOR = 0.825; --TOCONSIDER: this currently isn't a config option. Should it be?

    self:reset_chasing_callbacks();

end;

function aca_chasing:clear_chasing_callbacks()
    bm:remove_process("auto_combat_ai_chase_remaining_enemies_initial");
    bm:remove_process("auto_combat_ai_chase_remaining_enemies");
end;

function aca_chasing:reset_chasing_callbacks()

    if auto_combat_ai.current_phase >= aca_util.MOCK_VICTORY_COUNTDOWN then

        if not auto_combat_ai:remove_any_without_ucs(false) then
            self:clear_chasing_callbacks();
            bm:callback(aca_guarded("auto_combat_ai_chase_remaining_enemies_initial", function() self:_chase_routing_enemies() end), 200, "auto_combat_ai_chase_remaining_enemies_initial");
            bm:repeat_callback(aca_guarded("auto_combat_ai_chase_remaining_enemies", function() self:_chase_routing_enemies() end), config.ms_between_chase_logic, "auto_combat_ai_chase_remaining_enemies");
        end;
    end;
end;

------------------------------------------------------------------------------

--TOCONSIDER: make these config options (or have a general option for how careful to be that controls a group of variables)
--          if I make these config options, they will be ignored in some chasing versions like the original
--          also, change access to config.min... instead of aca_chasing.min...
aca_chasing.min_ranged_prox = 28.0;
aca_chasing.min_fwm_prox = aca_chasing.min_ranged_prox;

---@diagnostic disable-next-line: duplicate-set-field
function aca_chasing:_chase_routing_enemies()

    --self:debug("--------Start of _chase_routing_enemies--------");

    if auto_combat_ai:can_use_mod_commands() and auto_combat_ai.ai_list and #auto_combat_ai.ai_list > 0 then

        if auto_combat_ai:remove_any_without_ucs(false) then
            --self:debug("returning early from _chase_routing_enemies");
            return; --setup_or_update_ai will be called and will call this in turn, so avoid the repeat call
        end;

        --self:reset_chasers_counters();

        local enemyforce = aca_chasing:get_enemy_force(); --note that I generally don't remove units from enemyforce (unlike unmatched_enemy_ground, etc)
        
        if #enemyforce <= 0 then
            return;
        end;
        
        local proximity_cache = self:mk_proximity_cache(enemyforce);

        --sts === "stop to shoot" (that is, they can't fwm)
        --fwmMelee are for fwm units that should usually be treated as melee (ie, AiUsage includes melee in the land_units_table)
        local free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, free_ranged_sus = {}, {}, {}, {}, {};
        self:_fill_friendly_tables(proximity_cache, free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, free_ranged_sus);

        self:manage_fwm_fire_at_wills(free_fwmMelee_sus, enemyforce, proximity_cache);
        self:manage_fwm_fire_at_wills(free_fwm_sus, enemyforce, proximity_cache);
        
        self:_assign_all(enemyforce, proximity_cache, free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, free_ranged_sus);
    end;

    --self:debug("--------End of _chase_routing_enemies--------");
end;


function aca_chasing:_assign_all(enemyforce, proximity_cache, free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, free_ranged_sus)

    --the initial passes are limited to good matches, so I think it might be safe to try to match the fast enemies first
    aca_util.sort_units_fastest_first(enemyforce);

    --first pass for melee and units acting like melee
    local matched_enemies, unmatched_enemy_fliers, unmatched_enemy_ground = self:_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce);

    --now that the initial melee pass is complete, reduce complexity by adding any remaining to either free_melee_sus or free_fwm_sus (I haven't settled on which is preferred)
    --TOCONSIDER: should they be added to free_fwm_sus or free_melee_sus? fwm units can be treated as strictly ranged units, which could be odd unless enemies are all fliers, etc
    --            note that if you instead keep free_fwmMelee_sus separate from either, be sure to add these units to free_leftover_sus in all if-else-branches below
    self:add_to_list(free_fwm_sus, free_fwmMelee_sus);

    local free_leftover_sus = nil;

    if (#free_fwm_sus + #free_ranged_sus + #free_hybrid_sts_sus) > 0 then

        local matched_under_fire_enemies = {};

        self:_try_to_keep_ranged_targets_consistent(free_ranged_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies, matched_under_fire_enemies, proximity_cache);
    
        self:_assign_fwm_chargers_to_unmatched(true, free_fwm_sus, unmatched_enemy_fliers, matched_enemies, proximity_cache); --fliers
        self:_assign_fwm_chargers_to_unmatched(true, free_fwm_sus, unmatched_enemy_ground, matched_enemies, proximity_cache); --ground

        self:_assign_ranged_initial(free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

        --TOCONSIDER: should I merge the call for hybrid and ranged, or keep them separate?
        --      merging allows for better picks because we can consider both at once when finding the best match
        --      while keeping them separate allows for prioritizing ranged over hybrid
        --TOCONSIDER: do I want this here or after _assign_melee_and_hybrid_third_pass?
        self:_assign_ranged_initial(free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

        self:_assign_fwm_tailers(free_fwm_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, proximity_cache);
        self:_assign_fwm_acting_as_ranged(free_fwm_sus, matched_under_fire_enemies, proximity_cache);

        self:_assign_melee_and_hybrid_second_pass(free_melee_sus, free_hybrid_sts_sus, matched_enemies);

        --now that the initial passes are finished, re-sort to prioritize slow enemies (for the functions that loop over enemies instead of friends)
        aca_util.sort_units_slowest_first(unmatched_enemy_fliers);
        aca_util.sort_units_slowest_first(unmatched_enemy_ground);
        aca_util.sort_units_slowest_first(matched_enemies);

        self:_assign_melee_and_hybrid_third_pass(free_melee_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, matched_enemies); --fliers
        self:_assign_melee_and_hybrid_third_pass(free_melee_sus, free_hybrid_sts_sus, unmatched_enemy_ground, matched_enemies); --ground

        self:_assign_ranged_second_pass_helper(free_ranged_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

        --non-picky fwm to unmatched fliers and ground
        self:_assign_fwm_chargers_to_unmatched(false, free_fwm_sus, unmatched_enemy_fliers, matched_enemies, proximity_cache); --fliers
        self:_assign_fwm_chargers_to_unmatched(false, free_fwm_sus, unmatched_enemy_ground, matched_enemies, proximity_cache); --ground

        self:_assign_ranged_third_pass_helper(free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

        --T286: every enemy left is a shooter's target: the others go too instead of halting (a wall may stop the shots)
        if #matched_enemies + #unmatched_enemy_fliers + #unmatched_enemy_ground == 0 then
            matched_enemies = matched_under_fire_enemies;
        end;

        free_leftover_sus = free_fwm_sus;
        if #free_melee_sus > 0 then
            self:add_to_list(free_leftover_sus, free_melee_sus);
        end;
        if #free_hybrid_sts_sus > 0 then
            self:add_to_list(free_leftover_sus, free_hybrid_sts_sus);
        end;
        if #free_ranged_sus > 0 then
            --don't include if manning artillery, but be sure to halt them if they don't get put into the list
            --put other ranged last so they are slightly deprioritized
            for i = 1, #free_ranged_sus do
                local ranged_su = free_ranged_sus[i];
                if ranged_su.unit:can_use_behaviour("abandon_artillery_engines") then
                    self:_halt_su(ranged_su);
                else
                    free_leftover_sus[#free_leftover_sus+1] = free_ranged_sus[i];
                end;
            end;
        end;

    else --no ranged units (including hybrid), so just finish up melee stuff

        self:_assign_melee_and_hybrid_second_pass(free_melee_sus, free_hybrid_sts_sus, matched_enemies);
    
        --now that the initial passes are finished, re-sort to prioritize slow, easier-to-catch targets
        aca_util.sort_units_slowest_first(unmatched_enemy_fliers);
        aca_util.sort_units_slowest_first(unmatched_enemy_ground);
        aca_util.sort_units_slowest_first(matched_enemies);

        self:_assign_melee_and_hybrid_third_pass(free_melee_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, matched_enemies); --fliers
        self:_assign_melee_and_hybrid_third_pass(free_melee_sus, free_hybrid_sts_sus, unmatched_enemy_ground, matched_enemies); --ground

        free_leftover_sus = free_melee_sus;
    end;


    self:_assign_any_remaining(free_leftover_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies);

end;


function aca_chasing:add_to_list(final_list, list_to_add)
    for i = 1, #list_to_add do
        final_list[#final_list+1] = list_to_add[i];
    end;

    return final_list;
end;


---note: this might be called consecutively with free_fwmMelee_sus and with free_melee_sus
---@param friendly_fwm_sus script_unit[]
---@param enemyforce battle_unit[]
---@param proximity_cache table<integer, table>
function aca_chasing:manage_fwm_fire_at_wills(friendly_fwm_sus, enemyforce, proximity_cache)

    for i = 1, #friendly_fwm_sus do
        local friend_su = friendly_fwm_sus[i];
        local friend_unit = friend_su.unit;
        
        local nearest_enemy = self:find_nearest_enemy_to(friend_unit, enemyforce);

        local uc = friend_su.uc;
        if self.min_fwm_prox < self:get_prox(proximity_cache, nearest_enemy, friend_unit) then
            uc:fire_at_will(true);
        else
            uc:fire_at_will(false);
        end;
        uc:release_control();
    end;

end;

---@param friend_unit battle_unit
---@param enemy_list battle_unit[]
---@return battle_unit[] closest_enemy
function aca_chasing:find_nearest_enemy_to(friend_unit, enemy_list)
    local closest_enemy = nil;
    local closest_dist = aca_util.BIG_NUMBER;

    for i = 1, #enemy_list do
        local enemy_unit = enemy_list[i];
        local dist = friend_unit:position():distance_xz(enemy_unit:position());

        if dist < closest_dist then
            closest_dist = dist;
            closest_enemy = enemy_unit;
        end;
    end;

    return closest_enemy;
end;


local orig_func_rmv_ai = auto_combat_ai.remove_from_ai;
auto_combat_ai.remove_from_ai = function(self, su_to_remove, skip_ai_list_update, skip_exclusion)
    orig_func_rmv_ai(self, su_to_remove, skip_ai_list_update, skip_exclusion);
    if su_to_remove then
        local ui_id = su_to_remove.unit:unique_ui_id();
        prev_ranged_target_table[ui_id] = nil;
        prev_melee_target_table[ui_id] = nil;
        prev_halted_table[ui_id] = nil;
    end;
end;


function aca_chasing:_prev_range_target_if_still_valid(friend_unit, proximity_cache)

    local still_valid_target = nil;

    local prev_ranged_target = prev_ranged_target_table[friend_unit:unique_ui_id()];

    if prev_ranged_target then

        if prev_ranged_target:is_valid_target() and prev_ranged_target:number_of_men_alive() > 0 then

            local dist = friend_unit:position():distance_xz(prev_ranged_target:position());
            if dist < config.RANGE_FACTOR*friend_unit:missile_range() and aca_util.bearing_change_needed(prev_ranged_target, friend_unit:position()) < 30.0 
                and self:get_prox(proximity_cache, prev_ranged_target, friend_unit) > self.min_ranged_prox then
                    
                still_valid_target = prev_ranged_target;
            end;
        end;
    end;

    return still_valid_target;
end;

--TOCONSIDER: uncomment these functions and use them? (CTRL+F for the function names)
--function aca_chasing:reset_chasers_counters()
--    for k, v in self.chasers_counter do
--        self.chasers_counter[k] = 0;
--    end;
--end;

--function aca_chasing:increment_chasers_count(enemy_ui_id)
--
--    if not self.chasers_counter[enemy_ui_id] then
--        self.chasers_counter[enemy_ui_id] = 1;
--    else
--        self.chasers_counter[enemy_ui_id] = self.chasers_counter[enemy_ui_id] + 1;
--    end;
--
--end;

--function aca_chasing:get_chasers_count(enemy_ui_id)
--    return self.chasers_counter[enemy_ui_id];
--end;

---To stop ranged units from switching targets like crazy, remove ranged units from consideration if their previous target is still valid and in range
---@param free_ranged_sus script_unit[]
---@param free_hybrid_sts_sus script_unit[]
---@param unmatched_enemy_fliers battle_unit[]
---@param unmatched_enemy_ground battle_unit[]
---@param matched_enemies battle_unit[]
---@param matched_under_fire_enemies battle_unit[]
---@param proximity_cache table<integer, table>
function aca_chasing:_try_to_keep_ranged_targets_consistent(free_ranged_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies, matched_under_fire_enemies, proximity_cache)
    
    for _, friend_sus in ipairs({free_ranged_sus, free_hybrid_sts_sus}) do

        for friend_i = #friend_sus, 1, -1 do

            --we can assume the friend_su still has ammo because it was categorized by _fill_friendly_tables
            local friend_su = friend_sus[friend_i];
            local friend_unit = friend_su.unit;

            local still_valid_target = self:_prev_range_target_if_still_valid(friend_unit, proximity_cache);

            if still_valid_target and not friend_unit:is_idle() then --TOCONSIDER: Do I need to check idle over time?

                table.remove(friend_sus, friend_i); --T286: without this the unit changed target at every pass
                
                --find enemy in whatever table it currently is in. If it is in matched_enemies, leave it there.
                local enemies_to_search = unmatched_enemy_ground;
                if still_valid_target:is_currently_flying() then
                    enemies_to_search = unmatched_enemy_fliers;
                end;

                if aca_util.find_and_remove_from_list(enemies_to_search, still_valid_target) then

                    --no need to re-issue the order --TOCONSIDER: though if the unit is in guard mode, we might need to adjust the range check to be smaller? since it intentionally won't pursue
                    table.insert(matched_under_fire_enemies, still_valid_target);
                    --self:increment_chasers_count(still_valid_target:unique_ui_id());

                --elseif aca_util.list_index_of(matched_enemies, still_valid_target) then
                --    --do nothing. leave it there.
                --else
                --    aca_util.out("ERROR! still_valid_target not found in either list (umatched or matched). Please tell the modder maintaining Auto Combat AI you received this error.");
                end;

            end;

        end;

    end;

end;


function aca_chasing:_fill_friendly_tables(proximity_cache, free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, free_ranged_sus)

    local ai_list_ref = auto_combat_ai.ai_list;
    local should_forbid_firing = auto_combat_ai:chasing_config_forbids_firing();

    for i = #ai_list_ref, 1, -1 do

        local tmp_su = ai_list_ref[i];

        local tmp_unit = tmp_su.unit;

        if not is_routing_or_dead(tmp_unit) and tmp_unit:is_controllable() then

            local has_ammo = tmp_unit:ammo_left() > 0;
            local unit_type = tmp_unit:type();
            local can_fwm = tmp_unit:has_attribute("mounted_fire_move");

            --TOCONSIDER: do I need to drop siege equipment or abandon artillery using unitcontroller:change_behaviour_active()?

            if should_forbid_firing and has_ammo then

                tmp_su.uc:fire_at_will(false);
                tmp_su.uc:melee(true);

                if (tmp_unit:can_use_behaviour("abandon_artillery_engines") or tmp_unit:has_attribute("melee_disabled")) then
                    self:_halt_su(tmp_su);
                end;
                tmp_su.uc:release_control(); --at every pass: a unit already halted is not halted (nor released) again
            end;

            --insert into appropriate tables
            --TOCONSIDER: Do I need to treat is_unit_type_melee_with_ammo differently? How? (ie, don't move under, don't act as range. But still respect prox)
            if has_ammo and can_fwm and not should_forbid_firing then

                if aca_unit_data:is_unit_type_melee_with_ammo(unit_type) then
                    
                    --note that this is fwmMelee only. melee_with_ammo that can't fwm are handled seperately further below
                    table.insert(free_fwmMelee_sus, tmp_su);
                    --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to fwmMELEEfwm sus");
                    
                else

                    table.insert(free_fwm_sus, tmp_su);
                    --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to FWM sus");

                end;

            elseif has_ammo and not should_forbid_firing then

                tmp_su.uc:fire_at_will(false);
                tmp_su.uc:release_control();

                if aca_unit_data:is_unit_type_melee_with_ammo(unit_type) then

                    table.insert(free_hybrid_sts_sus, tmp_su); --TOCONSIDER: should this insert to free_melee_sus or free_hybrid_sts_sus?

                    --TOCONSIDER: since this comes after the fwm if statement, some melee_with_ammo will instead be considered fwm. I think that's desirable, but I'm not sure.
                    --      Should all such be considered melee? Or should they be split like this?

                    --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to melee_with_ammo SPECIAL GROUP");

                elseif aca_unit_data:is_unit_type_hybrid(unit_type)
                        and not self:_prev_range_target_if_still_valid(tmp_unit, proximity_cache) then

                    table.insert(free_hybrid_sts_sus, tmp_su);
                    --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to HYBRID SUS");

                else
                    --note that hybrid units intentionally also fall to this else statement if their prev_ranged_target is still valid
                    --that allows them to skip initial melee assignment if needed for the sake of keeping things consistent
                    --TOCONSIDER: is ^ this actually desirable? Or do I want to allow hybrid reassignment to melee, since melee is generally what we want to prioritize?
                    table.insert(free_ranged_sus, tmp_su);
                    --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to RANGED sus");
                end;
            elseif not tmp_unit:has_attribute("melee_disabled")
                    and not (should_forbid_firing and has_ammo and tmp_unit:can_use_behaviour("abandon_artillery_engines")) then --T286: artillery halted above
                table.insert(free_melee_sus, tmp_su);
                --self:debug("added "..tostring(tmp_unit:type()).." "..tostring(tmp_unit:unique_ui_id()).." to MELEE sus");
            else
                --the unit was supposed to be treated as melee but had melee_disabled, so don't add it to any of these tables (this should be rare)
            end;
        end;
    end;

    for i = 1, #free_fwm_sus do
        local tmp_su = free_fwm_sus[i];
        if not prev_ranged_target_table[tmp_su.unit:unique_ui_id()] then --else it would stop shooting: that order is not given twice
            tmp_su.uc:melee(true);
            tmp_su.uc:release_control();
        end;
    end;

end;


--returns a new table of unit objects, all of which should be currently valid targets
---@return battle_unit[]
function aca_chasing:get_enemy_force()

    local enemy_unit_table = {};

    local enemy_alliance = bm:get_non_player_alliance();
    local enemy_armies = enemy_alliance:armies();
    for army_num = 1, enemy_armies:count() do
        local cur_army = enemy_armies:item(army_num);
        local units_in_army = cur_army:units();
        for unit_num = 1, units_in_army:count() do
            local cur_unit = units_in_army:item(unit_num);

            --TOCONSIDER: account for visibility? But try to do it in a way that minimizes target switching as units move in and out of trees
            --      low priority for now, because it wasn't a feature of the original

            if cur_unit:is_valid_target() then
                table.insert(enemy_unit_table, cur_unit);
            end;
        end;
    end;

    return enemy_unit_table;
end;


--TOCONSIDER: instead of using ground_friendlies for prox, should I use all_friendlies (both flying and ground?)
---@return battle_unit[] flying_friendlies
---@return battle_unit[] ground_friendlies
function aca_chasing:get_friendlies_to_avoid_shooting()
    local flying_friendlies = {};
    local ground_friendlies = {};

    local function _fill_avoid_tables(u, player_army, unit_index)
        if u:number_of_men_alive() > 0 and u:is_deployed() then

            if u:is_currently_flying() then
                table.insert(flying_friendlies, u);
            else
                table.insert(ground_friendlies, u);
            end;
        end;
    end;

    --TOCONSIDER: future option that depends on faction alignment?
    if config.allies_are_expendable then
        aca_util.for_each_unit_in_player_army(
            _fill_avoid_tables
        );
    else --allies are not expendable, so loop through the alliance, not just the player army
        aca_util.for_each_unit_in_alliance(
            bm:get_player_alliance(),
            _fill_avoid_tables
        );
    end;

    return flying_friendlies, ground_friendlies;
end;


---@param friend_unit battle_unit
---@param target_unit battle_unit
---@param dist number
---@param also_consider_ranged_attack? boolean
---@param skip_speed_check? boolean
---@return boolean
function aca_chasing:is_good_to_chase(friend_unit, target_unit, dist, also_consider_ranged_attack, skip_speed_check)

    local fly_check = true;
    if not also_consider_ranged_attack then
        fly_check = aca_util.unit_can_target(friend_unit, target_unit, false, friend_unit:can_fly(), target_unit:can_fly());
        fly_check = fly_check or (dist < 12.0 and not target_unit:is_currently_flying())
    end;

    local speed_check = skip_speed_check or friend_unit:fast_speed() > 1.15 * target_unit:fast_speed() or dist < 4.0; --TOCONSIDER: incorporate edge-of-board estimates?
    local dist_check = dist < 80*(friend_unit:fast_speed() - target_unit:fast_speed()); --this is to discourage a slow friend prioritizing an enemy far away on the first pass

    return fly_check and speed_check and dist_check;
end;


function aca_chasing:is_meh_to_chase(friend_unit, target_unit, dist, also_consider_ranged_attack, skip_speed_check)

    local fly_check = also_consider_ranged_attack or aca_util.unit_can_target(friend_unit, target_unit, false, friend_unit:can_fly(), target_unit:is_currently_flying());
    local speed_check = skip_speed_check or (1.08 * friend_unit:fast_speed() >= target_unit:fast_speed() or dist < 8.0
                                             or aca_util.bearing_change_needed(target_unit, friend_unit:position()) < 30.0);
                        
    return fly_check and speed_check;
end;


---@param be_picky boolean
---@param target_unit battle_unit
---@vararg battle_unit[] one or more lists to look through
---@return integer closest_index -1 if no available friendly units found
---@return script_unit[]|nil list_to_pull_from list that the charger was chosen from (nil if closest_index < 0)
function aca_chasing:index_of_best_melee_charger(be_picky, target_unit, ...)

    local filter_func = self.is_good_to_chase;
    if not be_picky then
        filter_func = self.is_meh_to_chase;
    end;

    local best_index = -1;
    local list_to_pull_from = nil;

    local lowest_score = aca_util.BIG_NUMBER;

    for t_i, list_to_check in ipairs(arg) do
        if list_to_check ~= nil then

            for i = 1, #list_to_check do
                local friend_unit = list_to_check[i].unit;
                local score, dist = self:_score_target_to_charge(friend_unit, target_unit, true);
                if score < lowest_score and filter_func(self, friend_unit, target_unit, dist, false, false) then
                    best_index = i;
                    lowest_score = score;
                    list_to_pull_from = list_to_check;
                end;
            end;

        end;
    end;

    ---@diagnostic disable-next-line: return-type-mismatch
    return best_index, list_to_pull_from;
end;


function aca_chasing:index_of_best_any_charger(su_list, target_unit, skip_speed_check)

    local best_index = -537;

    local closest_dist = aca_util.BIG_NUMBER; --I think we don't want to use score in place of dist here, since ranged units could be switching to melee
    for i = 1, #su_list do
        local friend_unit = su_list[i].unit;
        local dist = target_unit:position():distance_xz(friend_unit:position());
        if dist < closest_dist and self:is_meh_to_chase(friend_unit, target_unit, dist, false, skip_speed_check) then
            best_index = i;
            closest_dist = dist;
        end;
    end;

    return best_index;
end;


---@param free_melee_sus script_unit[]
---@param free_fwm_sus script_unit[]
---@param enemyforce battle_unit[]
---@return battle_unit[] matched_enemies
---@return battle_unit[] unmatched_enemy_fliers
---@return battle_unit[] unmatched_enemy_ground
function aca_chasing:_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce)

    --TOCONSIDER: We ideally might not want free_fwmMelee_sus to count as melee automatically? We might just want them to count as melee *before* all other fwm

    local num_acting_melee = #free_melee_sus + #free_fwmMelee_sus + #free_hybrid_sts_sus;

    --have some fwm units chase as though they were melee if there are proportionally few melee units in the army
    --The idea was to prevent unexpected behavior of fwm ignoring nearby enemies due to prox and instead going for distant enemies
    --(you can test to see if this would still happen by forcing num_fwm_to_assign = 0)
    local num_fwm_to_assign = 0;
    if #free_fwm_sus > 0 then

        local num_in_player_army = bm:alliances():item(bm:local_alliance()):armies():item(bm:local_army()):units():count();

        --ensure a proportion of melee-acting units in the entire army
        local a_min = math.ceil(0.375*num_in_player_army) - num_acting_melee;

        --also ensure a proportion of melee-acting units to fwm units
        local m_min = #free_fwm_sus - math.ceil(0.625 * num_acting_melee);

        num_fwm_to_assign = math.max(a_min, m_min); --use the largest min to ensure that both are respected

        --finally, be sure not to try to assign more fwms than exist in the list
        if num_fwm_to_assign >= #free_fwm_sus then
            num_fwm_to_assign = #free_fwm_sus;
        end;
    end;

    --determine whether there are more enemies or more melee-acting friends
    --loop through the smaller set, since that will better accomodate multiple assignments
    if #enemyforce <= num_acting_melee + num_fwm_to_assign then
        return self:__loop_enemies_to_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce, num_fwm_to_assign);
    else
        return self:__loop_friends_to_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce, num_fwm_to_assign);
    end;

end;

--meant to be called by _assign_melee
function aca_chasing:__loop_friends_to_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce, num_fwm_to_assign)

    --we want to remove from a copy of enemyforce in this function, since enemyforce is not supposed to change
    local copy_of_eforce = aca_util.shallow_copy_simple_table(enemyforce);

    local matched_enemies, unmatched_enemy_fliers, unmatched_enemy_ground = {}, {}, {};

    --assign our slowest units first in this case, since we're able to be more picky about our targets
    aca_util.sort_sus_slowest_first(free_melee_sus);
    aca_util.sort_sus_slowest_first(free_fwmMelee_sus);
    aca_util.sort_sus_slowest_first(free_hybrid_sts_sus);

    local friend_tables_to_loop = {free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus};

    for t_i, friend_table_to_use in ipairs(friend_tables_to_loop) do

        local num_new_matches = 0; --for purposes of removing units from the current friend_table_to_use
        
        for friend_i = 1, #friend_table_to_use do

            local friend_su = friend_table_to_use[friend_i];
            local friend_unit = friend_su.unit;
            local match_made_this_iteration = false;

            --we can't break when finished, because we still need to shift items if not match_made_this_iteration
            --so just skip the first part if finished_matching_this_table
            local finished_matching_this_table = friend_table_to_use == free_fwm_sus and num_new_matches >= num_fwm_to_assign;

            if not finished_matching_this_table then
            
                local lowest_score = aca_util.BIG_NUMBER;
                local chosen_target = nil;
                local chosen_enemy_i = -537;

                for enemy_i = 1, #copy_of_eforce do

                    local enemy_unit = copy_of_eforce[enemy_i];
                    local score, dist = self:_score_target_to_charge(friend_unit, enemy_unit, true);

                    if score < lowest_score and self:is_good_to_chase(friend_unit, enemy_unit, dist, false, false) then

                        lowest_score = score;
                        chosen_target = enemy_unit;
                        chosen_enemy_i = enemy_i;
                    end;
                end;

                if chosen_target then
                    --self:debug("__loop_friends_to_assign_melee, ordering attack for "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                    --self:debug("                                assigned to "..tostring(chosen_target:type()).." - "..tostring(chosen_target:unique_ui_id()));
                    --self:debug("  --  ");

                    local use_explicit_melee_flag = (friend_table_to_use == free_hybrid_sts_sus or friend_table_to_use == free_fwmMelee_sus);
                    self:_order_unit_to_attack(friend_su, chosen_target, false, use_explicit_melee_flag);

                    table.insert(matched_enemies, chosen_target);
                    table.remove(copy_of_eforce, chosen_enemy_i);

                    match_made_this_iteration = true;
                    --remove current friend from list
                    --but be careful about how, because we're iterating over the unmatched list
                    friend_table_to_use[friend_i] = nil;
                    num_new_matches = num_new_matches + 1; --removed from friend_table_to_use
                end;
            end;

            if not match_made_this_iteration then --this is essentially the "else" for the above "if chosen_target"
            
                --self:debug("__loop_friends_to_assign_melee, NO MATCH for "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));

                --handle friends removed from the list, but keep this friend since it didn't match
                if num_new_matches > 0 then
                    friend_table_to_use[friend_i - num_new_matches] = friend_su;
                    friend_table_to_use[friend_i] = nil;
                end;

            end;

        end;
    end;

    for i = 1, #copy_of_eforce do
        local e = copy_of_eforce[i];
        if e:is_currently_flying() then
            table.insert(unmatched_enemy_fliers, e);
        else
            table.insert(unmatched_enemy_ground, e);
        end;
    end;

    return matched_enemies, unmatched_enemy_fliers, unmatched_enemy_ground;

end;


--note that this only assigns at most one melee unit per enemy, so it might not assign all available good matches
--meant to be called by _assign_melee
function aca_chasing:__loop_enemies_to_assign_melee(free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, free_fwm_sus, enemyforce, num_fwm_to_assign)

    local matched_enemies, unmatched_enemy_fliers, unmatched_enemy_ground = {}, {}, {};

    local fwm_table_or_nil = nil;
    if num_fwm_to_assign >= 1 then
        fwm_table_or_nil = free_fwm_sus;
    end;

    for i = 1, #enemyforce do
        local e = enemyforce[i];
        
        local index, list_to_pull_from = self:index_of_best_melee_charger(true, e, free_melee_sus, free_fwmMelee_sus, free_hybrid_sts_sus, fwm_table_or_nil);
        if list_to_pull_from then

            --self:debug("__loop_enemies_to_assign_melee "..tostring(list_to_pull_from[index].unit:type()).." - "..tostring(list_to_pull_from[index].unit:unique_ui_id()));
            --self:debug("                                assigned to "..tostring(e:type()).." - "..tostring(e:unique_ui_id()));
            --self:debug("  --  ");
            local use_explicit_melee_flag = (list_to_pull_from == free_hybrid_sts_sus or list_to_pull_from == free_fwmMelee_sus);
            self:_order_unit_to_attack(list_to_pull_from[index], e, false, use_explicit_melee_flag);

            table.remove(list_to_pull_from, index);
            table.insert(matched_enemies, e);

            if list_to_pull_from == free_fwm_sus then
                num_fwm_to_assign = num_fwm_to_assign - 1;

                if num_fwm_to_assign < 1 then
                    fwm_table_or_nil = nil;
                end;
            end;

        else

            if e:is_currently_flying() then
                table.insert(unmatched_enemy_fliers, e);
            else
                table.insert(unmatched_enemy_ground, e);
            end;

        end;
    end;

    return matched_enemies, unmatched_enemy_fliers, unmatched_enemy_ground;

end;


--low score is better
function aca_chasing:_score_target_to_charge(friend_unit, enemy_unit, deprioritize_air_to_ground)
    local dist = friend_unit:position():distance_xz(enemy_unit:position());
    local score = dist;

    --TOCONSIDER: attempt to forecast slightly into the future? We'd have to check bearing, also. Ideally, terrain would also be considered
    --score = score + enemy_unit:fast_speed() - friend_unit:fast_speed();

    if deprioritize_air_to_ground and friend_unit:can_fly() and not enemy_unit:is_currently_flying() then
        score = score + 20 + 2*(friend_unit:fast_speed() + enemy_unit:fast_speed());
    end;

    --slightly favor keeping a consistent target across time
    --this is mostly arbitrary, but the basic idea is to reduce target switching,
    --both to avoid momentum changes and also because I imagine it would be difficult for squad captains to chaotically keep redirecting their troops
    if enemy_unit == friend_unit:current_target() then
        score = score - 0.75*friend_unit:fast_speed() - 2;
    end;

    return score, dist;
end;


--Assign up to one more free melee unit to already matched enemies if the assignment is_good_to_chase
--TOCONSIDER: this technically only needs for specific enemies if __loop_enemies_to_assign_melee was called
--            it shouldn't be a problem to run it for all enemies, but it's rechecking things it doesn't need to
function aca_chasing:_assign_melee_and_hybrid_second_pass(free_melee_sus, free_hybrid_sts_sus, matched_enemies)

    --we want to remove from a copy of enemyforce in this function so it doesn't change the matched_enemies table
    local copy_of_matched_enemies = aca_util.shallow_copy_simple_table(matched_enemies);

    --assign our slowest units first in this case, since we're able to be more picky about our targets
    aca_util.sort_sus_slowest_first(free_melee_sus);
    aca_util.sort_sus_slowest_first(free_hybrid_sts_sus);

    local friend_tables_to_loop = {free_melee_sus, free_hybrid_sts_sus};

    for t_i, friend_table_to_use in ipairs(friend_tables_to_loop) do

        local num_new_matches = 0; --for purposes of removing units from the current friend_table_to_use
        
        for friend_i = 1, #friend_table_to_use do

            local friend_su = friend_table_to_use[friend_i];
            local friend_unit = friend_su.unit;
            
            local lowest_score = aca_util.BIG_NUMBER;
            local chosen_target = nil;
            local chosen_enemy_i = -537;

            for enemy_i = 1, #copy_of_matched_enemies do

                local enemy_unit = copy_of_matched_enemies[enemy_i];
                local score, dist = self:_score_target_to_charge(friend_unit, enemy_unit, true);

                if score < lowest_score and self:is_good_to_chase(friend_unit, enemy_unit, dist, false, false) then

                    lowest_score = score;
                    chosen_target = enemy_unit;
                    chosen_enemy_i = enemy_i;
                end;
            end;

            if chosen_target then
                --self:debug("_assign_melee_and_hybrid_second_pass, ordering attack for "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                --self:debug("                                assigned to "..tostring(chosen_target:type()).." - "..tostring(chosen_target:unique_ui_id()));
                --self:debug("  --  ");

                local use_explicit_melee_flag = friend_table_to_use == free_hybrid_sts_sus;
                self:_order_unit_to_attack(friend_su, chosen_target, false, use_explicit_melee_flag);

                table.remove(copy_of_matched_enemies, chosen_enemy_i);

                --remove current friend from list
                --but be careful about how, because we're iterating over the unmatched list
                friend_table_to_use[friend_i] = nil;
                num_new_matches = num_new_matches + 1; --removed from friend_table_to_use
            else

                --handle friends removed from the list, but keep this friend since it didn't match
                if num_new_matches > 0 then
                    friend_table_to_use[friend_i - num_new_matches] = friend_su;
                    friend_table_to_use[friend_i] = nil;
                end;

            end;

        end;
    end;
end;

--this function is called at least twice with different enemies_to_use tables (fliers and ground)
function aca_chasing:_assign_melee_and_hybrid_third_pass(free_melee_sus, free_hybrid_sts_sus, enemies_to_use, matched_enemies)

    if #free_melee_sus + #free_hybrid_sts_sus > 0 then --if instead of while; no needed loop, because unmatched -> matched only happens once

        local num_new_matches = 0; --for the current list for purposes of removal
        local n = #enemies_to_use;

        for i = 1, n do

            local enemy_unit = enemies_to_use[i];
            
            local index, list_to_pull_from = self:index_of_best_melee_charger(false, enemy_unit, free_melee_sus, free_hybrid_sts_sus);

            if list_to_pull_from then

                local friend_su = list_to_pull_from[index];
                --self:debug("_assign_melee_and_hybrid_third_pass "..tostring(friend_su.unit:type())..tostring(friend_su.unit:unique_ui_id()));

                local use_explicit_melee_flag = (list_to_pull_from == free_hybrid_sts_sus);
                self:_order_unit_to_attack(friend_su, enemy_unit, false, use_explicit_melee_flag);

                table.remove(list_to_pull_from, index);
                --move enemy from the unmatched list to the matched list
                --but be careful because we're iterating
                enemies_to_use[i] = nil;
                num_new_matches = num_new_matches + 1;
                table.insert(matched_enemies, enemy_unit);

            else
                if num_new_matches > 0 then
                    enemies_to_use[i - num_new_matches] = enemies_to_use[i];
                    enemies_to_use[i] = nil;
                end;
            end;
        end;
    end;
end;

---this is intended to be called last, so it doesn't maintain any lists (all are destroyed by processing)
function aca_chasing:_assign_any_remaining(free_leftover_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies)
    self:_assign_any_remaining_to_unmatched(free_leftover_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies);
    self:_assign_any_remaining_to_matched(free_leftover_sus, matched_enemies);

    --in case any ranged are still unassigned, halt them just in case
    for i = 1, #free_leftover_sus do
        self:_halt_su(free_leftover_sus[i]);
    end;
end;

function aca_chasing:_assign_any_remaining_to_unmatched(free_leftover_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_enemies)

    local enemy_tables_to_loop = {unmatched_enemy_fliers, unmatched_enemy_ground};

    for t_i, enemies_to_use in ipairs(enemy_tables_to_loop) do

        if #free_leftover_sus == 0 then
            break;
        end;

        local num_new_matches = 0;
        
        for i = 1, #enemies_to_use do

            local enemy_unit = enemies_to_use[i];
            
            local index = self:index_of_best_any_charger(free_leftover_sus, enemy_unit, true);

            if index > 0 then

                local friend_su = free_leftover_sus[index];
                local friend_unit = friend_su.unit;

                local use_explicit_melee_flag = (friend_unit:ammo_left() > 0 or friend_unit:ammo_left() <= -1) and not friend_unit:has_attribute("mounted_fire_move");

                --self:debug("_assign_any_remaining_to_unmatched "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                --self:debug("  --  ");
                self:_order_unit_to_attack(friend_su, enemy_unit, false, use_explicit_melee_flag);

                table.remove(free_leftover_sus, index);
                table.insert(matched_enemies, enemy_unit);

                enemies_to_use[i] = nil;
                num_new_matches = num_new_matches + 1;

            else
                if num_new_matches > 0 then
                    enemies_to_use[i - num_new_matches] = enemies_to_use[i];
                    enemies_to_use[i] = nil;
                end;
            end;
        end;
    end;

end;

function aca_chasing:_assign_any_remaining_to_matched(free_leftover_sus, matched_enemies)

    --loop through the smaller set, since that will better accomodate multiple assignments
    if #matched_enemies > #free_leftover_sus then
        self:__loop_friends_for_final_assignments(free_leftover_sus, matched_enemies);
    end;

    --regardless of whether or not we've already looped friends, check to see if we need to finish by looping enemies
    if #free_leftover_sus > 0 then
        self:__loop_enemies_for_final_assignments(free_leftover_sus, matched_enemies);
    end;
end;

--only assign up to one friend per matched enemy
--note that there could still be free_leftover_sus after this if assignments couldn't be made to to flying
function aca_chasing:__loop_friends_for_final_assignments(free_leftover_sus, matched_enemies)

    local num_new_matches = 0; --for purposes of removing units from the current friend_table_to_use

    local copy_of_matched_enemies = aca_util.shallow_copy_simple_table(matched_enemies);
    
    for friend_i = 1, #free_leftover_sus do

        local friend_su = free_leftover_sus[friend_i];
        local friend_unit = friend_su.unit;
        
        local lowest_score = aca_util.BIG_NUMBER;
        local chosen_target = nil;
        local chosen_enemy_i = -537;

        for enemy_i = 1, #copy_of_matched_enemies do

            local enemy_unit = copy_of_matched_enemies[enemy_i];
            local score, dist = self:_score_target_to_charge(friend_unit, enemy_unit, true);

            if score < lowest_score and self:is_good_to_chase(friend_unit, enemy_unit, dist, false, false) then

                lowest_score = score;
                chosen_target = enemy_unit;
                chosen_enemy_i = enemy_i;
            end;
        end;

        if chosen_target then
            --self:debug("__loop_friends_for_final_assignments, ordering attack for "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
            --self:debug("                                assigned to "..tostring(chosen_target:type()).." - "..tostring(chosen_target:unique_ui_id()));
            --self:debug("  --  ");

            local use_explicit_melee_flag = (friend_unit:ammo_left() > 0 or friend_unit:ammo_left() <= -1) and not friend_unit:has_attribute("mounted_fire_move");
            self:_order_unit_to_attack(friend_su, chosen_target, false, use_explicit_melee_flag);

            table.remove(copy_of_matched_enemies, chosen_enemy_i);

            --remove current friend from list
            free_leftover_sus[friend_i] = nil;
            num_new_matches = num_new_matches + 1;
        else

            if num_new_matches > 0 then
                free_leftover_sus[friend_i - num_new_matches] = friend_su;
                free_leftover_sus[friend_i] = nil;
            end;

        end;

    end;
end;

--note that this destroys some of the matched_enemies table (but that's ok if this is the last function that needs it)
function aca_chasing:__loop_enemies_for_final_assignments(free_leftover_sus, matched_enemies)
    
    while #free_leftover_sus > 0 do

        local num_removed = 0;   -- of this pass
        local any_assignment_was_made = false;

        for i = 1, #matched_enemies do
            
            local enemy_unit = matched_enemies[i];

            --TODO: implement surround based on chasers_counter > some specified max friendly chasers
            
            local index = self:index_of_best_any_charger(free_leftover_sus, enemy_unit, true);
            if index > 0 then

                local friend_su = free_leftover_sus[index];
                local friend_unit = friend_su.unit;
        
                local use_explicit_melee_flag = (friend_unit:ammo_left() > 0 or friend_unit:ammo_left() <= -1) and not friend_unit:has_attribute("mounted_fire_move");
        
                --self:debug("_assign_any_remaining "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                --self:debug("  --  ");
                self:_order_unit_to_attack(friend_su, enemy_unit, false, use_explicit_melee_flag);
        
                any_assignment_was_made = true;
                table.remove(free_leftover_sus, index);
                --keep these enemies for future loops (note that this is a different paradigm from the other loops)
                if num_removed > 0 then
                    matched_enemies[i - num_removed] = matched_enemies[i];
                    matched_enemies[i] = nil;
                end;
        
            else
                --remove these enemies, because nothing can match them from this point
                matched_enemies[i] = nil;
                num_removed = num_removed + 1;
            end;
            
        end;

        if not any_assignment_was_made then
            break;
        end;

    end;

end;


---@param friend_unit battle_unit
---@param target_unit battle_unit
---@param dist number
---@return boolean
function aca_chasing:is_good_to_fwm_charge(friend_unit, target_unit, dist, proximity_cache)
    return aca_util.unit_can_target(friend_unit, target_unit, false, friend_unit:can_fly(), target_unit:is_currently_flying())
            and (dist < 8.0 or (
                self.min_fwm_prox < self:get_prox(proximity_cache, target_unit, friend_unit)
                and (friend_unit:fast_speed() > 1.12 * target_unit:fast_speed())));
end;


function aca_chasing:is_meh_to_fwm_charge(friend_unit, target_unit, dist, proximity_cache)
    local fly_check = aca_util.unit_can_target(friend_unit, target_unit, false, friend_unit:can_fly(), target_unit:is_currently_flying());
    local speed_check_opt1 = friend_unit:fast_speed() >= 0.95 * target_unit:fast_speed()
                             and dist < friend_unit:missile_range() - 2*(target_unit:fast_speed() - friend_unit:fast_speed()); --TOCONSIDER: isn't this for tailing, not charging?
                        
    return (fly_check and speed_check_opt1) or self:is_meh_to_chase(friend_unit, target_unit, dist, false, false);
end;


---@param su_list script_unit[]
---@param target_unit battle_unit
---@param proximity_cache table<integer, table>
---@param be_picky boolean
---@return integer closest_index -1 if no available friendly units found
function aca_chasing:index_of_best_fwm_charger(su_list, target_unit, proximity_cache, be_picky)

    local filter_func = self.is_good_to_fwm_charge;
    if not be_picky then
        filter_func = self.is_meh_to_fwm_charge;
    end;

    local best_index = -1;
    local lowest_score = aca_util.BIG_NUMBER;
    for i = 1, #su_list do
        local friend_unit = su_list[i].unit;
        local score, dist = self:_score_target_to_charge(friend_unit, target_unit, true);
        if score < lowest_score and filter_func(self, friend_unit, target_unit, dist, proximity_cache) then
            best_index = i;
            lowest_score = score;
        end;
    end;

    return best_index;
end;


--this function is called at least twice with different enemies_to_use tables (fliers and ground)
function aca_chasing:_assign_fwm_chargers_to_unmatched(be_picky, free_fwm_sus, enemies_to_use, matched_enemies, proximity_cache)

    if #free_fwm_sus > 0 then --if-statement instead of while; no loop needed, because unmatched -> matched only happens once

        local num_new_matches = 0; --for the current list for purposes of removal
        local n = #enemies_to_use;

        for i = 1, n do

            local enemy_unit = enemies_to_use[i];
            
            local index = self:index_of_best_fwm_charger(free_fwm_sus, enemy_unit, proximity_cache, be_picky);

            if index > 0 then

                --self:debug("in _assign_fwm_chargers_to_unmatched, enemy_unit:is_currently_flying() = "..tostring(enemy_unit:is_currently_flying()));
                --self:debug("_assign_fwm_chargers_to_unmatched, ordering attack for "..tostring(free_fwm_sus[index].unit:type()).." - "..tostring(free_fwm_sus[index].unit:unique_ui_id()));
                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                --self:debug("  --  ");
                self:_order_unit_to_attack(free_fwm_sus[index], enemy_unit, false, false);

                table.remove(free_fwm_sus, index);
                --move enemy from the unmatched list to the matched list
                --but be careful because we're iterating
                enemies_to_use[i] = nil;
                num_new_matches = num_new_matches + 1;
                table.insert(matched_enemies, enemy_unit);

            else
                if num_new_matches > 0 then
                    enemies_to_use[i - num_new_matches] = enemies_to_use[i];
                    enemies_to_use[i] = nil;
                end;
            end;
        end;
    end;
end;


--the checks should include a prox check; if you get rid of it, you need to modify _assign_fwm_tailers for the few ground-to-air that receive a ranged attack order
function aca_chasing:is_good_to_tail(friend_unit, target_unit, dist, proximity_cache)
    return self.min_fwm_prox < self:get_prox(proximity_cache, target_unit, friend_unit)
            and ((dist < friend_unit:missile_range() - 2*(target_unit:fast_speed() - friend_unit:fast_speed()))
                 or (target_unit:is_currently_flying() and not friend_unit:can_fly() and self:is_good_to_chase(friend_unit, target_unit, dist - config.RANGE_FACTOR*friend_unit:missile_range(), true, false)));
                 --note that the fly check here is intentionally reversed, so don't replace it with aca_util.unit_can_target()

            --TOCONSIDER: delete this? This was the prev condition (before implementing the above distance check) to limit speed because these go into matched_under_fire_enemies, but it didn't handle ground-to-air that should have pursued
            --and (friend_unit:fast_speed() < 1.02*target_unit:fast_speed() or dist > self.min_fwm_prox + 3*friend_unit:fast_speed());
end;


---@param su_list script_unit[]
---@param target_unit battle_unit
---@param proximity_cache table<integer, table<string, any>>
---@return integer best_index
---@return number dist_of_best_tailer
function aca_chasing:index_of_best_fwm_tailer(su_list, target_unit, proximity_cache)

    local best_index = -1;
    local lowest_score = aca_util.BIG_NUMBER;
    local dist_of_best_tailer = aca_util.BIG_NUMBER;

    for i = 1, #su_list do
        local friend_unit = su_list[i].unit;
        local score, dist = self:_score_target_to_charge(friend_unit, target_unit, false);

        if score < lowest_score and self:is_good_to_tail(friend_unit, target_unit, dist, proximity_cache) then
            best_index = i;
            lowest_score = score;
            dist_of_best_tailer = dist;
        end;
    end;

    return best_index, dist_of_best_tailer;
end;


--assigns to unmatched enemies only
function aca_chasing:_assign_fwm_tailers(free_fwm_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, proximity_cache)

    local skip_whole_t = {}; --T286: outside the loop, a list with no match now has none later (the free units only get fewer)
    while #free_fwm_sus > 0 do

        local assignment_was_made_any_table = false;

        --note that this only loops over matched_under_fire_enemies one additional time. ?To test: I think we don't want too many fwm assigned to the same target lest they get in each other's way
        local enemy_tables_to_loop = {unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies}; --TOCONSIDER: should matched_under_fire_enemies be here at all? should be here multiple times?

        for t_i, enemies_to_use in ipairs(enemy_tables_to_loop) do

            if #free_fwm_sus == 0 then
                break;
            end;

            if not skip_whole_t[t_i] then

                local assignment_was_made = false;
                local num_new_matches = 0; --for the current list for purposes of removal
                local n = #enemies_to_use;

                for i = 1, n do

                    local enemy_unit = enemies_to_use[i];
                    local index, dist = self:index_of_best_fwm_tailer(free_fwm_sus, enemy_unit, proximity_cache);

                    if index > 0 then

                        local friend_su = free_fwm_sus[index];
                        local friend_unit = friend_su.unit;

                        if not aca_util.unit_can_target(friend_unit, enemy_unit, false, friend_unit:can_fly(), enemy_unit:can_fly()) then

                            --can't reliably melee attack due to flying, so just goto the ground location
                            --but don't approach too closely. For ground-to-air, you otherwise might be firing straight up. For others, you might become a casualty to friendly fire, since these go into matched_under_fire_enemies

                            if dist > 60 and dist > self.min_fwm_prox then

                                --self:debug("assign_fwm_tailers GOTO "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                                --self:debug("  --  ");

                                self:_order_unit_goto(friend_su, enemy_unit, enemy_unit:position()); --don't go *all* the way to the location. Stay a bit back to fire
                                                                                         --only modify the dist to something that is < the current distance. Otherwise just stay put
                            else

                                --self:debug("assign_fwm_tailers GROUND-TO-AIR ranged override "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                                --self:debug("  --  ");

                                --Order a ranged attack instead
                                --assumes that index_of_best_fwm_charger already did a prox check
                                self:_order_unit_to_attack(friend_su, enemy_unit, true, true);
                            end;
                        else
                            --self:debug("assign_fwm_tailers attack_unit "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                            --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                            --self:debug("  --  ");
                            self:_order_unit_to_attack(friend_su, enemy_unit, false, false);
                        end;

                        assignment_was_made = true;
                        table.remove(free_fwm_sus, index);

                        if enemies_to_use ~= matched_under_fire_enemies then
                            --move enemy from the unmatched list to the under fire list
                            --but be careful about how, because we're iterating over the unmatched list
                            enemies_to_use[i] = nil;
                            num_new_matches = num_new_matches + 1;
                            table.insert(matched_under_fire_enemies, enemy_unit);
                        end;

                    elseif enemies_to_use ~= matched_under_fire_enemies and num_new_matches > 0 then

                        enemies_to_use[i - num_new_matches] = enemies_to_use[i];
                        enemies_to_use[i] = nil;

                    end;
                end;

                if assignment_was_made then
                    assignment_was_made_any_table = true;
                else
                    skip_whole_t[t_i] = true;
                end;
            end;
        end;

        if not assignment_was_made_any_table then
            break;
        end;
    end;

end;


function aca_chasing:best_fwm_ranged_target(friend_unit, proximity_cache, matched_under_fire_enemies)

    local best_target = nil;
    local closest_dist = aca_util.BIG_NUMBER; --use dist instead of score, I think, because it's easier to switch ranged targets

    for e_i = 1, #matched_under_fire_enemies do
        local e = matched_under_fire_enemies[e_i];
        local e_pos = e:position();
        local dist = friend_unit:position():distance_xz(e_pos);

        if dist < closest_dist and self:is_good_to_shoot_at(friend_unit, e, dist, proximity_cache, 1, 1, 0) then
            best_target = e;
            closest_dist = dist;
        end;

    end;

    return best_target;
end;


--see also _assign_fwm_tailers, which can have them act as range if it is ground-to-air and they are too close to keep moving forward
function aca_chasing:_assign_fwm_acting_as_ranged(free_fwm_sus, matched_under_fire_enemies, proximity_cache)

    --TOCONSIDER: As an enhancement, some of these might be able to tail up to a reasonable distance (but still avoiding getting too close in danger of friendly fire),
    --but then how to ensure these fwm choose the correct target?
    --Given that a motivating goal is reducing friendly fire, I have them just attack with ranged instead of trying to tail
    
    for i = #free_fwm_sus, 1, -1 do   --from the end: units leave the list on the way

        local friend_su = free_fwm_sus[i];
        local friend_unit = friend_su.unit;

        if friend_unit:missile_range() > 25 then --just so that we don't try to get too close for friendly fire

            local chosen_target = self:best_fwm_ranged_target(friend_unit, proximity_cache, matched_under_fire_enemies);

            if chosen_target then
                --self:debug("_assign_fwm_acting_as_ranged "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                --self:debug("                                assigned to "..tostring(chosen_target:type()).." - "..tostring(chosen_target:unique_ui_id()));
                --self:debug("  --  ");
                self:_order_unit_to_attack(friend_su, chosen_target, true, true);

                table.remove(free_fwm_sus, i);
                --the enemy is already in matched_under_fire_enemies, so no need to move it
                --  this fact allows us to avoid used_i_table
            end;
        end;
    end;

end;


---uses a calculated effective distance rather than the actual distance
---flying units only consider other flying units
---@param enemy_unit nil|battle_unit
---@param flying_friendlies battle_unit[] the flying friendlies you want to consider. See also :get_friendlies_to_avoid_shooting()
---@param ground_friendlies battle_unit[] the ground friendlies you want to consider. See also :get_friendlies_to_avoid_shooting()
---@return table prox_group .dist_1 .id_1 .dist_2
function aca_chasing:calc_friendly_proximity_for(enemy_unit, flying_friendlies, ground_friendlies)

    local prox_group = {};
    local d1 = aca_util.BIG_NUMBER;
    local d2 = aca_util.BIG_NUMBER;
    local id1 = nil;

    if enemy_unit then
        local friendlies_to_consider = ground_friendlies;
        if enemy_unit:is_currently_flying() then
            friendlies_to_consider = flying_friendlies;
        end;

        if friendlies_to_consider then

            for i = 1, #friendlies_to_consider do
                local f = friendlies_to_consider[i];
                local dist = f:position():distance_xz(enemy_unit:position()) - 0.5*math.max(f:fast_speed(), enemy_unit:fast_speed());
                --local dist = f:unit_distance(enemy_unit) - 0.5*math.max(f:fast_speed(), enemy_unit:fast_speed()); --TOCONSIDER: can I improve this? It's not ideal.

                --since ranged units might compare prox values adjusted yet again, it's safest to make sure they are >= 0
                if dist < 0 then
                    dist = 0;
                end

                if dist < d1 then
                    d2 = d1;
                    id1 = f:unique_ui_id();
                    d1 = dist;
                elseif dist < d2 then
                    d2 = dist;
                end;
            end;

        end;
    end;

    local prox_group = {
        dist_1 = d1;
        id_1 = id1;
        dist_2 = d2;
    }

    return prox_group;
end;


function aca_chasing:get_prox(proximity_cache, target_u, friend_unit_to_ignore)
    
    local prox;
    local prox_group = proximity_cache[target_u:unique_ui_id()];
    if friend_unit_to_ignore:unique_ui_id() == prox_group.id_1 then
        prox = prox_group.dist_2;
    else
        prox = prox_group.dist_1;
    end;

    return prox;
end;


---@param friend_unit battle_unit
---@param target_u battle_unit
---@param equiv_dist number
---@param proximity_cache table<integer, table<string, any>>
---@param range_factor_to_use number for fwm units, use 1. Otherwise, use config.RANGE_FACTOR
---@param prox_factor number
---@param prox_addend number
function aca_chasing:is_good_to_shoot_at(friend_unit, target_u, equiv_dist, proximity_cache, range_factor_to_use, prox_factor, prox_addend)
    return (prox_factor*(self.min_ranged_prox + prox_addend) < self:get_prox(proximity_cache, target_u, friend_unit)) and equiv_dist < (range_factor_to_use * friend_unit:missile_range());
end;


---@param friend_unit battle_unit
---@param proximity_cache table<integer, table<string, any>>
---@param unmatched_enemy_fliers battle_unit[]
---@param unmatched_enemy_ground battle_unit[]
---@param matched_under_fire_enemies battle_unit[]
---@param matched_enemies battle_unit[]
---@return nil|battle_unit best_target
---@return nil|battle_unit[] origin_list list that best_target came from
---@return nil|integer origin_index index of best_target within origin_list
function aca_chasing:best_ranged_target(friend_unit, proximity_cache, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies)

    --TOCONSIDER: perhaps sort not by equiv distance from the ranged unit, but instead by reverse prox? That way, it leaves nearby units for others to grab
    --      if so, consider not breaking for matched_under_fire_enemies, since focus fire might be acceptable in that case?

    local best_target = nil;
    local origin_list = nil;
    local origin_index = nil;
    local closest_dist = aca_util.BIG_NUMBER;

    local prox_factor = 2;
    local prox_addend = 5;

    for pass = 1, 2 do

        if pass == 2 then
            if best_target then
                break;
            else
                prox_factor = 1;
                prox_addend = 0;
            end;
        end;

        for _, cur_enemy_list in ipairs({unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies}) do

            --TOCONSIDER: do I really want to exclude matched_under_fire_enemies? It discourages focus fire, but it increases coverage
            if best_target and (cur_enemy_list == matched_enemies or cur_enemy_list == matched_under_fire_enemies) then
                break; --don't search matched enemies if there was an acceptable unmatched enemy
            end;

            for e_i = 1, #cur_enemy_list do
                local e = cur_enemy_list[e_i];
                local e_pos = e:position();
                local equiv_dist = friend_unit:position():distance_xz(e_pos);
                local bearing_change = aca_util.bearing_change_needed(friend_unit, e_pos);
                if bearing_change > 30 then
                    equiv_dist = 0.02*bearing_change + equiv_dist + 2; --extra time to wheel
                end;

                if equiv_dist < closest_dist and self:is_good_to_shoot_at(friend_unit, e, equiv_dist, proximity_cache, config.RANGE_FACTOR, prox_factor, prox_addend) then
                    best_target = e;
                    closest_dist = equiv_dist;
                    origin_list = cur_enemy_list;
                    origin_index = e_i;
                end;

            end;

        end;
    end;

    return best_target, origin_list, origin_index;
end;

--don't keep spamming the same attack order, especially for ranged units that might keep wheeling to face instead of firing
function aca_chasing:_order_unit_to_attack(friend_su, target_unit, use_range, explicit_melee_flag)
    
    local uc = friend_su.uc;
    local friend_unit = friend_su.unit;
    local friend_ui_id = friend_unit:unique_ui_id();

    --self:increment_chasers_count(target_unit:unique_ui_id());

    if use_range then

        local prev_ranged_target = prev_ranged_target_table[friend_ui_id];

        if not (prev_ranged_target and prev_ranged_target == target_unit) or friend_unit:is_idle() then

            --explicit_melee_flag is assumed
            uc:melee(false);
            uc:attack_unit(target_unit, true, true); --TODO: should the second parameter be true or false for a ranged attack? (for use primary attack)
            uc:release_control();
            prev_ranged_target_table[friend_ui_id] = target_unit;
            prev_melee_target_table[friend_ui_id] = nil;
            prev_halted_table[friend_ui_id] = nil;
        end;

    else

        local prev_melee_target = prev_melee_target_table[friend_ui_id];

        if not (prev_melee_target and prev_melee_target == target_unit) or friend_unit:is_idle() then --TOCONSIDER: Do I need to check is_idle it over time?

            if explicit_melee_flag or prev_ranged_target_table[friend_ui_id] then
                uc:melee(true);
            end;
            uc:attack_unit(target_unit, true, true);
            uc:release_control();
            prev_ranged_target_table[friend_ui_id] = nil;
            prev_melee_target_table[friend_ui_id] = target_unit;
            prev_halted_table[friend_ui_id] = nil;
        end;

    end;
end;


function aca_chasing:_order_unit_goto(friend_su, target_unit, pos)
    local friend_ui_id = friend_su.unit:unique_ui_id();
    local uc = friend_su.uc;

    --self:increment_chasers_count(target_unit:unique_ui_id());

    uc:goto_location(v_to_ground(pos), true);
    uc:release_control();
    prev_ranged_target_table[friend_ui_id] = nil;
    prev_melee_target_table[friend_ui_id] = nil;
    prev_halted_table[friend_ui_id] = nil;
end;


---@param su script_unit
function aca_chasing:_halt_su(friend_su)
    
    local friend_ui_id = friend_su.unit:unique_ui_id();

    if not prev_halted_table[friend_ui_id] then
        --self:debug("halting "..tostring(friend_su.unit:type()).." - "..tostring(friend_su.unit:unique_ui_id()));
        local uc = friend_su.uc;
        uc:halt();
        uc:release_control();
        prev_ranged_target_table[friend_ui_id] = nil;
        prev_melee_target_table[friend_ui_id] = nil;
        prev_halted_table[friend_ui_id] = friend_ui_id;
    end;
end;


function aca_chasing:_assign_ranged_initial(free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache)

    local num_new_matches = 0;
    local used_i_table = {};
    used_i_table[unmatched_enemy_fliers] = {}; --a dict, so that each index only appears once
    used_i_table[unmatched_enemy_ground] = {};

    local n = #free_ranged_sus;
    for i = 1, n do
        
        local friend_su = free_ranged_sus[i];
        local friend_unit = friend_su.unit;

        local chosen_target, origin_list, origin_index = self:best_ranged_target(friend_unit, proximity_cache, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies);

        if chosen_target then

            --self:debug("_assign_ranged_initial "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
            --self:debug("                                assigned to "..tostring(chosen_target:type()).." - "..tostring(chosen_target:unique_ui_id()));
            --self:debug("  --  ");

            self:_order_unit_to_attack(friend_su, chosen_target, true, true);

            free_ranged_sus[i] = nil;
            num_new_matches = num_new_matches + 1;

            if (origin_list == unmatched_enemy_fliers) or (origin_list == unmatched_enemy_ground) then
                table.insert(matched_under_fire_enemies, chosen_target);
                table.insert(used_i_table[origin_list], origin_index); --I could call table.remove instead, but this should be more efficient for worst-cases
            end;

        else
            if num_new_matches > 0 then
                free_ranged_sus[i - num_new_matches] = free_ranged_sus[i];
                free_ranged_sus[i] = nil;
            end;
        end;
    end;

    if num_new_matches > 0 then
        self:_clean_used_i(used_i_table);
    end;

end;


--remove used_i from the unmatched lists
---@param used_i_table table<table, table>
function aca_chasing:_clean_used_i(used_i_table)
    
    for unmatched_t, used_t in next, used_i_table do

        local n = #unmatched_t; --get size before creating nil gaps

        for k, v in next, used_t do
            unmatched_t[v] = nil; --order of k,v is unspecified, so nil for now and sweep in the next loop
        end;

        --remove the nils from the previous loop
        local num_removed = 0;
        for i = 1, n do
            if unmatched_t[i] == nil then
                unmatched_t[i] = nil;
                num_removed = num_removed + 1;
            else
                if num_removed > 0 then
                    unmatched_t[i - num_removed] = unmatched_t[i];
                    unmatched_t[i] = nil;
                end;
            end;
        end;
    end;
end;

---@param friend_unit battle_unit
---@param target_u battle_unit
---@param dist number
---@param proximity_cache table<integer, table>
---@param prox_factor number scales (min_ranged_prox + prox_addend). 0 to skip the prox check, 1 for a normal prox check. >1 will to require more than the usual prox distance
---@param prox_addend number 0 for a normal prox check. --TOCONSIDER: ideally non-zero if the matched friendly is close, and be based on that unit's speed
---@return boolean
function aca_chasing:is_good_to_ranged_chase(friend_unit, target_u, dist, proximity_cache, prox_factor, prox_addend)

    return self:get_prox(proximity_cache, target_u, friend_unit) > prox_factor*(self.min_ranged_prox + prox_addend)
            and not friend_unit:can_use_behaviour("abandon_artillery_engines")
            and self:is_good_to_chase(friend_unit, target_u, dist - config.RANGE_FACTOR*friend_unit:missile_range(), true, false);
end;


function aca_chasing:is_meh_to_ranged_chase(friend_unit, target_u, dist, proximity_cache, prox_factor, prox_addend)

    return self:get_prox(proximity_cache, target_u, friend_unit) > prox_factor*(self.min_ranged_prox + prox_addend)
            and not friend_unit:can_use_behaviour("abandon_artillery_engines")
            and self:is_meh_to_chase(friend_unit, target_u, dist - config.RANGE_FACTOR*friend_unit:missile_range(), true, false)
            and dist > math.min(60, friend_unit:missile_range()); --don't get too close for ranged chase
end;


function aca_chasing:index_of_best_ranged_chaser(su_list, target_unit, proximity_cache, be_picky, prox_factor, prox_addend)

    local filter_func = self.is_good_to_ranged_chase;
    if not be_picky then
        filter_func = self.is_meh_to_ranged_chase;
    end;

    local best_index = -1;
    local closest_dist = aca_util.BIG_NUMBER;

    for i = 1, #su_list do

        local friend_unit = su_list[i].unit;
        
        local dist = target_unit:position():distance_xz(friend_unit:position());
        if dist < closest_dist and filter_func(self, friend_unit, target_unit, dist, proximity_cache, prox_factor, prox_addend) then
            best_index = i;
            closest_dist = dist;
        end;

    end;

    return best_index;

end;


function aca_chasing:_assign_ranged_second_pass_helper(free_ranged_sus, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache)

    --TOCONSIDER: We don't want to have too much switching, or ranged units won't be able to stick to a target

    -- picky unmatched with prox check (R/H)
    self:_assign_ranged_to_distant_unmatched(true, 1.1, free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);
    self:_assign_ranged_to_distant_unmatched(true, 1.1, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

    -- picky matched with BIG prox check (R/H)
    self:_assign_ranged_to_distant_matched(true, 2.8, free_ranged_sus, matched_under_fire_enemies, matched_enemies, proximity_cache);
    self:_assign_ranged_to_distant_matched(true, 2.8, free_hybrid_sts_sus, matched_under_fire_enemies, matched_enemies, proximity_cache);

    -- picky unmatched NO prox check (R/H)
    self:_assign_ranged_to_distant_unmatched(true, 0, free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);
    self:_assign_ranged_to_distant_unmatched(true, 0, free_hybrid_sts_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

end;


function aca_chasing:_assign_ranged_third_pass_helper(free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache)

    --Currently all commented out because ranged were getting assigned too far away

    --Simplified because we don't want to have too much switching for unpicky targets, or ranged units won't be able to stick to a target
    --Note that this intentionally doesn't apply some calls to hybrid units, just to ranged units (since hybrid units are better at acting as melee, and this is the dregs of range)

    --  UNpicky unmatched NO prox check (R)
    --self:_assign_ranged_to_distant_unmatched(false, 0, free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache);

    --  UNpicky matched NO prox check (R) - note that this only does it for matched_under_fire_enemies, not matched_enemies (those will be handled by _assign_any_remaining)
    --self:_assign_ranged_to_distant_matched(false, 0, free_ranged_sus, matched_under_fire_enemies, matched_enemies, proximity_cache);

end;


--All good ranged attacks should have already been handled, so this is is trying to position ranged units for future ranged attacks
function aca_chasing:_assign_ranged_to_distant_unmatched(be_picky, prox_factor, free_ranged_sus, unmatched_enemy_fliers, unmatched_enemy_ground, matched_under_fire_enemies, matched_enemies, proximity_cache)
    local assignment_was_made = false;   -- was an accidental global (written, never read; preflight 17/12)

    --only loop through unmatched lists once each, because it will either get moved to matched enemies or it is unmatchable
    for _, enemies_to_use in ipairs({unmatched_enemy_ground, unmatched_enemy_fliers}) do

        if #free_ranged_sus == 0 then
            break;
        end;

        local num_new_matches = 0;

        local n = #enemies_to_use;
        for i = 1, n do
            local enemy_unit = enemies_to_use[i];

            local prox_addend = 0.0;
            local index = self:index_of_best_ranged_chaser(free_ranged_sus, enemy_unit, proximity_cache, be_picky, prox_factor, prox_addend);

            if index > 0 then

                local friend_su = free_ranged_sus[index];
                local friend_unit = friend_su.unit;

                --use can_fly() instead of is_currently_flying() here
                if not aca_util.unit_can_target(friend_unit, enemy_unit, false, friend_unit:can_fly(), enemy_unit:can_fly()) then
                    --self:debug("_assign_ranged_to_distant_unmatched GOTO "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                    --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                    --self:debug("  --  ");

                    --TODO: only order the goto if not already too close?
                    self:_order_unit_goto(friend_su, enemy_unit, enemy_unit:position());
                else
                    --self:debug("_assign_ranged_to_distant_unmatched attack with melee "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                    --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                    --self:debug("  --  ");
                    self:_order_unit_to_attack(friend_su, enemy_unit, false, true);
                end;

                assignment_was_made = true;
                table.remove(free_ranged_sus, index);

                --move enemy from the unmatched list to the matched list
                --but be careful about how, because we're iterating over the unmatched list
                enemies_to_use[i] = nil;
                num_new_matches = num_new_matches + 1;
                
                if be_picky then
                    table.insert(matched_under_fire_enemies, enemy_unit);
                else
                    table.insert(matched_enemies, enemy_unit);
                end;

            else
                if num_new_matches > 0 then
                    enemies_to_use[i - num_new_matches] = enemies_to_use[i];
                    enemies_to_use[i] = nil;
                end;
            end;
        end;

    end;

end;


--this handles both matched_under_fire_enemies as well as matched_enemies (to melee)
--All good ranged attacks should have already been handled, so this is is trying to position ranged units for future ranged attacks
function aca_chasing:_assign_ranged_to_distant_matched(be_picky, prox_factor, free_ranged_sus, matched_under_fire_enemies, matched_enemies, proximity_cache)

    local enemy_tables_to_loop = {matched_under_fire_enemies, matched_enemies};
    local skip_t = {}; --because we're using a while loop, we don't want to keep re-checking enemies. skip_t identifies tracks ones skip in future iterations
    local skip_whole_t = {};
    for t_i = 1, #enemy_tables_to_loop do
        skip_t[t_i] = {};
        skip_whole_t[t_i] = false;
    end;

    while #free_ranged_sus > 0 do

        local assignment_was_made_any_table = false;

        for t_i, enemies_to_use in ipairs(enemy_tables_to_loop) do

            if #free_ranged_sus == 0 then
                break;
            end;

            local has_melee_pursuer = (enemies_to_use == matched_enemies);
            if has_melee_pursuer and (prox_factor < 0.99) then --TOCONSIDER: should ...or not be_picky be included here?
                break; --if you skip_prox (prox_factor == 0) on matched_enemies, many archers can clump onto an enemy already fully entwined with a friendly melee unit
            end;

            if not skip_whole_t[t_i] then

                local assignment_was_made = false;
                local cur_skip_t = skip_t[t_i];

                for i = 1, #enemies_to_use do
                    local enemy_unit = enemies_to_use[i];

                    if not cur_skip_t[enemy_unit:unique_ui_id()] then

                        local prox_addend = 0.0;
                        if has_melee_pursuer then
                            prox_addend = 15.0; --TOCONSIDER: ideally, this would instead be based on the speed and distance of the pursuer
                        end;
                        local index = self:index_of_best_ranged_chaser(free_ranged_sus, enemy_unit, proximity_cache, be_picky, prox_factor, prox_addend);

                        if index > 0 then
                            
                            local friend_su = free_ranged_sus[index];
                            local friend_unit = friend_su.unit;

                            --use can_fly() instead of is_currently_flying() here
                            if not aca_util.unit_can_target(friend_unit, enemy_unit, false, friend_unit:can_fly(), enemy_unit:can_fly()) then
                                --self:debug("_assign_ranged_to_distant_matched GOTO "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                                --self:debug("  --  ");

                                self:_order_unit_goto(friend_su, enemy_unit, enemy_unit:position());
                            else
                                --self:debug("_assign_ranged_to_distant_matched attack with melee "..tostring(friend_unit:type()).." - "..tostring(friend_unit:unique_ui_id()));
                                --self:debug("                                assigned to "..tostring(enemy_unit:type()).." - "..tostring(enemy_unit:unique_ui_id()));
                                --self:debug("  --  ");
                                self:_order_unit_to_attack(friend_su, enemy_unit, false, true);
                            end;

                            assignment_was_made = true;
                            table.remove(free_ranged_sus, index);
                            
                            if #free_ranged_sus == 0 then
                                break;
                            end;

                            --TOCONSIDER: At the moment, this isn't this moving units from matched_under_fire_enemies to matched, even though we might have ordered a melee attack
                            --            This is because the ranged unit is expected to switch to a ranged attack at some point before actually reaching the unit
                            --            Is this what is actually happening in practice? If not, reconsider the approach.

                        else

                            cur_skip_t[enemy_unit:unique_ui_id()] = true;

                        end;
                    end;
                end;

                if assignment_was_made then
                    assignment_was_made_any_table = true;
                else
                    skip_whole_t[t_i] = true;
                end;
            end;
        end;

        if not assignment_was_made_any_table then
            break;
        end
    end;
end;


---@return table<integer, table> proximity_cache
function aca_chasing:mk_proximity_cache(enemyforce)

    local proximity_cache = {};
    local flying_friendlies, ground_friendlies = self:get_friendlies_to_avoid_shooting();
    for i = 1, #enemyforce do
        local enemy_unit = enemyforce[i];
        proximity_cache[enemy_unit:unique_ui_id()] = self:calc_friendly_proximity_for(enemy_unit, flying_friendlies, ground_friendlies);
    end;

    return proximity_cache;
end;


--TOCONSIDER: possible enhancement ideas:

--      pan_coordinate_guesser

--      config option (or alternate chasing algorithm) that automatically treats all ranged units as melee by skipping the ranged assignments and turns off fire at will forr fwm

--      can I auto-use some unit abilities? (like speed, etc?)

--      search TOCONSIDER, because some are in comments

--      should there be a limit on the number of melee matches per enemy to avoid clumping?

--      possibly add config for expendable units are expendable (is it possible for evil races only?);

--      implement coordinate guesser or find another way to ascertain the edges of the map

--      instead of prox, check for units in between
--      would this be too performance-intensive?
--          ideally, I would have a table of firing arcs for each unit type that I could reference (include a default to use when new units release until I can update)
--          ideally^2, it would consider flying and ground