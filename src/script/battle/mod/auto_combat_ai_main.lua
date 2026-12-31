
---------------------------------------------------------------------------------------------------
-- Updated for use in WH3 by paperpancake
-- Inspired by and influenced by Hambango's work on AI General II for WH2
---------------------------------------------------------------------------------------------------

--(I'm not sure whether I actually need to have everything in callbacks anymore like they needed to be in WH2.
-- I'm tempted to remove them, but I've been burned so bad before that I still have callbacks like before.)

---@param msg string
local function aca_out(msg)
    out(">>> Auto Combat AI >>> "..tostring(msg));
end;

if auto_combat_ai then aca_out("auto_combat_ai already exists, so Auto Combat AI might have already been required by a submod."); return; end;

--aca_out("battle type = "..tostring(bm:battle_type()));

--Do not proceed in certain situations
if bm:is_tutorial() then
    aca_out("Skipping Auto Combat AI startup. This is an intro or tutorial battle.");
    return;
elseif bm:is_replay() then
    aca_out("Skipping Auto Combat AI startup. This is a replay.");
    return;
elseif pan_aigeneral or (function()
        -- AI Generalissimus (Workshop 3812982192) defines AIGX in the scripts' environment, Ars Tactica 2
        -- (Workshop 3851390873) ARS, with its settings in ARS.cfg (aigx_main.lua and ars_00_core.lua load
        -- before this file); read under pcall (strict globals)
        local ok, aigx = pcall(function() return AIGX; end);
        local ok2, cfg = pcall(function() return ARS.cfg; end);
        return ok and type(aigx) == "table" or ok2 and type(cfg) == "table";
    end)() then
    -- AI General 3, and AI Army Control (which replaces AI General 3's main file), define
    -- pan_aigeneral and load before this file. With one of these mods
    -- enabled too, two scripts would give orders to the same units: stay off in this battle and
    -- tell the player, in the game's language, through the advisor.
    aca_out("Skipping Auto Combat AI startup. AI General 3, AI Army Control, Ars Tactica 2 or AI Generalissimus is enabled too.");
    local original_package_path = package.path;
    package.path = "data/script/auto_combat_ai/lib/?.lua;" .. (is_string(original_package_path) and original_package_path or "");
    pcall(require, "aca_i18n");
    package.path = original_package_path;
    local message = aca_i18n and aca_i18n.text("auto_combat_ai_ui_other_ai_mod_enabled");
    if not is_string(message) or message == "auto_combat_ai_ui_other_ai_mod_enabled" then
        message = "Auto Combat AI is off: AI General 3, AI Army Control, Ars Tactica 2 or AI Generalissimus is enabled too.";
    end;
    bm:register_phase_change_callback("Deployment", function()
        pcall(function() common.advice(message); end);
    end);
    return;
--I'm commenting this out to enable multiplayer based on testing feedback from community members. Thanks!
--elseif bm:is_multiplayer() and not aca_allow_multiplayer_test then --this global can be set in a submod with an earlier load order
--    aca_out("Skipping Auto Combat AI startup. This is multiplayer.");
--    return;
end;
--In the future, siege battles might also be disabled by configuration. Search below for bm:is_siege_battle()


---@vararg string the aca_lib filename *without* a file extension
local function require_pancake_libs(...)
    local original_package_path = package.path;
    local tested_path = original_package_path;
    local path_with_pancake_libraries = "data/script/auto_combat_ai/lib/?.lua";
    if not is_string(original_package_path) then
        tested_path = "";
    end;
        
    package.path = path_with_pancake_libraries .. ";" .. tested_path;

    for i = 1, arg.n do
        require(arg[i]);
    end;

    package.path = original_package_path;
end;

require_pancake_libs(
    "aca_patch_ca_functions",
    "aca_pan_util",
    "aca_uc_manager",
    "aca_config_manager",
    "aca_transformation_listener",
    "aca_bm_ext"
); --there could be other requires in the below script depending on the configuration

-- T234 (Xherdos, 15/12: his army reinforcing an AI lord, after a click on the AI button nothing
-- more was logged and the button no longer answered): the game runs timer callbacks without pcall,
-- and an error in one can stop every timer of the battle (ours, CA's, other mods'). Each timer
-- callback of this mod runs through this guard: the error is written to the game log and to our
-- battle log (CALLBACK_ERROR, at most 5 times per callback) instead.
local guard_errors = {};
function aca_util.guarded(name, fn)
    return function(...)
        local ok, err = pcall(fn, ...);
        if ok then return; end;
        guard_errors[name] = (guard_errors[name] or 0) + 1;
        if guard_errors[name] > 5 then return; end;
        aca_out("ERROR in " .. tostring(name) .. ": " .. tostring(err));
        pcall(function()
            if aca_tactics and aca_tactics.log then
                aca_tactics.log("CALLBACK_ERROR " .. tostring(name) .. " " .. tostring(err));
                aca_tactics.flush_log();
            end;
        end);
    end;
end;

-- T234 (Xherdos, 15/12): with 1.5.5 his battle log still stopped 2 s after his army arrived as a
-- reinforcement, with no CALLBACK_ERROR line: a timer that is not ours (the game's AI planner or
-- another mod) failed, and the game then runs no battle timer at all (our tactics, the AI button,
-- the AI planners). Every timer set through bm runs through a guard too: a failing one stops alone,
-- and its error is written to our log (TIMER_ERROR, with the place it was set from).
local timer_errors = {};
local function timer_place(fn)
    local ok, place = pcall(function()
        local info = debug.getinfo(fn, "S");
        return tostring(info.short_src) .. ":" .. tostring(info.linedefined);
    end);
    return ok and place or "?";
end;
function aca_util.guard_timer(fn, name)
    if type(fn) ~= "function" then return fn; end;
    local key = nil;   -- worked out on the first failure only
    local function finish(ok, first, ...)
        if ok then return first, ...; end;
        key = key or (tostring(name) .. "@" .. timer_place(fn));
        timer_errors[key] = (timer_errors[key] or 0) + 1;
        if timer_errors[key] > 5 then return false; end;
        aca_out("TIMER ERROR in " .. key .. ": " .. tostring(first));
        pcall(function()
            if aca_tactics and aca_tactics.log then
                aca_tactics.log("TIMER_ERROR " .. key .. " " .. tostring(first));
                aca_tactics.flush_log();
            end;
        end);
        return false;   -- a watch whose condition fails does not fire
    end;
    return function(...) return finish(pcall(fn, ...)); end;
end;
function aca_util.guard_battle_timers(manager)
    if not manager or manager.aca_timers_guarded then return; end;
    local callback, repeat_callback, watch = manager.callback, manager.repeat_callback, manager.watch;
    if type(callback) == "function" then
        manager.callback = function(self, fn, interval, name, ...)
            return callback(self, aca_util.guard_timer(fn, name), interval, name, ...);
        end;
    end;
    if type(repeat_callback) == "function" then
        manager.repeat_callback = function(self, fn, interval, name, ...)
            return repeat_callback(self, aca_util.guard_timer(fn, name), interval, name, ...);
        end;
    end;
    if type(watch) == "function" then
        manager.watch = function(self, condition, wait, fn, name, ...)
            return watch(self, aca_util.guard_timer(condition, name), wait, aca_util.guard_timer(fn, name), name, ...);
        end;
    end;
    manager.aca_timers_guarded = true;
end;
pcall(function() aca_util.guard_battle_timers(bm); end);

-- Timers set before this file, or directly on the game's timer list (core:get_tm()), miss the guard above. The
-- game runs its whole list from one global function, called by name, and arms the next call at its end: an error
-- there stops every battle timer for good. Called again at once, it goes on with the timers left (the one that
-- failed is already off the list).
if type(timer_manager_battle_callback) == "function" then
    local run_timers = aca_util.guard_timer(timer_manager_battle_callback, "timer_list");
    timer_manager_battle_callback = function() -- luacheck: ignore 111 (replaces the game's own global function on purpose)
        for _ = 1, 50 do
            if run_timers() ~= false then return; end;
        end;
    end;
end;

local this_mod_key = aca_config_manager:get_this_mod_key();

-------------------------------------------------------------------------------------------------------------------------------
--- @section Some local constants
-------------------------------------------------------------------------------------------------------------------------------

local SPECTATOR_MODE_STRING = "Spectator Mode Active";
local LORD_MODE_STRING = "Lord Mode Active";
local REINFORCEMENT_MODE_STRING = "Reinforcement Mode Active";

local IMAGE_INDEX_WITHIN_STATE_FOR_OPACITY = 1;

---@type table
local config; --this could be used by the rest of this script after it is set at the beginning of phase_prebattle()

-------------------------------------------------------------------------------------------------------------------------------

---@class auto_combat_ai
---@field ai_exclusion_list table<string, boolean>
---@field ai_list script_unit[]
---@field starting_army_ids string[]
---@field units_overridden table<string, script_unit>
---@field units_waiting_for_control table<string, table>
---@field PEND_DELAY number
---@field general_ui_id string IMPORTANT: I currently only use this at the beginning, so I don't check if this should change due to transformations
---@field response_volume number
---@field original_volume number
---@field player_ai script_ai_planner
---@field current_phase number
---@field ai_should_control_future_units boolean
---@field is_debug boolean
---@field auto_summon_ai boolean
---@field auto_rally_ai boolean
---@field player_sus_routing_or_rampaging table<string, script_unit>
---@field button_ai UIC
---@field starting_mode_already_handled boolean
auto_combat_ai = {
    ai_exclusion_list = {},         -- Used to keep track of units that currently haven't been given to the AI.
    ai_list = {},                   -- This is a table, not an script_units collection.
                                    -- This should reflect the units given to the script_ai_planner.
                                    -- (It's essentially our version of script_ai_planner.sunit_list, but we want to also use it
                                    -- at times when the script_ai_planner is not active, like after victory is declared.)
                                    -- note that the main army can change as reinforcements enter/leave the battle
    starting_army_ids = {},
    units_overridden = {},
    units_waiting_for_control = {},
    PEND_DELAY = 500 + 2*bm:model_tick_time_ms(),
    --general_ui_id = nil,            -- TOCONSIDER: I currently only use this at the beginning, so I don't check if this should change due to transformations
    --response_volume = nil,
    --player_ai = nil,
    --original_volume = nil,
    current_phase = aca_util.NO_PHASE,
    ai_should_control_future_units = false,
    is_debug = false,
    auto_summon_ai = false,
    auto_rally_ai = false,
    --player_sus_routing_or_rampaging = nil, --Note: this only contains rampaging units if the user turned on the option treat_end_rampage_like_rally
    --button_ai = nil,
    starting_mode_already_handled = false,
};

--This doesn't load or refresh config or anything. Just gives a pointer to the table if it exists
function auto_combat_ai:get_config()
    return config;
end;

---@param msg string
function auto_combat_ai:debug(msg)
    if self.is_debug then
        aca_out(msg);
    end;
end;

-- NOTE: sometime before calling this, consider calling self:check_for_transformations_and_summons
-- returns the new (or retreived) script_unit
---@param unit battle_unit
---@param is_known_transformation? boolean
---@return script_unit new_su
function auto_combat_ai:get_or_create_new_player_su(unit, is_known_transformation)

    local new_su = bm:get_scriptunit_for_unit(unit); --we could just call script_unit:new here, but I only want to supress errors when necessary

    if not new_su then
        --Creating a script_unit object for summoned units causes an error through script_error.
        --It's a known and desired possibility for this mod, so I'm supressing the error it because I worry it will cause confusion
        new_su = script_unit:new(unit); --typically a summoned or transformed unit

        if not is_known_transformation then
            local is_newly_summoned_unit = common.get_context_value("CcoBattleUnit", tostring(unit:unique_ui_id()), "IsSpawnedUnit");

            if is_newly_summoned_unit and self.auto_summon_ai and self:is_ok_by_ability_check(new_su, false) then
                self:pend_for_later(new_su, false);
            end;
        end;
    end;

    return new_su;
end;

--sets the starting_army_ids list and the general_ui_id
function auto_combat_ai:note_starting_army()

    aca_util.for_each_unit_in_player_army(
        function(cur_unit, player_army, unit_index)
            local ui_id = tostring(cur_unit:unique_ui_id());
            if cur_unit:is_commanding_unit() then --in the past, we've just assumed that bm:get_player_army():units():item(1) was the commanding unit. Use this as a fall-back
                self.general_ui_id = ui_id;
            end;
            table.insert(self.starting_army_ids, ui_id);

            self:debug("initial number of men = "..tostring(cur_unit:initial_number_of_men()));
        end
    );

end;

function auto_combat_ai:cache_initial_ui_stuff()

    --Assumes opacities are the same for all unit cards (more specifically, for one of their image_holder images)
    --It is indexed by the states of the card_image_holder
    self.unit_card_original_opacities = {};

    aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)

            local image_frame = find_uicomponent(uic_card, "card_image_holder");

            if image_frame then

                local orig_state = image_frame:CurrentState();

                for state_index = 0, image_frame:NumStates() - 1 do

                    local state_to_become = image_frame:GetStateByIndex(state_index);
                    image_frame:SetState(state_to_become);
                    self.unit_card_original_opacities[state_index] = image_frame:GetCurrentStateImageOpacity(IMAGE_INDEX_WITHIN_STATE_FOR_OPACITY);

                end;

                image_frame:SetState(orig_state);
            end;

            return true; --this just breaks out of the loop early
        end
    );
