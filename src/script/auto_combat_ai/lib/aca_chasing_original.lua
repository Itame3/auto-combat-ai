-- T234: timer callbacks run under pcall once Auto Combat AI's guard is loaded (aca_util.guarded)
local function aca_guarded(name, fn)
    if aca_util and aca_util.guarded then return aca_util.guarded(name, fn); end;
    return fn;
end;
---------------------------------------------------------------------------------------------------
-- This file's script is similar in approach to what was available for AI General II before paperpancake
-- started maintaining the mod, though there have since been a few bug fixes or minor modifications.
---------------------------------------------------------------------------------------------------

--require("aca_pan_util"); --this should already be available from aca_iii_main

aca_chasing_orig = {
    is_debug = false;
};

---@param msg string
function aca_chasing_orig:debug(msg)
    if self.is_debug then
        out(">>> Auto Combat AI -> chasing_original >>> "..tostring(msg));
    end;
end;

function aca_chasing_orig:start_chasing_mode() 
    self:reset_chasing_callbacks();
end;

function aca_chasing_orig:clear_chasing_callbacks()
    bm:remove_process("auto_combat_ai_chase_remaining_enemies_initial");
    bm:remove_process("auto_combat_ai_chase_remaining_enemies");
end;

function aca_chasing_orig:reset_chasing_callbacks()

    if not auto_combat_ai:remove_any_without_ucs(false) then

        self:clear_chasing_callbacks();

        if auto_combat_ai:chasing_config_forbids_firing() then
            self:forbid_firing();
        end;

        bm:callback(aca_guarded("auto_combat_ai_chase_remaining_enemies_initial", function() self:_chase_routing_enemies() end), 200, "auto_combat_ai_chase_remaining_enemies_initial");
        bm:repeat_callback(aca_guarded("auto_combat_ai_chase_remaining_enemies", function() self:_chase_routing_enemies() end), 6100, "auto_combat_ai_chase_remaining_enemies");
    end;

end;


function aca_chasing_orig:forbid_firing()

    local ai_list_ref = auto_combat_ai.ai_list;
    local num_removed = 0;
    if ai_list_ref then

        for i = #ai_list_ref, 1, -1 do   --from the end: units leave the list on the way
            local tmp_su = ai_list_ref[i];
            local uc = tmp_su.uc;

            if tmp_su.unit:ammo_left() > 0 or tmp_su.unit:ammo_left() == -1 then

                uc:fire_at_will(false);
                --tmp_su:set_stat_attribute("shoot_disabled", true); --TOCONSIDER: this doesn't seem to work for fwm units (like kislev heavy war sleds), and if I use this, I need to manage it

                if tmp_su.unit:has_attribute("melee_disabled") then --TOCONSIDER: tmp_su.unit:has_attribute("abandon_artillery_engines")
                    --halt and remove from the ai_list

                    uc:halt();
                    tmp_su.aca_cached_fire_at_will = nil; --T286: remove_from_ai must not give the fire back
                    auto_combat_ai:remove_from_ai(tmp_su, true, false);
                    table.remove(ai_list_ref, i);
                    num_removed = num_removed + 1;

                else
                    uc:melee(true);
                end;
            end;
        end;
    end;

    if num_removed > 0 then
        auto_combat_ai:setup_or_update_ai(nil, true);
    end;
end;

--returns a new table of unit objects (*not a script_units collection*), all of which should be currently valid targets
---@return battle_unit[]
function aca_chasing_orig:get_enemy_force()

    local enemy_unit_table = {};

    local enemy_alliance = bm:get_non_player_alliance();
    local enemy_armies = enemy_alliance:armies();
    for army_num = 1, enemy_armies:count() do
        local cur_army = enemy_armies:item(army_num);
        local units_in_army = cur_army:units();
        for unit_num = 1, units_in_army:count() do
            local cur_unit = units_in_army:item(unit_num);
            if cur_unit:is_valid_target() then
                table.insert(enemy_unit_table, cur_unit);
            end;
        end;
    end;

    return enemy_unit_table;
end;


---@param sunit_list script_unit[]
---@param target_unit battle_unit
---@return integer closest_index -1 if no available friendly units found
function aca_chasing_orig:closest_controllable_friendly_su(sunit_list, target_unit)

    local retval = -1;
    local closest_dist = 999999;

    local config_forbids_firing = auto_combat_ai:chasing_config_forbids_firing();

    for i = 1, #sunit_list do
        local cur_sunit = sunit_list[i];
        local cur_unit = cur_sunit.unit;
        local friend_could_shoot = cur_unit:ammo_left() ~= 0 and not config_forbids_firing and not cur_unit:has_attribute("shoot_disabled");

        if aca_util.unit_can_target(cur_unit, target_unit, friend_could_shoot, cur_unit:can_fly(), target_unit:is_currently_flying()) then

            local cur_sunit_dist = target_unit:unit_distance(cur_unit);
            if cur_sunit_dist < closest_dist then
                retval = i;
                closest_dist = cur_sunit_dist;
            end;

        end;
    end;

    return retval;
end;

---@diagnostic disable-next-line: duplicate-set-field
function aca_chasing_orig:_chase_routing_enemies()

    if auto_combat_ai:can_use_mod_commands() then

        if auto_combat_ai:remove_any_without_ucs(false) then
            return;
        end;

        if auto_combat_ai:chasing_config_forbids_firing() then
            self:forbid_firing();
        end;
    
        if auto_combat_ai.ai_list and (#(auto_combat_ai.ai_list) > 0) then

            local ai_list_ref = auto_combat_ai.ai_list;

            local iterations_through_enemy_list = 0;

            --this is kind of like shallow_copy_simple_table, but with filters and special handling
            local unmatched_playerforce = {};

            for i = 1, #ai_list_ref do
                local tmp_su = ai_list_ref[i];
                local tmp_unit = tmp_su.unit;
                if not is_routing_or_dead(tmp_unit) and tmp_unit:is_controllable() then
                    table.insert(unmatched_playerforce, tmp_su);
                end;
            end;

            local enemyforce = aca_chasing_orig:get_enemy_force();
            local i = #enemyforce; --iterates backwards in case we need to remove from enemyforce during iteration
            local any_assignment_was_made = false;
            while #unmatched_playerforce > 0 and #enemyforce >= 1 and iterations_through_enemy_list <= 20 do

                local cur_enemy_unit = enemyforce[i];
                
                local index = self:closest_controllable_friendly_su(unmatched_playerforce, cur_enemy_unit);
                if index > 0 then
                    local closest_friendly_uc = unmatched_playerforce[index].uc;
                    if closest_friendly_uc then
                        closest_friendly_uc:attack_unit(cur_enemy_unit,true,true);
                        closest_friendly_uc:release_control();
                    end;
                    table.remove(unmatched_playerforce, index);
                    any_assignment_was_made = true;
                end;

                i = i - 1;
                
                if i < 1 and #unmatched_playerforce > 0 then -- all enemies have a friendly unit assigned to chase them, but we have more friendly units left to assign
                
                    if not any_assignment_was_made then
                        break;
                    else
                        i = #enemyforce; --loop back around (to assign have friendly units double-up the chase)
                        iterations_through_enemy_list = iterations_through_enemy_list + 1;
                        any_assignment_was_made = false;
                    end;
                end;
            end;
        end;
    end;
end;