end;

---@param ui_id string
---@return UIC
function auto_combat_ai:find_accessible_unit_card_for(ui_id)

	local ui_id = tostring(ui_id);
	
    local found_card = nil;
    
    aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)
            if card_id == ui_id then
                found_card = uic_card;
                return true; --this just breaks out of the for_each loop
            end;
        end
    );

    return found_card; --could be nil

end;

---@param list table
---@param item any
---@return integer index the index, or -1 if not found
function auto_combat_ai:get_index_in_list(list, item)
    local index = -1;
    for i = 1, #list do
        if list[i] == item then index = i; break; end;
    end;
    return index;
end;

---@param unit_to_check battle_unit
---@param must_be_controllable boolean if false, this function will not check unit:is_controllable
---@param check_pend_timestamp boolean
---@return boolean
function auto_combat_ai:is_ok_to_give_to_ai_automatically(unit_to_check, must_be_controllable, check_pend_timestamp)

    local ui_id = tostring(unit_to_check:unique_ui_id());

    local ok_so_far = unit_to_check:is_deployed() and not self:is_excluded_id(ui_id) and not self.units_overridden[ui_id];

    if ok_so_far and must_be_controllable then
        ok_so_far = unit_to_check:is_controllable();
    end;

    if ok_so_far and check_pend_timestamp then
        ok_so_far = self:is_ok_by_pend_check(ui_id);
    end;

    return ok_so_far and (unit_to_check:number_of_men_alive() > 0);

end;

---@param su_to_pend script_unit
---@param was_player_assigned boolean
function auto_combat_ai:pend_for_later(su_to_pend, was_player_assigned)

    local unit_to_pend = su_to_pend.unit;
    local ui_id = tostring(unit_to_pend:unique_ui_id());
    
    if not self.units_waiting_for_control[ui_id] then
        
        self.units_waiting_for_control[ui_id] = {
            su = su_to_pend,
            player_assigned = was_player_assigned,
            is_controllable = false,
            timestamp_to_give_to_ai = -1,
        };

    elseif was_player_assigned then
        --the su should be the same
        self.units_waiting_for_control[ui_id].player_assigned = true; --player assignments take precedence
    end;

    --Ideally, I might also do the following, but it seems more likely to cause bugs than to help, so I'm omitting it for now
    --  When pending, set .aca_ai_controlled and/or change ui indicators, etc, so that the user can see it's pending
    --  When adding to the ai_planner, don't add pending
    --  When removing from the ai_planner, don't remove pending
end;

function auto_combat_ai:remove_pend(su_to_remove)
    self.units_waiting_for_control[tostring(su_to_remove.unit:unique_ui_id())] = nil;
end;


function auto_combat_ai:check_for_transformations_and_summons()
    
    requests_auto_combat_ai:check_for_transformations(); --see auto_combat_ai:respond_to_transformation

    if self.auto_summon_ai then
        --this currently puts *all* newly summoned units into pend_for_later, assuming that they won't be immediately controllable
        aca_util.for_each_unit_in_player_army(
            function(current_unit, player_army, unit_index)
                self:get_or_create_new_player_su(current_unit); --this will pend any summoned units if self.auto_summon_ai
            end
        );
    end;
end;

---@param is_non_ui_context boolean this must be called from a non-UI context (to ensure this, if is_non_ui_context is not given to be true, this will delay for a callback)
function auto_combat_ai:check_should_control_all(is_non_ui_context)

    if not is_non_ui_context then
        bm:callback(aca_util.guarded("aca_check_should_control_all", function() self:check_should_control_all(true) end), 0, "aca_check_should_control_all");
        return; --don't proceed unless we're in a non-UI context
    end;

    if not self:can_use_mod_commands() then
        return;
    end;

    local was_added_now;
    local changed_ai_needs_update = false; --note: update_ai for transformations is handled separately

    --handle self.units_waiting_for_control
    for pended_id, pended_info in next, self.units_waiting_for_control do

        local pended_su = pended_info.su;

        if pended_su.aca_ai_controlled or self:is_excluded_id(pended_id) or is_shattered_or_dead(pended_su.unit) then
            self:remove_pend(pended_su);
        elseif self:is_ok_to_give_to_ai_automatically(pended_su.unit, true, false) then
            --add_to_ai is only safe to call here because we check it's controllable in is_ok_to_give_to_ai_automatically.
            --Otherwise, add_to_ai might add to the self.units_waiting_for_control table during iteration
            if pended_info.is_controllable then
                if self:is_ok_by_pend_check(pended_id) then
                    was_added_now = self:add_to_ai(pended_su, pended_info.player_assigned, true); --this removes the pend.
                    changed_ai_needs_update = changed_ai_needs_update or was_added_now;
                end;
            else
                pended_info.is_controllable = true;
                pended_info.timestamp_to_give_to_ai = bm:time_elapsed_ms() + self.PEND_DELAY;
            end;
        end;

    end;

    self:check_for_transformations_and_summons(); --self:setup_or_update_ai() will be called in self:respond_to_transformation if necessary

    if self.ai_should_control_future_units then

        -- "all but the lord", and the army came in as a reinforcement: its lord was not there at the start
        if config.start_with_units_given_to_AI == "ALL_BUT_LORD" and not self.general_ui_id then
            aca_util.for_each_unit_in_player_army(function(unit)
                if unit:is_commanding_unit() then self.general_ui_id = tostring(unit:unique_ui_id()); end;
            end);
            if self.general_ui_id then self:add_exclusion_by_id(self.general_ui_id); end;
        end;

        aca_util.for_each_unit_in_player_army(
            function(current_unit, player_army, unit_index)
                local retreived_su, _ = self:get_or_create_new_player_su(current_unit);

                if retreived_su and self:is_ok_to_give_to_ai_automatically(current_unit, true, true) and self:is_ok_by_ability_check(retreived_su, false) then
                
                    if not retreived_su.aca_ai_controlled and not retreived_su.aca_ai_overridden then
                        was_added_now = self:add_to_ai(retreived_su, false, true); --there shouldn't be an exclusion since we've already checked is_ok_to_give_to_ai_automatically
                        changed_ai_needs_update = changed_ai_needs_update or was_added_now;
                    end;

                end;
            end
        );
    end;

    if changed_ai_needs_update then
        self:setup_or_update_ai();
    end;
end;

---@param is_non_ui_context boolean
function auto_combat_ai:reinforcement_check(is_non_ui_context)
    self:check_should_control_all(is_non_ui_context);
end;


--this function does not affect player_ai nor the ai_list
---@param sunit_table script_unit[]|script_units
function auto_combat_ai:release_all_ucs_in_table(sunit_table)

    if is_scriptunits(sunit_table) then
        sunit_table = sunit_table:get_sunit_table();
    end;

    for k, v in next, sunit_table do
        local uc = v.uc;
        if uc then
            uc:release_control();
        end;
    end;
end;

---@param su_to_check script_unit
---@return nil|boolean
function auto_combat_ai:is_excluded(su_to_check)
    local retval = nil;

    if su_to_check and su_to_check.unit then
        retval = self.ai_exclusion_list[tostring(su_to_check.unit:unique_ui_id())];
    end;

    return retval;
end;

---@param id_to_check string
function auto_combat_ai:is_excluded_id(id_to_check)
    return self.ai_exclusion_list[id_to_check];
end;

---@param su_to_exclude script_unit
function auto_combat_ai:add_exclusion(su_to_exclude)
    if su_to_exclude and su_to_exclude.unit then
        self:add_exclusion_by_id(tostring(su_to_exclude.unit:unique_ui_id()));
    end;
end;

---@param id_to_exclude string
function auto_combat_ai:add_exclusion_by_id(id_to_exclude)
    self.ai_exclusion_list[id_to_exclude] = true;
end;

---@param id_to_clear string
function auto_combat_ai:clear_exclusion_by_id(id_to_clear)
    self.ai_exclusion_list[id_to_clear] = nil;
end;

function auto_combat_ai:clear_all_exclusions()
    local local_exclusions = self.ai_exclusion_list;
    for k, v in next, local_exclusions do
        local_exclusions[k] = nil;
    end;
end;

-- NOTE: this only supports player units, not enemies or allies
-- NOTE: sometime before calling this, consider calling requests_auto_combat_ai:check_for_transformations
---finds or creates a script_unit for the unit with ui_id
---@param ui_id string
---@return script_unit|nil su_to_return su_to_return could still retun nil if a unit with ui_id could not be found in bm:get_player_army()
function auto_combat_ai:force_find_su_with_id(ui_id)

    local su_to_return = aca_util.get_scriptunit_for_id(ui_id);

    if not su_to_return then

        local unit_obj = aca_util.search_army_for_unit_with_id(ui_id);
        if unit_obj then
            su_to_return = self:get_or_create_new_player_su(unit_obj);
        end;
    end;

    return su_to_return;
end;

---@param uic_card UIC
---@param revert_to_original boolean
---@param opacity_to_use? integer a number from 0 to 255. This is only used if not revert_to_original
function auto_combat_ai:set_unit_card_opacity(uic_card, revert_to_original, opacity_to_use)

    local image_frame = find_uicomponent(uic_card, "card_image_holder");

    local orig_state = image_frame:CurrentState();

    for state_index = 0, image_frame:NumStates() - 1 do

        local state_to_become = image_frame:GetStateByIndex(state_index);

        if state_to_become ~= "inactive" and state_to_become ~= "locked" and state_to_become ~= "routing" then
            
            image_frame:SetState(state_to_become);

            if revert_to_original then
                image_frame:SetCurrentStateImageOpacity(IMAGE_INDEX_WITHIN_STATE_FOR_OPACITY,
                    self.unit_card_original_opacities[state_index] or 255);   -- none read: the army came in later (255: unchanged)
            else
                image_frame:SetCurrentStateImageOpacity(IMAGE_INDEX_WITHIN_STATE_FOR_OPACITY, opacity_to_use);
            end;
        end;

    end;

    image_frame:SetState(orig_state);
end;

function auto_combat_ai:set_ai_icon_for(ui_object, use_override_ai_image)
    if use_override_ai_image then
        ui_object:SetImagePath("ui/auto_combat_ai/icon_ai_override.png", 0);
    else
        ui_object:SetImagePath("ui/auto_combat_ai/icon_ai_control.png", 0);
    end;
end;

---This also updates the button state, if the button exists
---@param tmp_optimizer? table<string, boolean> only useful if for_each_accessible_unit_card was called immediately prior
---@return table<string, boolean> tmp_optimizer the return value from for_each_accessible_unit_card
function auto_combat_ai:update_ui_ai_indicators(tmp_optimizer)

    if is_function(self.update_ai_button_state) then
        self:update_ai_button_state(tmp_optimizer);
    end;

    local ai_unit_card_opacity = config.unit_card_opacity_for_ai;
    local overridden_unit_card_opacity = config.unit_card_opacity_for_overrides;

    tmp_optimizer = aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)

            local ui_id = card_id;
            local sunit = aca_util.get_scriptunit_for_id(ui_id); --if sunit is not found, then it must not be controlled by this mod, so don't worry about it

            --In addition to calling set_unit_card_opacity for a visual indicator,
            --I also try to fix the skirmish icon. Without intervention, it flashes like crazy if the AI has control.
            --Since I don't think I can change the AI Planner code, I'm just trying to prevent it from rendering
            --One option is to make the parent component, find_uicomponent(uic_card, "card_image_holder", "battle") no longer visible
            --But that also hides other things like Zzz.
            --I can't directly set visibility values on icon_behaviour_activated, because those seem to be overridden by the animation or something else
            --I instead move the icons off-screen if I need to hide them

            local card_image_holder = find_uicomponent(uic_card, "card_image_holder");
            local battle_uic = card_image_holder and find_uicomponent(card_image_holder, "battle");
            if not battle_uic then return; end;   -- a card an interface mod built differently: no AI mark on it, the others keep theirs
            local behaviour_icon = find_uicomponent(battle_uic, "icon_behaviour_activated");
            --local unit_cat_frame = find_uicomponent(card_image_holder, "unit_cat_frame");
            --local unit_category_icon = find_uicomponent(card_image_holder, "unit_cat_frame", "unit_category_icon");

            if sunit then

                if sunit.aca_ai_controlled then --there's a separate if-statement below that also handles overridden units

                    if config.hide_unit_card_notifications_if_ai_controlled then
                        battle_uic:SetVisible(false); --Note that this sets the visibility of the parent, not the actual behaviour_icon
                        sunit.aca_affected_battle_uic_visibility = true;
                    else
                        --hide the strobing behaviour_icon by moving the icon off screen
                        if behaviour_icon then
                            if not sunit.aca_behaviour_icon_original_position_y then
                                local _, offset_y = behaviour_icon:GetDockOffset()   -- (was the global '_': luacheck, 03/12)
                                sunit.aca_behaviour_icon_original_position_y = offset_y
                            end
        
                            behaviour_icon:SetDockOffset(0, 400) --move the icon off screen
                        end;
                    end;

                else
                    
                    if sunit.aca_affected_battle_uic_visibility then
                        battle_uic:SetVisible(true);
                    end;

                    --if we moved the behaviour_icon off screen, restore it
                    if sunit.aca_behaviour_icon_original_position_y and behaviour_icon then
                        behaviour_icon:SetDockOffset(0, sunit.aca_behaviour_icon_original_position_y); --move the icon back to its original position
                        sunit.aca_behaviour_icon_original_position_y = nil;
                    end;
                    
                end;

                if sunit.aca_ai_controlled or sunit.aca_ai_overridden then --there's a separate if-statement above that doesn't check for overridden units

                    local opacity_to_use;
                    if sunit.aca_ai_overridden then
                        opacity_to_use = overridden_unit_card_opacity;
                    else
                        opacity_to_use = ai_unit_card_opacity;
                    end;

                    self:set_unit_card_opacity(uic_card, false, opacity_to_use);
                    sunit.aca_affected_unit_card_opacity = true; --track this in case the user changes the config mid-battle

                    if config.show_ai_icon_on_unit_card then

                        if not sunit.aca_added_ai_icon_to_card or not sunit.aca_added_ai_icon_to_card:IsValid() then

                            local my_icon = UIComponent(uic_card:CreateComponent("aca_ai_icon", "ui/templates/round_extra_small_button"));

                            self:set_ai_icon_for(my_icon, sunit.aca_ai_overridden);
                            my_icon:SetVisible(true);
                            my_icon:SetInteractive(false);
                            my_icon:SetDockingPoint(8);
                            my_icon:SetDockOffset(0, 5);
                            sunit.aca_added_ai_icon_to_card = my_icon;

                        else
                            --it's already created, so just make sure that it's visible and has the right icon
                            local my_icon = sunit.aca_added_ai_icon_to_card;
                            self:set_ai_icon_for(my_icon, sunit.aca_ai_overridden);
                            my_icon:SetVisible(true);
                        end;
                    end
                    
                else

                    if sunit.aca_affected_unit_card_opacity then
                        self:set_unit_card_opacity(uic_card, true);
                    end;

                    if sunit.aca_added_ai_icon_to_card then
                        if sunit.aca_added_ai_icon_to_card:IsValid() then
                            sunit.aca_added_ai_icon_to_card:SetVisible(false);
                        end;
                        sunit.aca_added_ai_icon_to_card = false;
                    end;

                end;

            end;
        end,
        tmp_optimizer
    );

    return tmp_optimizer;

end;

function auto_combat_ai:reset_chasing_callbacks()

    if self.chasing_script_to_use then
        self.chasing_script_to_use:reset_chasing_callbacks();
    else
        aca_out("ERROR: could not find a chasing script to run");
    end;

end;

---@param tmp_optimizer? table<string, boolean> only useful if for_each_accessible_unit_card was called immediately prior
---@param skip_reset? boolean skip refreshing the orders (this currently only affects chasing after the end of the battle)
function auto_combat_ai:setup_or_update_ai(tmp_optimizer, skip_reset)

    if self.current_phase >= aca_util.COMPLETE then
        return;
    end;

    local list_of_sus_to_use = self.ai_list;
    local list_of_ui_ids = {};
    for i = 1, #list_of_sus_to_use do
        list_of_ui_ids[i] = tostring(list_of_sus_to_use[i].unit:unique_ui_id());
    end;

    if self.current_phase >= aca_util.MOCK_VICTORY_COUNTDOWN then
        modder_API_uc_manager:release_all_claims_without_callbacks_for_mod(this_mod_key); --if notifications are ever added to modder_API_uc_manager, this might need to be more precise
        modder_API_uc_manager:claim_units(this_mod_key, list_of_ui_ids);
        if not skip_reset then
            self:reset_chasing_callbacks();
        end;
    else

        if self.player_ai then

            --try not releasing *everything* with self.player_ai:release();
            --loop through player_ai's internal list and see if we need to remove things if not in list_of_sus_to_use
            local ai_planner_list = aca_util.shallow_copy_simple_table(self.player_ai.sunit_list);
            local list_to_remove = {};
            local ui_ids_to_remove = {};
            for i = 1, #ai_planner_list do
                local cur_su = ai_planner_list[i];
                if cur_su and self:get_index_in_list(list_of_sus_to_use, cur_su) < 0 then --TOCONSIDER: would it be better to switch to map/dict?
                    table.insert(list_to_remove, cur_su);
                    table.insert(ui_ids_to_remove, tostring(cur_su.unit:unique_ui_id()));
                    if cur_su.uc then
                        cur_su.uc:release_control();
                    end;
                end;
            end;
            if #list_to_remove > 0 then
                self.player_ai:remove_sunits(list_to_remove);    
                modder_API_uc_manager:release_claims_without_callbacks(ui_ids_to_remove, this_mod_key);
            end;

        else

            self:release_all_ucs_in_table(list_of_sus_to_use);
            modder_API_uc_manager:release_all_claims_without_callbacks_for_mod(this_mod_key); --if notifications are ever added to modder_API_uc_manager, this might need to be more precise

        end;

        if #list_of_sus_to_use > 0 then

            modder_API_uc_manager:claim_units(this_mod_key, list_of_ui_ids);

            if self.player_ai then

                self.player_ai:add_sunits(list_of_sus_to_use);

            --TODO: Do I need special handling for generated_battle objects? (the script below is old)
            --[[
            elseif gb and is_generatedbattle(gb) then

                gb.is_debug = gb.is_debug or self.is_debug;

                local player_ga = gb:get_player_army(); --TODO: idk if this will work for multi-player

                if not player_ga then
                    player_ga = gb:get_player_army(1);
                end;

                if player_ga then

                    player_ga.is_debug = player_ga.is_debug or self.is_debug;

                    self.player_ai = player_ga.script_ai_planner; --TODO: what if the gb releases everything?
                    
                    if not self.player_ai then
                        --player_ga:set_up_script_planner(); --this gives *everything* to the AI
                        --self.player_ai = player_ga.script_ai_planner;

                        self.player_ai = script_ai_planner:new("auto_combat_ai", list_of_sus_to_use, self.is_debug);
                        player_ga.script_ai_planner = self.player_ai;
                    end;

                    --self.player_ai:add_sunits(list_of_sus_to_use); --depending on the implementation above, this might be redundant
                else
                    aca_out("Error. A generated_battle was found, but Auto Combat AI failed to identify the player army. Please report this to paperpancake or whomever is currently maintaining Auto Combat AI.");
                    self.player_ai = script_ai_planner:new("auto_combat_ai", list_of_sus_to_use, self.is_debug);
                end;
            ]]--
            else
                self.player_ai = script_ai_planner:new("auto_combat_ai", list_of_sus_to_use, self.is_debug);
            end;
        end;

    end;

    tmp_optimizer = self:update_ui_ai_indicators(tmp_optimizer);

end;

---@param su_to_cache script_unit
function auto_combat_ai:cache_behaviors(su_to_cache)
    local unit = su_to_cache.unit;
    -- given again while with the AI: what is cached is the player's own setting, not ours (T265 holds its fire)
    if su_to_cache.aca_ai_controlled and su_to_cache.aca_cached_fire_at_will ~= nil then return; end;

    if unit:can_use_behaviour("fire_at_will") then
        su_to_cache.aca_cached_fire_at_will = unit:is_behaviour_active("fire_at_will");
    end;

    if unit:can_use_behaviour("skirmish") then
        su_to_cache.aca_cached_skirmish = unit:is_behaviour_active("skirmish");
    end;
end;

---@param su_to_restore script_unit
---@param keep_cache boolean? restore again later (T286: the chase after victory turns fire at will off)
function auto_combat_ai:restore_cached_behaviors(su_to_restore, keep_cache)
    local uc = su_to_restore.uc;
    if uc then
        local unit = su_to_restore.unit;

        --if unit:is_deployed() then --is it necessary to check whether the unit is deployed?

            if su_to_restore.aca_cached_fire_at_will ~= nil and unit:can_use_behaviour("fire_at_will") then
                uc:change_behaviour_active("fire_at_will", su_to_restore.aca_cached_fire_at_will);
                if not keep_cache then su_to_restore.aca_cached_fire_at_will = nil; end;
            end;

            if su_to_restore.aca_cached_skirmish ~= nil and unit:can_use_behaviour("skirmish") then
                uc:change_behaviour_active("skirmish", su_to_restore.aca_cached_skirmish);
                if not keep_cache then su_to_restore.aca_cached_skirmish = nil; end;
            end;
        --end;
    end;
end;

--This updates self.ai_list and the exclusion list, but this does not update self.player_ai.
--The calling function is responsible for calling self:setup_or_update_ai
--(calling setup_or_update_ai outside of this function allows for calling add_to_ai multiple times before updating self.player_ai)
---@param su_to_remove script_unit
---@param skip_ai_list_update? boolean this is just an optimization for user_set_ai_selection
---@param skip_exclusion? boolean helpful for transfromations or other situations where a unit might later return
function auto_combat_ai:remove_from_ai(su_to_remove, skip_ai_list_update, skip_exclusion)

    if su_to_remove then

        if not skip_ai_list_update then
            aca_util.remove_from_list(self.ai_list, su_to_remove);
        end;

        if not skip_exclusion then
            self:add_exclusion(su_to_remove);
        end;

        if su_to_remove.aca_ai_controlled then
            self:restore_cached_behaviors(su_to_remove);
            su_to_remove.aca_ai_controlled = nil;
            pcall(function() aca_tactics.forget(su_to_remove.unit); end);
            -- T286: the chase after victory puts shooters in melee mode, and the orders above keep the unit from the player
            if self.current_phase >= aca_util.MOCK_VICTORY_COUNTDOWN and su_to_remove.uc then
                su_to_remove.uc:melee(false);
                su_to_remove.uc:release_control();
            end;

        elseif su_to_remove.aca_ai_overridden then
            self:end_override_for(su_to_remove, tostring(su_to_remove.unit:unique_ui_id()));
        end;

        self:remove_pend(su_to_remove);
    end;

end;


---@param skip_call_to_setup_or_update boolean
---@return boolean were_any_removed note that if any were removed, this calls setup_or_update_ai unless the param says to skip doing so
function auto_combat_ai:remove_any_without_ucs(skip_call_to_setup_or_update)

    local ai_list_ref = self.ai_list;
    local num_removed = 0;

    if ai_list_ref and #ai_list_ref > 0 then

        local go_back_and_setup_ai = false;

        for i = #ai_list_ref, 1, -1 do
            local tmp_su = ai_list_ref[i];
            if not tmp_su.uc then
                table.remove(ai_list_ref, i);
                num_removed = num_removed + 1;
                auto_combat_ai:remove_from_ai(tmp_su, true, false); --skip the ai_list update, because we're handling that while iterating in this loop
                go_back_and_setup_ai = true;
            end;
        end;

        if go_back_and_setup_ai and not skip_call_to_setup_or_update then
            auto_combat_ai:setup_or_update_ai(nil); --this calls reset_chasing_callbacks
        end;
        
    end;

    return num_removed > 0;

end;

function auto_combat_ai:switch_from_ai_planner_to_unit_controllers()
    if self.player_ai then

        self.player_ai:release();

        local local_ai_list = self.ai_list;
        for i = 1, #local_ai_list do
            self:restore_cached_behaviors(local_ai_list[i], true);
        end;

    end;
end;

---@param unit_to_check battle_unit
---@return boolean
function auto_combat_ai:unit_has_non_passive_ability(unit_to_check)
    local _, first_ability = nil, nil;
    local abilities = unit_to_check:owned_non_passive_special_abilities();
    if abilities then
        _, first_ability = next(abilities); --I think the abilities table is an array, but that's not explicit in the documentation, so I'm using next() instead of #
    end;

    return not not first_ability;
end;

---Check to make sure we're not giving active ability users to Auto Combat AI unless permitted
---@param player_assigned any
---@return boolean is_ok
function auto_combat_ai:is_ok_by_ability_check(sunit_to_check, player_assigned)
    local is_prohibited;

    local unit_to_check = sunit_to_check.unit;
    local unit_can_use_magic = unit_to_check:can_use_magic();

    if player_assigned then
        is_prohibited = config.never_control_magic_users and unit_can_use_magic;
    else
        --note: initial_number_of_men() actually returns the max number of men, not the number at the start of the battle in the case of units with casualties from previous battles
        is_prohibited =    (unit_can_use_magic and (config.prevent_AUTOMATIC_control_of ~= "--" or config.never_control_magic_users or config.prevent_AUTOMATIC_control_of_magic_users))
                        or (self:unit_has_non_passive_ability(unit_to_check) and (config.prevent_AUTOMATIC_control_of == "any_with_abilities"
                                                                                  or (config.prevent_AUTOMATIC_control_of == "single_entities_with_abilities") and unit_to_check:initial_number_of_men() == 1)
                           );
    end;

    return not is_prohibited;
end;

---@param ui_id string
function auto_combat_ai:is_ok_by_pend_check(ui_id)
    local is_ok = true;
    local pended_info = self.units_waiting_for_control[ui_id];
    if pended_info then
        is_ok = pended_info.is_controllable and bm:time_elapsed_ms() > pended_info.timestamp_to_give_to_ai;
    end;
    return is_ok;
end;

--NOTE: This updates self.ai_list and the exclusion list, but this does not update self.player_ai.
--The calling function is responsible for calling self:setup_or_update_ai
--(calling setup_or_update_ai outside of this function allows for calling add_to_ai multiple times before updating self.player_ai)
---@param new_sunit script_unit a single script_unit to add
---@param player_assigned boolean was this done by the player, not an automatic process?
---@param skip_controllable_check? boolean
---@return boolean was_added_now Returns false if was not added due to magic or if it was pended
function auto_combat_ai:add_to_ai(new_sunit, player_assigned, skip_controllable_check)

    local was_added_now = false;
    local was_pended = false;

    local ui_id = tostring(new_sunit.unit:unique_ui_id());

    if self:is_ok_by_ability_check(new_sunit, player_assigned) then --This is similar to is_ok_to_give_to_ai_automatically, but the conditions are split and handles overrides differently

        if skip_controllable_check or new_sunit.unit:is_controllable() and self:is_ok_by_pend_check(ui_id) then

            if player_assigned or not new_sunit.aca_ai_overridden then

                if not self.ai_list then
                    self.ai_list = {};
                end;

                self:cache_behaviors(new_sunit);

                self:clear_exclusion_by_id(ui_id);
                self:end_override_for(new_sunit, ui_id); --this should only happen if player_assigned

                table.insert(self.ai_list, new_sunit);
                new_sunit.aca_ai_controlled = true;
                new_sunit.aca_taken_back = nil;
                was_added_now = true;

            end;
        else
            self:pend_for_later(new_sunit, player_assigned);
            was_pended = true;
        end;
    end;

    if not was_pended then --we want to remove the pend even if it was a magic user, just to clean up
        self:remove_pend(new_sunit);
    end;

    return was_added_now;
end;

--in the future, this might get called from within a public API function, so be careful about assumptions
--this should not be called from a UI context
--this intentionally doesn't check the exclusion list before enabling/disabling the AI (though it does alter the exclusion list)
---@param list_of_ui_ids string[]
---@param should_enable boolean
---@param player_assigned boolean
---@param already_updated_transformations boolean
---@param tmp_optimizer? table<string, boolean> this is only useful if for_each_accessible_unit_card was called immediatly prior
function auto_combat_ai:set_ai_enabled(list_of_ui_ids, should_enable, player_assigned, already_updated_transformations, tmp_optimizer)

    if not is_table(list_of_ui_ids) then
        if is_string(list_of_ui_ids) then
            list_of_ui_ids = {list_of_ui_ids};
        else
            script_error("list_of_ui_ids should be a table.");
            return;
        end;
    end;

    if not already_updated_transformations then
        self:check_for_transformations_and_summons();
    end;

    for i = 1, #list_of_ui_ids do
        local ui_id = list_of_ui_ids[i];
        local current_su = self:force_find_su_with_id(ui_id);

        if current_su then
            if should_enable then
                self:add_to_ai(current_su, player_assigned, false); --this handles exclusions and overrides
            else
                self:remove_from_ai(current_su, false, false);
            end;
        else
            --self:debug("Couldn't find unit with ui_id "..tostring(ui_id)..", so we're ignoring it. It might be one of those single-digit unit cards that doesn't have a unit?");
        end;
    end;

    self:setup_or_update_ai(tmp_optimizer); --refresh the AI so it immediately takes control of the unit instead of waiting
    if player_assigned then self:remember_kept_units(); end;

end;

--See also auto_combat_ai:get_selection_information
--TOCONSIDER: should the functions be merged?
---@return string[] selected_ui_ids
---@return boolean all_are_selected
---@return table<string, boolean> tmp_optimizer
function auto_combat_ai:get_unit_card_selection()
    local selected_ui_ids = {}; --table of string ids

    local all_are_selected = true;
    local tmp_optimizer = aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)
            if tostring(uic_card:CurrentState()):lower():find("selected") then
                table.insert(selected_ui_ids, card_id);
            else
                all_are_selected = false;
            end;
        end
    );

    return selected_ui_ids, all_are_selected, tmp_optimizer;
end;

--See also auto_combat_ai:get_unit_card_selection
--TOCONSIDER: should the functions be merged?
--note that the table should be for ids and not sus, because this does not call force_find_su_with_id
---@param selected_ids_table_to_populate string[]
---@return boolean all_are_selected
---@return boolean has_player_controlled_unit
---@return boolean has_ai_controlled_unit
---@return boolean has_only_override_units
---@return table<string, boolean> tmp_optimizer
---@return boolean any_is_selected
function auto_combat_ai:get_selection_information(selected_ids_table_to_populate)

    local all_are_selected, has_player_controlled_unit, has_ai_controlled_unit = true, nil, nil;
    local has_only_override_units = true;
    local tmp_optimizer = nil;   -- was an undefined global, always nil (AI General 3; LuaLS check 17/12)

    local cards, any_is_selected = {}, false;
    aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)
            local is_selected = tostring(uic_card:CurrentState()):lower():find("selected") ~= nil;
            any_is_selected = any_is_selected or is_selected;
            table.insert(cards, { id = card_id, is_selected = is_selected });
        end,
        tmp_optimizer
    );

    --a selected unit that takes no order (it routs) is not "nothing selected": one click would take the whole army back
    if not any_is_selected then
        local others = {};
        aca_util.for_each_unit_in_player_army(function(unit)
            if not unit:is_controllable() and not is_shattered_or_dead(unit) then others[tostring(unit:unique_ui_id())] = true; end;
        end);
        if next(others) then
            aca_util.for_each_accessible_unit_card(function(uic_card)
                any_is_selected = any_is_selected or tostring(uic_card:CurrentState()):lower():find("selected") ~= nil;
            end, others);
            if any_is_selected then return false, nil, nil, false, tmp_optimizer, true; end;
        end;
    end;

    --Auto Combat AI: nothing selected means the whole army: one click gives what the AI does not have yet, and once it
    --has everything the next click takes it all back. Units the player keeps by choice (the lord with "all but the
    --lord", casters with "never control") are left out, else the army would never look complete.
    local not_with_ai = {};
    local function kept_by_choice(su, ui_id)
        return not any_is_selected and su and not su.aca_ai_controlled
            and ((config.start_with_units_given_to_AI == "ALL_BUT_LORD" and ui_id == self.general_ui_id)
                --units the start left to the player (semi-automatic preset): as his lord
                or not self:is_ok_by_ability_check(su, not config.start_with_units_given_to_AI));
    end;

    for i = 1, #cards do
        local selected_su = aca_util.get_scriptunit_for_id(cards[i].id);

        if (cards[i].is_selected or not any_is_selected) and not kept_by_choice(selected_su, cards[i].id) then

            if selected_ids_table_to_populate then
                table.insert(selected_ids_table_to_populate, cards[i].id);
            end;
            if not (selected_su and selected_su.aca_ai_controlled) then table.insert(not_with_ai, cards[i].id); end;

            if selected_su then

                if selected_su.aca_ai_controlled then
                    has_ai_controlled_unit = true;
                else
                    has_player_controlled_unit = true;
                end;

                if not selected_su.aca_ai_overridden then
                    has_only_override_units = false;
                end;

            else
                --if the su is not found, then we can assume that it hasn't been given to the AI yet
                has_player_controlled_unit = true;
                has_only_override_units = false;
            end;
        elseif any_is_selected then
            all_are_selected = false;
        end;
    end;

    if not any_is_selected and has_ai_controlled_unit and has_player_controlled_unit then
        has_ai_controlled_unit = nil;
        if selected_ids_table_to_populate then
            for i = #selected_ids_table_to_populate, 1, -1 do table.remove(selected_ids_table_to_populate, i); end;
            for i = 1, #not_with_ai do table.insert(selected_ids_table_to_populate, not_with_ai[i]); end;
        end;
    end;

    return all_are_selected, has_player_controlled_unit, has_ai_controlled_unit, has_only_override_units, tmp_optimizer, any_is_selected;
    
end;

--Called when the user toggles the AI with the button or hotkey
--the currently selected units will either be all assigned to the AI or all returned to player control by this method
--This must be called from a callback context
--returns true if the selected units will be all be ai controlled
--returns false if the selected units will be all be returned to the player
--with nothing selected, it is about the whole army (see get_selection_information)
--returns nil if the player has no unit yet
---@return true|false|nil give_selected_to_ai see the above comment
function auto_combat_ai:toggle_ai_for_selected_units()

    self:check_for_transformations_and_summons();

    local selected_ui_ids = {}; --set by get_selection_information
    local all_are_selected,
          has_player_controlled_unit,
          has_ai_controlled_unit,
          has_only_override_units,
          tmp_optimizer,
          any_is_selected = self:get_selection_information(selected_ui_ids);

    if #selected_ui_ids == 0 then
        if self.button_ai and self.update_ai_button_state then self:update_ai_button_state(); end; --a selected unit that routs sends no event: the button was still lit
        return nil; --Note: if you change this, also change the comment at the top of this function
    end;

    --This toggle action should mimic the logic for displaying the toggle button
    --BUT this toggle action should work even if the togggle button doesn't exist due to configuration
    --If the button would currently appear to be toggled on ("selected"), this should toggle it off.
    --If the button would currently appear to be toggled off ("active"), this should toggle it on.
    local give_selected_to_ai = not has_ai_controlled_unit and not has_only_override_units;

    --nothing selected, the whole army taken back: the units that rout or rampage too (no card), else they rally under the AI
    --and the next click gives everything back
    if not any_is_selected and not give_selected_to_ai then
        local selected = {};
        for i = 1, #selected_ui_ids do selected[selected_ui_ids[i]] = true; end;
        for i = 1, #(self.ai_list or {}) do
            local su = self.ai_list[i];
            local ui_id = tostring(su.unit:unique_ui_id());
            if (su.unit:is_routing() or su.unit:is_rampaging()) and not selected[ui_id] and su.unit:number_of_men_alive() > 0 then
                su.aca_taken_back = true;   --the rally option does not give it back
                table.insert(selected_ui_ids, ui_id);
            end;
        end;
    end;

    --the whole army given: what arrives later follows it, as with the two other hotkeys. Taken back: as the battle
    --started. A routing unit may have no card here, but it is part of what the player has.
    if all_are_selected and config.extend_control_if_all_selected then
        local selected = {};
        for i = 1, #selected_ui_ids do selected[selected_ui_ids[i]] = true; end;
        aca_util.for_each_unit_in_player_army(function(unit)
            local ui_id = tostring(unit:unique_ui_id());
            local su = aca_util.get_scriptunit_for_id(ui_id);
            if unit:is_routing() and not is_shattered_or_dead(unit) and not selected[ui_id]
                and not (give_selected_to_ai and su and su.aca_ai_controlled) then all_are_selected = false; end;
        end);
        if all_are_selected then
            local at_start = config.start_with_units_given_to_AI;
            self.ai_should_control_future_units = give_selected_to_ai or (at_start and at_start ~= "LAST") or false;
        end;
    end;

    --written at once: a log that stops here (T234) shows whether the click had anything to do with it
    local function button_log(text)
        pcall(function() aca_tactics.log("BUTTON " .. text); aca_tactics.flush_log(); end);
    end;
    button_log("units=" .. #selected_ui_ids .. " to_ai=" .. tostring(give_selected_to_ai));
    self:set_ai_enabled(selected_ui_ids, give_selected_to_ai, true, true, tmp_optimizer);
    button_log("done");

    return give_selected_to_ai;
end;

function auto_combat_ai:create_override_for(su, ui_id)
    self.units_overridden[ui_id] = su;
    su.aca_ai_overridden = {
        initial_timestamp = os.clock(); --this will use real time
        idle_timestamp = nil, --this will use bm:time_elapsed_ms() -- battle time, not real time
    };
end;

function auto_combat_ai:end_override_for(su, ui_id)
    self.units_overridden[ui_id] = nil;
    su.aca_ai_overridden = nil;
end;

function auto_combat_ai:idle_check_for_overrides()

    if self.current_phase < aca_util.DEPLOYED or self.current_phase == aca_util.COMPLETE then
        return; --do nothing
    end;

    local added_some_to_the_ai = false;

    for ui_id, su in next, self.units_overridden do

        if is_shattered_or_dead(su.unit) then
            self:end_override_for(su, ui_id);
        else
            local override_info = su.aca_ai_overridden;

            if override_info then

                --Give the player time to make their initial override.
                --(My choice for this amount of time is arbitrary)
                if os.clock() - override_info.initial_timestamp > config.seconds_for_initial_override then
                    
                    if su.unit:is_idle() then
                        
                        if override_info.idle_timestamp then
                            if bm:time_elapsed_ms() - override_info.idle_timestamp > config.seconds_idle_before_override_ends then
                                --end the override and return the unit to the AI
                                self:end_override_for(su, ui_id);
                                self:add_to_ai(su, true, false); --count this as player-assigned
                                added_some_to_the_ai = true;
                            end;
                        else
                            override_info.idle_timestamp = bm:time_elapsed_ms();
                        end;
                    else
                        override_info.idle_timestamp = nil; --in case they only briefly became idle before engaging again
                    end;
                end;

            else
                aca_out("ERROR. Unit has an override entry but override_info can't be found");
            end;
        end;
    end;

    if added_some_to_the_ai then
        self:setup_or_update_ai();
    end;

end;

function auto_combat_ai:override_ai_for_selected_units()

    local selected_ui_ids, all_are_selected, tmp_optimizer = self:get_unit_card_selection();

    if #selected_ui_ids == 0 then
        return nil;
    end;

    local removed_some_from_ai = false;

    for id_index = 1, #selected_ui_ids do

        local selected_id = selected_ui_ids[id_index];
        local selected_su = self:force_find_su_with_id(selected_id);

        if selected_su then
            if selected_su.aca_ai_controlled then
                self:remove_from_ai(selected_su, false, false);
                removed_some_from_ai = true;
            end;

            self:remove_pend(selected_su);
            
            self.units_overridden[selected_id] = selected_su;
            selected_su.aca_ai_overridden = {
                initial_timestamp = os.clock(); --this will use real time
                idle_timestamp = nil, --this will use bm:time_elapsed_ms() -- battle time, not real time
            };

        end;
        
    end;

    if removed_some_from_ai then
        self:setup_or_update_ai(tmp_optimizer); --refresh the AI so it immediately takes control of the unit instead of waiting
    else
        self:update_ui_ai_indicators(tmp_optimizer);
    end;

    if all_are_selected then
        self.ai_should_control_future_units = true;
    end;

    if not self.started_idle_check_for_overrides then
        bm:repeat_callback(aca_util.guarded("aca_idle_check_for_overrides", function() self:idle_check_for_overrides(); end), 800, "aca_idle_check_for_overrides");
        self.started_idle_check_for_overrides = true;
    end;
    
end;

--if like TWW2, this must be called from a callback context
function auto_combat_ai:rout_and_rally_check()

    if self.auto_rally_ai and self:can_use_mod_commands() then

        self:check_for_transformations_and_summons();

        --add units to the routing list
        aca_util.for_each_unit_in_player_army(
            function(cur_unit, player_army, unit_index)

                local ui_id = tostring(cur_unit:unique_ui_id());

                local su = self:get_or_create_new_player_su(cur_unit);

                if su then
                    if not su.aca_ai_controlled and not su.aca_taken_back and (cur_unit:is_routing() or (config.treat_end_rampage_like_rally and cur_unit:is_rampaging())) and not is_shattered_or_dead(cur_unit, true) then
                        self.player_sus_routing_or_rampaging[ui_id] = su; --Note: this only contains rampaging units if the user turned on the option treat_end_rampage_like_rally
                    end;
                end;
            end
        );

        local was_added_now;
        local gave_unit_to_ai = false;

        for ui_id, su in next, self.player_sus_routing_or_rampaging do
            local unit = su.unit;
            if su.aca_ai_controlled then
                self.player_sus_routing_or_rampaging[ui_id] = nil;   --back with the AI another way: no longer waiting here
            elseif not su.aca_ai_overridden and not is_routing_or_dead(unit, false) and unit:is_controllable() then
                was_added_now = self:add_to_ai(su, false, true);
                self.player_sus_routing_or_rampaging[ui_id] = nil;
                gave_unit_to_ai = gave_unit_to_ai or was_added_now;
            end;
        end;

        if gave_unit_to_ai then
            self:setup_or_update_ai(); --refresh the AI so it immediately takes control of the unit instead of waiting
        end;
    end;
    
end;

---@param use_selected_units boolean if false, it will use the reverse selection instead
---@param is_non_ui_context? boolean [opt=false]
function auto_combat_ai:user_set_ai_selection(use_selected_units, is_non_ui_context)

    --don't proceed until we're in a callback context
    if not is_non_ui_context then
        bm:callback(aca_util.guarded("aca_user_set_ai_selection", function() self:user_set_ai_selection(use_selected_units, true) end), 0, "aca_user_set_ai_selection");
        return;
    end;

    self:check_for_transformations_and_summons(); --call this first, even though we're clearing it below, so that it's already marked as finished

    self.ai_should_control_future_units = false;

    --assume all are included at first, then
    --set to false later if one isn't included.
    local all_are_included = true;

    self:clear_all_exclusions();

    --copy self.ai_list and temporarily mark sus for processing
    local former_ai_list = {};
    if self.ai_list then
        for i = 1, #self.ai_list do
            local cur_su = self.ai_list[i];
            former_ai_list[i] = cur_su;
            cur_su.aca_not_yet_processed = true; --this should be set back to nil by the end of this function
        end;
    end;

    self.ai_list = {};

    local tmp_optimizer = aca_util.for_each_accessible_unit_card(
        function(uic_card, card_id)
            local ui_id = card_id;

            local included = tostring(uic_card:CurrentState()):lower():find("selected");
            if not use_selected_units then
                included = not included;
            end;

            if not included then
                all_are_included = false;
            end;

            local sunit = self:force_find_su_with_id(ui_id);

            if sunit then

                if included then
                    self:add_to_ai(sunit, true, false); --this calls self:remove_pend
                else
                    --this only clears units with accessible cards. The loop through former_ai_list is responsible for any others
                    --(like troops that withdrew during a survival battle, perhaps)

                    --We need to ensure some variables are nil and add an exclusion, so we call remove_from_ai
                    --(If it had never been given to the ai, that's ok)
                    self:remove_from_ai(sunit, true, false);
                end;

                sunit.aca_not_yet_processed = nil;

            else
                --self:debug("Warning. In user_set_ai_selection, an sunit wasn't found, so we're ignoring it. It might be one of those single-digit unit cards without a unit?");
            end;
        end
    );

    --Handle any units that need to be removed from the AI but that no longer have accessible unit cards
    for i = 1, #former_ai_list do
        local cur_su = former_ai_list[i];
        if cur_su.aca_not_yet_processed then
            self:remove_from_ai(cur_su, true, true);
            cur_su.aca_not_yet_processed = nil;
        end;
    end;

    self.ai_should_control_future_units = (all_are_included and config.extend_control_if_all_selected) or ((not use_selected_units) and config.extend_control_if_reverse_selected);

    auto_combat_ai:setup_or_update_ai(tmp_optimizer);
    self:remember_kept_units();

    --[[
    local mode_str;
    if #self.ai_list > 0 or self.ai_should_control_future_units then
        
        --determine mode_str
        if self.ai_should_control_future_units then
            if all_are_included then
                mode_str = SPECTATOR_MODE_STRING;
            --No Lord Mode Check, for simplicity
            elseif #self.ai_list == 0 then
                mode_str = REINFORCEMENT_MODE_STRING;
            end;
        end;

        if not mode_str then
            mode_str = tostring(#self.ai_list).. " unit(s) under AI control";

            if self.ai_should_control_future_units then
                mode_str = mode_str..", plus reinforcements.";
            end;
        end;

    else
        mode_str = "Auto Combat AI OFF.";
    end;
    ]]--

end;


-----------------------------------------------------------------


function auto_combat_ai:setup_button_to_enable_ai()

    require_pancake_libs("aca_battlemod_button_ext");

    self.button_ai = battlemod_button_ext:add_battle_order_button("aca_button_ai",
                                                                  false,
                                                                  "ui/templates/square_medium_button_toggle");

    if not self.button_ai then
        aca_out("Warning! Could not set up the Auto Combat AI button.");
        return; --deliberately prevent the below button-related functions from being created.
    end;

    -- Auto Combat AI (T162): the button had no tooltip, and a player took the army abilities star
    -- next to it for the AI button (Workshop, 02/12).
    pcall(function()
        local key = "auto_combat_ai_ui_ai_button";
        local tooltip = "Auto Combat AI: give the selected units to the AI, or take them back; with nothing selected, the whole army. (The star next to it only switches the army abilities.)";
        pcall(function() require_pancake_libs("aca_i18n"); end);
        local i18n = rawget(_G, "aca_i18n") or aca_i18n;
        local t = i18n and i18n.text and i18n.text(key);
        if type(t) == "string" and t ~= "" and t ~= key then tooltip = t; end;
        self.button_ai:SetTooltipText(tooltip, true);
    end);

    self:set_ai_icon_for(self.button_ai, false);

    ---@param selection_has_ai_controlled_unit boolean
    ---@param any_unit_is_selected boolean
    ---@param has_only_override_units boolean
    function auto_combat_ai:set_ai_button_state(selection_has_ai_controlled_unit, any_unit_is_selected, has_only_override_units)

        if any_unit_is_selected then

            if selection_has_ai_controlled_unit then

                self.button_ai:SetState("selected");

                if self.button_has_override_image then
                    self:set_ai_icon_for(self.button_ai, false);
                    self.button_has_override_image = false;      
                end;

            elseif has_only_override_units then
                
                self.button_ai:SetState("selected");

                if not self.button_has_override_image then
                    self:set_ai_icon_for(self.button_ai, true);
                    self.button_has_override_image = true;
                end;

            else

                self.button_ai:SetState("active");

                if self.button_has_override_image then
                    self:set_ai_icon_for(self.button_ai, false);
                    self.button_has_override_image = false;
                end;

            end;

        else

            self.button_ai:SetState("inactive");

            if self.button_has_override_image then
                self:set_ai_icon_for(self.button_ai, false);
                self.button_has_override_image = false;
            end;

        end;

    end;

    ---@param tmp_optimizer? table<string, boolean> only useful if for_each_accessible_unit_card was called immediately prior
    function auto_combat_ai:update_ai_button_state(tmp_optimizer)

        local selected_ui_ids = {}; --set by get_selection_information
        local all_are_selected,
              has_player_controlled_unit,
              has_ai_controlled_unit,
              has_only_override_units,
              tmp_optimizer = self:get_selection_information(selected_ui_ids);

        local has_any_selection = #selected_ui_ids > 0;

        self:set_ai_button_state(has_ai_controlled_unit, has_any_selection, has_only_override_units);

    end;

    aca_bm_ext.extend_bm_for_aca();

    bm:aca_add_listener_for_selections(
        "aca_respond_to_selections",
        function(unit, is_selected)    --this could get called whether a unit is selected or deselected
                                       --(it can get called multiple times if multiple units are selected/deselected)
            self:update_ai_button_state();
        end
    );

    core:add_listener(
        "aca_battlemod_button_ai",
        "ComponentLClickUp",
        function(context) return context.string == "aca_button_ai"; end,
        function()
            bm:callback(
                aca_util.guarded("aca_button_ai_pressed_callback", function()
                    self:toggle_ai_for_selected_units();
                end),
                0,
                "aca_button_ai_pressed_callback"
            );
        end,
        true
    );

    self:set_ai_button_state(false, true, false); --set the initial state: a click gives the whole army

end;

-----------------------------------------------------------------

---@return boolean
function auto_combat_ai:can_use_mod_commands()
    local can_use = false;
    
    if self.current_phase >= aca_util.DEPLOYMENT and self.current_phase < aca_util.COMPLETE then
        can_use = not bm:is_any_cutscene_running();
    end;

    return can_use;
end;

-----------------------------------------------------------------
--config must be loaded before any hotkey listeners are added
-----------------------------------------------------------------

function auto_combat_ai:add_hotkey_listener_for_set_ai_selection(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_main_selection_method",
        config.hotkey_for_set_ai_selection,
        "camera_bookmark_save0",
        function()
            if self:can_use_mod_commands() then
                self:user_set_ai_selection(true);
            end;
        end
    );
end;

function auto_combat_ai:add_hotkey_listener_for_set_reverse_selection(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_reverse_selection_method",
        config.hotkey_for_set_reverse_selection,
        "camera_bookmark_save1",
        function()
            if self:can_use_mod_commands() then
                self:user_set_ai_selection(false);
            end;
        end
    );
end;

function auto_combat_ai:add_hotkey_listener_for_unit_responses(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_sound_listener",
        config.hotkey_for_unit_responses,
        "camera_bookmark_save2",
        function()
            bm:callback(
                aca_util.guarded("aca_unit_responses_toggle", function()
                    local cur_volume = bm:get_volume(VOLUME_TYPE_VO);
                    if cur_volume > 0 then
                        self.original_volume = cur_volume; --in case the user changes the volume mid-battle
                        self.unit_responses_turned_off_by_mod = true;
                        if bm:is_any_cutscene_running() then --this situation isn't allowed by can_use_mod_commands() anyway, but just to be sure
                            self.mute_after_cutscene = true;
                        else
                            bm:set_volume(VOLUME_TYPE_VO, 0);
                        end;
                    else
                        self.unit_responses_turned_off_by_mod = false;
                        bm:set_volume(VOLUME_TYPE_VO, self.original_volume);
                    end;
                end),
                0
            );
        end
    );
end;

function auto_combat_ai:add_hotkey_listener_for_controlled_summons(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_summons_listener",
        config.hotkey_for_controlled_summons,
        "camera_bookmark_save3",
        function()
            if self:can_use_mod_commands() then
                if not self.auto_summon_ai then
                    self.auto_summon_ai = true;
                else
                    self.auto_summon_ai = false;
                end;
            end;
        end
    );
end;

function auto_combat_ai:manage_auto_controlled_rallying_processes()
    if self:can_use_mod_commands() then
        if self.auto_rally_ai then
            self.player_sus_routing_or_rampaging = {};
            bm:callback(aca_util.guarded("aca_rout_and_rally_check_initial", function() self:rout_and_rally_check() end), 0, "aca_rout_and_rally_check_initial");
            bm:repeat_callback(aca_util.guarded("aca_rout_and_rally_check_repeating", function() self:rout_and_rally_check() end), 2900, "aca_rout_and_rally_check_repeating");
        else
            self.auto_rally_ai = false;
            bm:remove_process("aca_rout_and_rally_check_initial");
            bm:remove_process("aca_rout_and_rally_check_repeating");
            self.player_sus_routing_or_rampaging = {};
        end;
    end;
end;

function auto_combat_ai:add_hotkey_listener_for_controlled_rallying(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_rout_and_rally_listener",
        config.hotkey_for_controlled_rallying,
        "camera_bookmark_save4",
        function()
            self.auto_rally_ai = not self.auto_rally_ai;
            if self.current_phase >= aca_util.DEPLOYED then
                self:manage_auto_controlled_rallying_processes();
            end;
        end
    );
end;

function auto_combat_ai:add_hotkey_listener_to_toggle_ai_for_selection(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_hotkey_to_toggle_ai_for_selection",
        config.hotkey_to_toggle_ai_for_selection,
        "camera_bookmark_save5",
        function()
            if self:can_use_mod_commands() then
                bm:callback(aca_util.guarded("auto_combat_ai_toggle_selected", function() self:toggle_ai_for_selected_units(); end), 0, "auto_combat_ai_toggle_selected");
            end;
        end
    );
end;

function auto_combat_ai:add_hotkey_listener_to_override_ai(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_hotkey_to_override_ai",
        config.hotkey_to_override_ai,
        "camera_bookmark_save6",
        function()
            if self:can_use_mod_commands() then
                bm:callback(aca_util.guarded("auto_combat_ai_override_ai", function() self:override_ai_for_selected_units(); end), 0, "auto_combat_ai_override_ai");
            end;
        end
    );
end;

-- T255 (auto_combat_ai_tactics_camera.lua)
function auto_combat_ai:add_hotkey_listener_for_spectator_camera(remove_prev)
    aca_util.add_configured_hotkey_listener(
        remove_prev,
        "aca_hotkey_for_spectator_camera",
        config.hotkey_for_spectator_camera,
        "camera_bookmark_save7",
        function()
            if self.current_phase >= aca_util.DEPLOYED and self:can_use_mod_commands() then
                aca_camera.set(not aca_camera.on);
            end;
        end
    );
end;

-- T309 (auto_combat_ai_tactics_order.lua)
function auto_combat_ai:add_hotkey_listener_for_army_order(remove_prev)
    aca_util.add_configured_hotkey_listener(remove_prev, "aca_hotkey_for_army_order", config.hotkey_for_army_order, "camera_bookmark_save8",
        function() aca_order.click(); end);
end;

-- T310 (auto_combat_ai_tactics_abilities.lua)
function auto_combat_ai:add_hotkey_listener_for_ai_spells(remove_prev)
    aca_util.add_configured_hotkey_listener(remove_prev, "aca_hotkey_for_ai_spells", config.hotkey_for_ai_spells, "camera_bookmark_save9",
        function() aca_abilities.toggle_spells(); end);
end;

--config must be loaded before any hotkey listeners are added
---@param remove_prev boolean set this to true to remove any previous listeners if this is not the first time calling this function
function auto_combat_ai:add_all_configured_hotkeys(remove_prev)

    self:add_hotkey_listener_for_set_ai_selection(remove_prev);
    self:add_hotkey_listener_for_set_reverse_selection(remove_prev);
    self:add_hotkey_listener_for_unit_responses(remove_prev);
    self:add_hotkey_listener_for_controlled_summons(remove_prev);
    self:add_hotkey_listener_for_controlled_rallying(remove_prev);
    self:add_hotkey_listener_to_toggle_ai_for_selection(remove_prev);
    self:add_hotkey_listener_to_override_ai(remove_prev);
    self:add_hotkey_listener_for_spectator_camera(remove_prev);
    self:add_hotkey_listener_for_army_order(remove_prev);
    self:add_hotkey_listener_for_ai_spells(remove_prev);

end;

-----------------------------------------------------------------

-- T130, starting mode "LAST": what the player kept for himself, remembered from battle to battle in the game's
-- registry. By unit type and number, because a unit has another id in the next battle; the lord by his role.
local KEPT_UNITS = "auto_combat_ai_kept_units";
local function kept_key(unit) return unit:is_commanding_unit() and "LORD" or tostring(unit:type()); end;

--called after every change made by the player, so that the last one is what the next battle starts with
function auto_combat_ai:remember_kept_units()
    if config.start_with_units_given_to_AI ~= "LAST" then return; end;
    local kept, any_given = "", false;
    aca_util.for_each_unit_in_player_army(function(unit)
        local su = bm:get_scriptunit_for_unit(unit);
        if su and (su.aca_ai_controlled or su.aca_ai_overridden) or self.units_waiting_for_control[tostring(unit:unique_ui_id())] then
            any_given = true;
        elseif not unit:is_routing() and not is_shattered_or_dead(unit) then   -- a unit the AI lost is not one he kept
            kept = kept .. kept_key(unit) .. ";";
        end;
    end);
    core:svr_save_registry_string(KEPT_UNITS, any_given and "GIVEN;" .. kept or "NONE");
end;

--shortcut: only the units there at the start; an army that comes in later all goes to the AI, change it if players ask
---@return boolean any_given false: the AI had no unit, or no battle is remembered yet
function auto_combat_ai:exclude_remembered_units()
    local saved, kept = tostring(core:svr_load_registry_string(KEPT_UNITS)), {};
    if string.sub(saved, 1, 6) ~= "GIVEN;" then return false; end;
    for key in string.gmatch(string.sub(saved, 7), "[^;]+") do kept[key] = (kept[key] or 0) + 1; end;
    aca_util.for_each_unit_in_player_army(function(unit)
        local key = kept_key(unit);
        if (kept[key] or 0) > 0 then
            kept[key] = kept[key] - 1;
            self:add_exclusion_by_id(tostring(unit:unique_ui_id()));
        end;
    end);
    return true;
end;

--should only be called through handle_config_starting_mode
---@param is_non_ui_context boolean
function auto_combat_ai:_execute_config_starting_mode(is_non_ui_context)

    local mode_str;

    self.ai_should_control_future_units = true;

    if config.start_with_units_given_to_AI == "REINFORCEMENTS" then

        local local_ids = self.starting_army_ids;
        if local_ids then
            for i = 1, #local_ids do
                self:add_exclusion_by_id(local_ids[i]);
            end;
        end;
        mode_str = REINFORCEMENT_MODE_STRING;

    elseif config.start_with_units_given_to_AI == "ALL_BUT_LORD" then

        if self.general_ui_id then
            self:add_exclusion_by_id(self.general_ui_id);
        end;
        mode_str = LORD_MODE_STRING;

    elseif config.start_with_units_given_to_AI == "LAST" then

        self.ai_should_control_future_units = self:exclude_remembered_units();

    else

        mode_str = SPECTATOR_MODE_STRING;

    end;

    self:check_should_control_all(is_non_ui_context);

end;

---@param old_unit battle_unit
---@param new_unit battle_unit
function auto_combat_ai:respond_to_transformation(old_unit, new_unit)
    --local old_ui_id = tostring(old_unit:unique_ui_id());
    local old_su = bm:get_scriptunit_for_unit(old_unit);

    if old_su then
        local old_id = tostring(old_su.unit:unique_ui_id());
        local new_su = self:get_or_create_new_player_su(new_unit, true);
        local new_id = tostring(new_unit:unique_ui_id());
        if old_su.aca_ai_controlled then

            self:remove_from_ai(old_su, false, true);

            if not new_su.aca_ai_controlled and not new_su.aca_ai_overridden then
                --since this didn't fix dragon transformation model loss (why not?), just always pend so that it builds in a delay
                --if new_unit:is_controllable() then
                --    local was_added_now = self:add_to_ai(new_su, false, false); --this is an automatic process (should it be considered one, though?)
                --else
                    self:clear_exclusion_by_id(new_id);
                    self:pend_for_later(new_su, false); --this is an automatic process (should it be considered one, though?)
                --end;
            end;

            self:setup_or_update_ai(); --do this to clear the old unit

        else

            if self:is_excluded_id(old_id) then
                self:add_exclusion_by_id(new_id);
                self:clear_exclusion_by_id(old_id);
            end;
            
            if self.units_overridden[old_id] then
                --transfer the override to the new unit, but reset the timestamps (so effectively create a new override)
                self:create_override_for(new_su, new_id);
                self:end_override_for(old_su, old_id);
            end;

        end;
    else
        --This shouldn't ever happen. If it somehow does, maybe treat it like a summoned unit
        aca_out("Warning: no script unit was created for the newly transformed unit of type "..tostring(new_unit:type()));
        self:get_or_create_new_player_su(new_unit);
    end;
end;

--this must be called from a non-UI context (a callback context works)
---@param is_non_ui_context boolean
function auto_combat_ai:handle_config_starting_mode(is_non_ui_context)

    if not self.starting_mode_already_handled then

        if config.start_with_units_given_to_AI then

            if not self:can_use_mod_commands() then
                
                if not self.starting_mode_watch_already_set then
                    self.starting_mode_watch_already_set = true;
                    bm:watch(
                        function()   -- T234: the condition runs in the game's timers too
                            local ok, can = pcall(function() return self:can_use_mod_commands(); end);
                            return ok and can;
                        end,
                        0, --no delay after watch condition is met
                        aca_util.guarded("aca_starting_mode", function() self:_execute_config_starting_mode(true); end)
                    );
                end;

                --later code still sets self.starting_mode_already_handled = true

            else

                self:_execute_config_starting_mode(is_non_ui_context);

            end;

        end;

        self.starting_mode_already_handled = true;
    end;
end;

--we're now allowing siege battles based on positive feedback from testing
function auto_combat_ai:is_disallowed_fortified_siege_battle()
    return not config.enable_during_walled_siege_battles and bm:is_siege_battle() and not tostring(bm:battle_type()):find("unfortified") and not config.aca_enable_siege_BUGS;
end;

function auto_combat_ai:chasing_config_forbids_firing()
    return config.chasing_channel == "beta_without_firing" or config.chasing_channel == "current_without_firing" or config.chasing_channel == "original_without_firing";
end;

--T286: "current" uses the same script as "beta" (more fleeing enemies killed after victory); only "original" keeps the older one
function auto_combat_ai:chasing_config_wants_original()
    return config.chasing_channel == "original" or config.chasing_channel == "original_without_firing";
end;

function auto_combat_ai:handle_chasing_script_from_config()

    local prev_chasing_script = self.chasing_script_to_use;

    --TOCONSIDER: Should the newer script only be allowed in bm:battle_type() ~= "land_normal" and/or "land_ambush"? Others?
    if self:chasing_config_wants_original() then
        self.chasing_script_to_use = aca_chasing_orig;
    else --also catches anything odd the user might have entered
        self.chasing_script_to_use = aca_chasing;
    end;

    if not self.chasing_script_to_use then
        aca_out("ERROR: Unable to load the script for chasing channel "..tostring(config.chasing_channel));
    end;

    if auto_combat_ai.current_phase >= aca_util.MOCK_VICTORY_COUNTDOWN then

        if prev_chasing_script and prev_chasing_script ~= self.chasing_script_to_use then
            prev_chasing_script:clear_chasing_callbacks();
        end;

        if self.chasing_script_to_use and self.chasing_script_to_use ~= prev_chasing_script then    
            self.chasing_script_to_use:start_chasing_mode();
        end;
    end;

end;

---@param is_first_time boolean
function auto_combat_ai:do_full_config_load(is_first_time)
    local config_log_msg;

    config, config_log_msg = aca_config_manager:load_config();

    if not self:is_disallowed_fortified_siege_battle() then

        if config_log_msg then
            --this provides some kind of visual indication of an error in the config file
            --it should appear whether or not the config file asks for no popup messages
            common.advice(config_log_msg); --this should be ok even if the log msg is long, since the advisor can scroll
        end;

        self:add_all_configured_hotkeys(not is_first_time);

        if is_first_time then

            --note that all chasing scripts are required if the user has MCT, because MCT allows users to switch between them
            --  TOCONSIDER: is ^ that necessary?
            local mct_enabled = get_mct and is_function(get_mct);
            local use_original_chasing = self:chasing_config_wants_original();

            if not use_original_chasing or mct_enabled then
                require_pancake_libs("aca_chasing_pancake");
            end;
            
            if use_original_chasing or mct_enabled then
                require_pancake_libs("aca_chasing_original");
            end;
        end;

        self:handle_chasing_script_from_config();

    end;

end;

function auto_combat_ai:phase_prebattle()

    self.current_phase = aca_util.PREBATTLE;

    self:do_full_config_load(true);

    if self:is_disallowed_fortified_siege_battle() then
        aca_out("Auto Combat AI is currently disabled in siege battles. Auto Combat AI setup is canceled.");
        return;
    end;

    --process some config settings (see also _execute_config_starting_mode)
    self.auto_rally_ai = config.start_with_auto_controlled_rallying;
    self.auto_summon_ai = config.start_with_auto_controlled_summons;
    
    self.original_volume = bm:get_volume(VOLUME_TYPE_VO);
    if self.original_volume <= 0 then
        self.original_volume = 100;
    end;

    self:note_starting_army();

    self:cache_initial_ui_stuff();

    if config.add_button_to_enable_ai then
        self:setup_button_to_enable_ai();
    end;

    modder_API_uc_manager:register_mod(
        this_mod_key,
        function (list_of_ui_ids)
            auto_combat_ai:set_ai_enabled(list_of_ui_ids, false, false);
            for i = 1, #list_of_ui_ids do
                auto_combat_ai:add_exclusion_by_id(list_of_ui_ids[i]);
            end;
        end
    );

    core:add_listener(
        "aca_cutscene_ended_listener",
        "ScriptEventBattleCutsceneEnded",
        true,
        function()
            if #self.ai_list > 0 then

                --force the AI to refresh
                if self.player_ai then
                    self.player_ai:remove_sunits(self.ai_list);
                end;
                bm:callback(aca_util.guarded("aca_refresh_ai", function() self:setup_or_update_ai(); end), 0, "aca_refresh_ai");
                
            end;
        end,
        true
    );

    ------------------------------------------------------------------------------------------------------------------------------- 
    --TOCONSIDER: perhaps try again to implement smart volume handling?
    --The user can turn off the volume for unit responses using this mod,
    --but cutscenes also rely on that volume type, so re-enable volume for cutscenes only
    bm:repeat_callback(
        aca_util.guarded("aca_om_response_volume_check", function()

            if self.unit_responses_turned_off_by_mod then
                local cur_volume = bm:get_volume(VOLUME_TYPE_VO);
                if bm:is_any_cutscene_running() then

                    --turn on the volume, if necessary
                    if cur_volume < 1 then
                        bm:set_volume(VOLUME_TYPE_VO, self.original_volume);
                    end;

                    self.mute_after_cutscene = true;

                elseif self.mute_after_cutscene then
                    --turn off the volume
                    if cur_volume > 0 then
                        bm:set_volume(VOLUME_TYPE_VO, 0);
                    end;
                end;
            end;
        end),
        200,
        "aca_om_response_volume_check"
    );

    ------------------------------------------------------------------------------------------------------------------------------- 

    aca_transform_manager:setup_and_start();

    bm:register_phase_change_callback("Deployment", function() auto_combat_ai:phase_deployment() end);
    bm:register_phase_change_callback("Deployed", function() auto_combat_ai:phase_deployed() end);
    bm:register_phase_change_callback("VictoryCountdown", function() auto_combat_ai:phase_victorycountdown(); end);
    bm:register_phase_change_callback("Complete", function() auto_combat_ai:phase_complete(); end);

    self:listen_to_mct();

end;

-- handle config changes mid-battle
function auto_combat_ai:listen_to_mct()

    core:add_listener(
        "aca_MCT_Finalized_listener",
        "MctOptionSettingFinalized",
        true,
        function(context)

            --local mct = context:mct();
            local mct_mod = context:mod();
            if mct_mod:get_key() == this_mod_key then

                local mct_option = context:option();
                local option_key = mct_option:get_key();
                local finalized_setting = context:setting();

                local old_never_control_magic_setting = config.never_control_magic_users;
                
                --handle options that don't just directly transfer from MCT to file settings
                if finalized_setting == "no" then
                    config[option_key] = false;
                else
                    config[option_key] = finalized_setting;
                end;
                if option_key == "seconds_idle_before_override_ends" and is_number(finalized_setting) then
                    config[option_key] = finalized_setting * 1000;   --kept in ms, as when the config is loaded
                end;
                
                if option_key == "option_which_config" then
                    auto_combat_ai:do_full_config_load(false);
                    
                    if config.never_control_magic_users and not old_never_control_magic_setting then
                        auto_combat_ai:remove_current_magic_users_from_current_ai_control();
                    end;

                    auto_combat_ai:update_ui_ai_indicators(nil);

                elseif option_key == "add_button_to_enable_ai"
                    or option_key == "start_with_units_given_to_AI" 
                    or option_key == "start_with_auto_controlled_summons" 
                    or option_key == "start_with_auto_controlled_rallying" then
                    --These setting changes won't take effect until the next battle, as the section tooltip states

                elseif option_key == "chasing_channel" then

                    auto_combat_ai:handle_chasing_script_from_config();

                elseif option_key == "allies_are_expendable" then
                    --TOCONSIDER: nothing needed for the current implementations, except perhaps reset_chasing_callbacks

                elseif option_key == "hotkey_for_set_ai_selection" then
                    auto_combat_ai:add_hotkey_listener_for_set_ai_selection(true);

                elseif option_key == "hotkey_for_set_reverse_selection" then
                    auto_combat_ai:add_hotkey_listener_for_set_reverse_selection(true);
                    
                elseif option_key == "hotkey_for_unit_responses" then
                    auto_combat_ai:add_hotkey_listener_for_unit_responses(true);

                elseif option_key == "hotkey_for_controlled_summons" then
                    auto_combat_ai:add_hotkey_listener_for_controlled_summons(true);

                elseif option_key == "hotkey_for_controlled_rallying" then
                    auto_combat_ai:add_hotkey_listener_for_controlled_rallying(true);

                elseif option_key == "hotkey_to_toggle_ai_for_selection" then
                    auto_combat_ai:add_hotkey_listener_to_toggle_ai_for_selection(true);

                elseif option_key == "hotkey_to_override_ai" then
                    auto_combat_ai:add_hotkey_listener_to_override_ai(true);

                elseif option_key == "hotkey_for_spectator_camera" then
                    auto_combat_ai:add_hotkey_listener_for_spectator_camera(true);

                elseif option_key == "hotkey_for_army_order" then
                    auto_combat_ai:add_hotkey_listener_for_army_order(true);

                elseif option_key == "hotkey_for_ai_spells" then
                    auto_combat_ai:add_hotkey_listener_for_ai_spells(true);

                elseif option_key == "unit_card_opacity_for_ai"
                    or option_key == "unit_card_opacity_for_overrides"
                    or option_key == "show_ai_icon_on_unit_card"
                    or option_key == "hide_unit_card_notifications_if_ai_controlled" then

                    auto_combat_ai:update_ui_ai_indicators(nil);

                elseif option_key == "never_control_magic_users" then

                    if config.never_control_magic_users and not old_never_control_magic_setting then
                        auto_combat_ai:remove_current_magic_users_from_current_ai_control();
                    end;

                    --don't use never_control_magic_users to set prevent_AUTOMATIC_control_of_magic_users here, because
                    --it can get messy if the user is changing settings in an arbitrary order
                    --just check both settings when needed

                end;

                --the tactics and abilities modules keep their own copy of these options
                if option_key == "option_which_config" or option_key == "army_abilities" or option_key == "ai_spells"
                    or option_key == "auto_start_battle" or string.sub(option_key, 1, 8) == "tactics_" then
                    --they give orders to units: not from inside this listener (as for the AI button)
                    bm:callback(aca_util.guarded("aca_tactics_options", function() aca_tactics.options_changed(); end), 0, "aca_tactics_options");
                    bm:callback(aca_util.guarded("aca_abilities_options", function() aca_abilities.options_changed(); end), 0, "aca_abilities_options");
                end;

            end;
        end,
        true
    );

end;

-- Once per player (the game's registry remembers it): the battle after the first one won with the AI asks for a
-- thumbs-up during its deployment. Most players never go back to the Workshop page by themselves. Not at the victory
-- itself: at full speed that phase lasts one second, then the results hide the advisor (seen in the game, 23/12).
local THUMBS_UP = "auto_combat_ai_thumbs_up";

function auto_combat_ai:phase_deployment()

    self.current_phase = aca_util.DEPLOYMENT;

    -- T119 (rejected 15/12): giving the units only when the battle starts lets the player place them
    -- (vanguard too), but lost time on the bench (cavalry 394 s against 353 s, mixed 442 s against
    -- 398 s, 73/96 kept against 81/96): the AI uses the deployment phase.
    self:handle_config_starting_mode(true); --this is a non-UI context, so it's like a callback context

    requests_auto_combat_ai:add_transformation_callback(
        "aca_transformation_listener",
        function(old_unit, new_unit)
            self:respond_to_transformation(old_unit, new_unit);
        end
    );

    aca_util.guarded("thumbs_up_ask", function()
        if core:svr_load_registry_string(THUMBS_UP) ~= "won" then return; end;
        core:svr_save_registry_string(THUMBS_UP, "asked");
        require_pancake_libs("aca_i18n");
        bm:queue_advisor(aca_i18n.text("auto_combat_ai_ui_thumbs_up"), 15000, true);   -- the game's own advice waits 15 s
    end)();

end;

function auto_combat_ai:phase_deployed()

    self.current_phase = aca_util.DEPLOYED;

    self:handle_config_starting_mode(true); --this is a non-UI context, so it's like a callback context

    bm:repeat_callback(aca_util.guarded("reinforcement_check", function() self:reinforcement_check(true) end), 1700);
    self:manage_auto_controlled_rallying_processes();

end;

--TOCONSIDER:  What is the current behavior when we've won except for undead, daemonic, or unbreakable (assuming the whole army isn't unbreakable)
--TOCONSIDER:  now that I can reliably detect unbreakable, undead, and daemonic, can I pull in code from AI General 2? or start chasing early? Or write my own?
--            perhaps sort friendlies by time-to-target (or time-to-firing) and re-assign those furthest to a chasing algorithm while regular AI planner takes care of the rest? 


function auto_combat_ai:phase_victorycountdown()

    self.current_phase = aca_util.VICTORY_COUNTDOWN;
    self:switch_from_ai_planner_to_unit_controllers();

    if self.chasing_script_to_use then
        self.chasing_script_to_use:start_chasing_mode();
    else
        aca_out("ERROR: could not find a chasing script to run");
    end;

    aca_util.guarded("thumbs_up_won", function()
        if #self.ai_list == 0 or bm:victorious_alliance() ~= bm:get_player_alliance_num() or core:svr_load_registry_string(THUMBS_UP) == "asked" then return; end;
        core:svr_save_registry_string(THUMBS_UP, "won");
    end)();

end;

function auto_combat_ai:phase_complete()

    self.current_phase = aca_util.COMPLETE;
    if bm.aca_clear_listeners_for_selections then bm:aca_clear_listeners_for_selections(); end;   --only with the AI button
    if self.unit_responses_turned_off_by_mod then   --the player's own voice volume, not left at 0 after the battle
        self.unit_responses_turned_off_by_mod = false;
        if bm:get_volume(VOLUME_TYPE_VO) < 1 then bm:set_volume(VOLUME_TYPE_VO, self.original_volume); end;
    end;

end;

function auto_combat_ai:remove_current_magic_users_from_current_ai_control()

    local some_were_removed = false;

    aca_util.for_each_unit_in_player_army(
        function(cur_unit, player_army, unit_index)
            if cur_unit:can_use_magic() and not is_shattered_or_dead(cur_unit) then
                local su = bm:get_scriptunit_for_unit(cur_unit);
                if su then
                    self:remove_from_ai(su, false, false);
                    some_were_removed = true;
                --else
                    --no need to worry about it, because it must not be under Auto Combat AI's control
                end;
            end;
        end
    );

    if some_were_removed then
        self:setup_or_update_ai();
    end;
end;

bm:register_phase_change_callback("PrebattleWeather", function() auto_combat_ai:phase_prebattle() end);
--other phases are registered in PrebattleWeather. That makes it easier to disable this mod based on configuration
