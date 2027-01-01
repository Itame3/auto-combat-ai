local this_mod_key = "auto_combat_ai";

local mct = get_mct();
local mct_mod = mct:register_mod(this_mod_key);

-- Texts in the game's language (script/auto_combat_ai/lib/aca_i18n.lua, data generated from
-- i18n/*.tsv). They are set by script: MCT would otherwise read its automatic loc keys, and a
-- mod's .loc texts show in English whatever the game's language.
local L = function(key) return key; end;
local old_package_path = package and package.path;
pcall(function()
    package.path = "/script/auto_combat_ai/lib/?.lua;data/script/auto_combat_ai/lib/?.lua;" .. tostring(old_package_path or "");
    require("aca_i18n");
end);
if package then package.path = old_package_path; end;
if aca_i18n then L = aca_i18n.text; end;
mct_mod:set_title(L("mct_auto_combat_ai_title"));
mct_mod:set_description(L("mct_auto_combat_ai_description"));
-- Auto Combat AI is a fork of AI General 3 (paperpancake), itself based on AI General II
-- (Hambango, Decomposed). Our Workshop id is set here once the mod is published.
mct_mod:set_author("Auto Combat AI (fork of AI General 3: paperpancake / Hambango / Decomposed)");
-- shown in MCT's panel, so a player can tell which version he has
if is_function(mct_mod.set_version) then mct_mod:set_version("1.15.0"); end;
if is_function(mct_mod.set_main_image) then
    mct_mod:set_main_image("ui/auto_combat_ai/auto_combat_ai.png", 300, 300);
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section Helper functions
-------------------------------------------------------------------------------------------------------------------------------

local function file_exists(filename)
    -- see https://stackoverflow.com/a/4991602/1019330
    local f = io.open(filename,"r");
    if f ~= nil then io.close(f) return true; else return false; end;
end;

local function create_local_option(section_key, ...)
    local tmp = mct_mod:add_new_option(...);
    --tmp:set_local_only(true);

    if is_function(tmp.set_is_global) then
        tmp:set_is_global(true); --the settings will apply to all campaigns, not be changed for each one
    end;

    tmp:set_assigned_section(section_key);
    return tmp;
end;

local function create_configured_hotkey_dropdown(section_key, option_key, camera_bookmark_number, use_camera_bookmark_as_default)

    local new_dropdown = create_local_option(section_key, option_key, "dropdown");
    new_dropdown:add_dropdown_value("no", L("mct_auto_combat_ai_NO_HOTKEY_value_text"), L("mct_auto_combat_ai_NO_HOTKEY_value_tooltip"), false);

    if is_number(camera_bookmark_number) then

         --NOTE: camera_bookmark_save5 in English localization appears as "Save Camera Bookmark 6"
        local bookmark_key = "camera_bookmark_save"..tostring(camera_bookmark_number);
        local bookmark_loc = "shortcut_localisation_onscreen_"..bookmark_key;

        new_dropdown:add_dropdown_value(
            bookmark_key,
            bookmark_loc,
            L("mct_auto_combat_ai_SAVE_CAMERA_X_value_tooltip"),
            use_camera_bookmark_as_default
        );
    end;

    --add the script keys, like script_F2, etc
    local available_script_keys = {"F2", "shift_F2", "ctrl_F2", "F3", "shift_F3", "ctrl_F3", "F4", "shift_F4", "ctrl_F4"};
    for i = 1, #available_script_keys do
        local key = available_script_keys[i];
        new_dropdown:add_dropdown_value(
            "script_"..key,
            L("mct_auto_combat_ai_script_"..key.."_value_text"),
            L("mct_auto_combat_ai_script_"..key.."_value_tooltip") --this is wrapped in localized string to allow for empty strings
        );
    end;
    --the above for loop should be the localized equivalent of the following
    --[[
        new_dropdown:add_dropdown_value("script_F2", "F2", "");
        new_dropdown:add_dropdown_value("script_shift_F2", "Shift + F2", "");
        new_dropdown:add_dropdown_value("script_ctrl_F2", "Ctrl + F2", "");
        new_dropdown:add_dropdown_value("script_F3", "F3", "");
        new_dropdown:add_dropdown_value("script_shift_F3", "Shift + F3", "");
        new_dropdown:add_dropdown_value("script_ctrl_F3", "Ctrl + F3", "");
        new_dropdown:add_dropdown_value("script_F4", "F4", "");
        new_dropdown:add_dropdown_value("script_shift_F4", "Shift + F4", "");
        new_dropdown:add_dropdown_value("script_ctrl_F4", "Ctrl + F4", "");
        --should the examples use the full localisation key in the form [table]_[field]_[record_key]
    ]]--

    return new_dropdown;
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section Create sections
-------------------------------------------------------------------------------------------------------------------------------

--rename the default section
local default_section_title = L("mct_auto_combat_ai_section_configuration_source_title");
--local default_section_title_is_localized = true;

-- get_last_section() creates the "default" section if needed; get_section_by_key("default") wrote an
-- "ERROR!" with a traceback in MCT's log at every load (QA audit 17/12), no sections are added before this
local default_section = mct_mod.get_last_section and mct_mod:get_last_section() or nil;
if default_section and default_section.get_key and default_section:get_key() ~= "default" then default_section = nil; end;
if default_section then
    default_section:set_localised_text(default_section_title, true);
else
    default_section = mct_mod:add_new_section("default", default_section_title, true);
end;

local section_init = mct_mod:add_new_section("section_init", L("mct_auto_combat_ai_section_init_title"), true);
section_init:set_tooltip_text(L("mct_auto_combat_ai_section_only_changed_on_load"), true);

local section_chasing = mct_mod:add_new_section("section_chasing", L("mct_auto_combat_ai_section_chasing_title"), true);
section_chasing:set_tooltip_text(L("mct_auto_combat_ai_section_only_after_victory"), true);

local section_hotkeys = mct_mod:add_new_section("section_hotkeys", L("mct_auto_combat_ai_section_main_title"), true);

local section_ui_indicators = mct_mod:add_new_section("section_ui_indicators", L("mct_auto_combat_ai_section_ui_indicators_title"), true);

local section_misc = mct_mod:add_new_section("section_misc", L("mct_auto_combat_ai_section_misc_title"), true);

local section_tactics = mct_mod:add_new_section("section_tactics", L("mct_auto_combat_ai_section_tactics_title"), true);

mct_mod:set_section_sort_function("index_sort");
mct_mod:set_option_sort_function_for_all_sections("index_sort");

-------------------------------------------------------------------------------------------------------------------------------
--- @section default section (renamed to "Configuration Source")
-------------------------------------------------------------------------------------------------------------------------------

local option_which_config = create_local_option("default", "option_which_config", "dropdown");
option_which_config:add_dropdown_value("mct", L("mct_auto_combat_ai_MCT_value_text"), L("mct_auto_combat_ai_MCT_value_tooltip"));
option_which_config:add_dropdown_value("file", L("mct_auto_combat_ai_FILE_value_text"), L("mct_auto_combat_ai_FILE_value_tooltip"));
option_which_config:add_dropdown_value("original", L("mct_auto_combat_ai_DEFAULT_SETTINGS_value_text"), L("mct_auto_combat_ai_DEFAULT_SETTINGS_value_tooltip"));

if file_exists("./mod_config/auto_combat_ai_config.txt") then
    option_which_config:set_default_value("file");
else
    option_which_config:set_default_value("mct");
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section section_init Startup Settings
-------------------------------------------------------------------------------------------------------------------------------

local enable_during_walled_siege_battles = create_local_option("section_init", "enable_during_walled_siege_battles", "checkbox");
enable_during_walled_siege_battles:set_default_value(true);

local start_with_units_given_to_AI = create_local_option("section_init", "start_with_units_given_to_AI", "dropdown");
start_with_units_given_to_AI:add_dropdown_value("no", L("mct_auto_combat_ai_NO_UNITS_value_text"), L("mct_auto_combat_ai_NO_UNITS_value_tooltip"), true);
start_with_units_given_to_AI:add_dropdown_value("ALL", L("mct_auto_combat_ai_ALL_value_text"), L("mct_auto_combat_ai_ALL_value_tooltip"), false);
start_with_units_given_to_AI:add_dropdown_value("ALL_BUT_LORD", L("mct_auto_combat_ai_ALL_BUT_LORD_value_text"), L("mct_auto_combat_ai_ALL_BUT_LORD_value_tooltip"), false);
start_with_units_given_to_AI:add_dropdown_value("REINFORCEMENTS", L("mct_auto_combat_ai_REINFORCEMENTS_value_text"), L("mct_auto_combat_ai_REINFORCEMENTS_value_tooltip"), false);
start_with_units_given_to_AI:add_dropdown_value("LAST", L("mct_auto_combat_ai_LAST_value_text"), L("mct_auto_combat_ai_LAST_value_tooltip"), false);

local start_with_auto_controlled_summons = create_local_option("section_init", "start_with_auto_controlled_summons", "checkbox");
start_with_auto_controlled_summons:set_default_value(false);

local start_with_auto_controlled_rallying = create_local_option("section_init", "start_with_auto_controlled_rallying", "checkbox");
start_with_auto_controlled_rallying:set_default_value(false);

local auto_start_battle = create_local_option("section_init", "auto_start_battle", "checkbox");
auto_start_battle:set_default_value(false);

local spectator_camera = create_local_option("section_init", "spectator_camera", "checkbox");
spectator_camera:set_default_value(false);

local add_button_to_enable_ai = create_local_option("section_init", "add_button_to_enable_ai", "checkbox");
add_button_to_enable_ai:set_default_value(true);

-------------------------------------------------------------------------------------------------------------------------------
--- @section End-of-battle chasing
-------------------------------------------------------------------------------------------------------------------------------
local chasing_channel = create_local_option("section_chasing", "chasing_channel", "dropdown");
chasing_channel:add_dropdown_value("beta", L("mct_auto_combat_ai_BETA_value_text"), L("mct_auto_combat_ai_BETA_value_tooltip"), false);
chasing_channel:add_dropdown_value("current", L("mct_auto_combat_ai_CURRENT_value_text"), L("mct_auto_combat_ai_CURRENT_value_tooltip"), true);
chasing_channel:add_dropdown_value("original", L("mct_auto_combat_ai_ORIGINAL_value_text"), L("mct_auto_combat_ai_ORIGINAL_value_tooltip"), false);
chasing_channel:add_dropdown_value("beta_without_firing", L("mct_auto_combat_ai_BETA_WITHOUT_FIRING_value_text"), L("mct_auto_combat_ai_BETA_WITHOUT_FIRING_value_tooltip"), false);
chasing_channel:add_dropdown_value("current_without_firing", L("mct_auto_combat_ai_CURRENT_WITHOUT_FIRING_value_text"), L("mct_auto_combat_ai_CURRENT_WITHOUT_FIRING_value_tooltip"), false);
chasing_channel:add_dropdown_value("original_without_firing", L("mct_auto_combat_ai_ORIGINAL_WITHOUT_FIRING_value_text"), L("mct_auto_combat_ai_ORIGINAL_WITHOUT_FIRING_value_tooltip"), false);

local allies_are_expendable = create_local_option("section_chasing", "allies_are_expendable", "checkbox");
allies_are_expendable:set_default_value(false);

-------------------------------------------------------------------------------------------------------------------------------
--- @section Main Hotkeys
-------------------------------------------------------------------------------------------------------------------------------

local hotkey_for_set_ai_selection = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_set_ai_selection", 0, true);
local hotkey_for_set_reverse_selection = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_set_reverse_selection", 1, true);
local hotkey_for_unit_responses = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_unit_responses", 2, true);
local hotkey_for_controlled_summons = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_controlled_summons", 3, true);
local hotkey_for_controlled_rallying = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_controlled_rallying", 4, true);

local treat_end_rampage_like_rally = create_local_option("section_hotkeys", "treat_end_rampage_like_rally", "checkbox");
treat_end_rampage_like_rally:set_default_value(false);

local hotkey_to_toggle_ai_for_selection = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_to_toggle_ai_for_selection", 5, true);
local hotkey_to_override_ai = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_to_override_ai", 6, true);
local hotkey_for_spectator_camera = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_spectator_camera", 7, true);
local hotkey_for_army_order = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_army_order", 8, true);
local hotkey_for_ai_spells = create_configured_hotkey_dropdown("section_hotkeys", "hotkey_for_ai_spells", 9, true);

local seconds_for_initial_override = create_local_option("section_hotkeys", "seconds_for_initial_override", "slider");
seconds_for_initial_override:slider_set_min_max(3, 10);
seconds_for_initial_override:slider_set_precision(1);
seconds_for_initial_override:set_default_value(5.0);
seconds_for_initial_override:slider_set_step_size(0.5, 1);

local seconds_idle_before_override_ends = create_local_option("section_hotkeys", "seconds_idle_before_override_ends", "slider");
seconds_idle_before_override_ends:slider_set_min_max(0.5, 120);
seconds_idle_before_override_ends:slider_set_precision(1);
seconds_idle_before_override_ends:set_default_value(2.0);
seconds_idle_before_override_ends:slider_set_step_size(0.5, 1);

-------------------------------------------------------------------------------------------------------------------------------
--- @section section_misc
-------------------------------------------------------------------------------------------------------------------------------

--show_unit_card_indicator_when_ai_controlled has now been split up and replaced by several related options below

local unit_card_opacity_for_ai = create_local_option("section_ui_indicators", "unit_card_opacity_for_ai", "slider");
unit_card_opacity_for_ai:slider_set_min_max(0, 255);
unit_card_opacity_for_ai:slider_set_precision(0);
unit_card_opacity_for_ai:set_default_value(150);
unit_card_opacity_for_ai:slider_set_step_size(10, 0);

local unit_card_opacity_for_overrides = create_local_option("section_ui_indicators", "unit_card_opacity_for_overrides", "slider");
unit_card_opacity_for_overrides:slider_set_min_max(0, 255);
unit_card_opacity_for_overrides:slider_set_precision(0);
unit_card_opacity_for_overrides:set_default_value(255);
unit_card_opacity_for_overrides:slider_set_step_size(10, 0);

local show_ai_icon_on_unit_card = create_local_option("section_ui_indicators", "show_ai_icon_on_unit_card", "checkbox");
show_ai_icon_on_unit_card:set_default_value(true);

local hide_unit_card_notifications_if_ai_controlled = create_local_option("section_ui_indicators", "hide_unit_card_notifications_if_ai_controlled", "checkbox");
hide_unit_card_notifications_if_ai_controlled:set_default_value(true);

local extend_control_if_all_selected = create_local_option("section_misc", "extend_control_if_all_selected", "checkbox");
extend_control_if_all_selected:set_default_value(true);

local extend_control_if_reverse_selected = create_local_option("section_misc", "extend_control_if_reverse_selected", "checkbox");
extend_control_if_reverse_selected:set_default_value(true);

local prevent_AUTOMATIC_control_of = create_local_option("section_misc", "prevent_AUTOMATIC_control_of", "dropdown");
prevent_AUTOMATIC_control_of:add_dropdown_value("--", L("mct_auto_combat_ai_PREVENT_AUTOMATIC_CONTROL_DASH_DASH_value_text"), L("mct_auto_combat_ai_PREVENT_AUTOMATIC_CONTROL_DASH_DASH_value_tooltip"), true);
prevent_AUTOMATIC_control_of:add_dropdown_value("single_entities_with_abilities", L("mct_auto_combat_ai_SINGLE_ENTITIES_WITH_ABILITIES_value_text"), L("mct_auto_combat_ai_SINGLE_ENTITIES_WITH_ABILITIES_value_tooltip"), false);
prevent_AUTOMATIC_control_of:add_dropdown_value("any_with_abilities", L("mct_auto_combat_ai_ANY_WITH_ABILITIES_value_text"), L("mct_auto_combat_ai_ANY_WITH_ABILITIES_value_tooltip"), false);
prevent_AUTOMATIC_control_of:add_dropdown_value("magic_users_only", L("mct_auto_combat_ai_MAGIC_USERS_ONLY_value_text"), L("mct_auto_combat_ai_MAGIC_USERS_ONLY_value_tooltip"), false);

local prevent_AUTOMATIC_control_of_magic_users = create_local_option("section_misc", "prevent_AUTOMATIC_control_of_magic_users", "checkbox");
prevent_AUTOMATIC_control_of_magic_users:set_default_value(false);

local never_control_magic_users = create_local_option("section_misc", "never_control_magic_users", "checkbox");
never_control_magic_users:set_default_value(false);

-------------------------------------------------------------------------------------------------------------------------------
--- @section section_tactics (Auto Combat AI's own tactics module, auto_combat_ai_tactics.lua)
-------------------------------------------------------------------------------------------------------------------------------

local tactics_mode = create_local_option("section_tactics", "tactics_mode", "dropdown");
tactics_mode:add_dropdown_value("assist", L("mct_auto_combat_ai_TACTICS_ASSIST_value_text"), L("mct_auto_combat_ai_TACTICS_ASSIST_value_tooltip"), true);
tactics_mode:add_dropdown_value("plan", L("mct_auto_combat_ai_TACTICS_PLAN_value_text"), L("mct_auto_combat_ai_TACTICS_PLAN_value_tooltip"), false);
tactics_mode:add_dropdown_value("off", L("mct_auto_combat_ai_TACTICS_OFF_value_text"), L("mct_auto_combat_ai_TACTICS_OFF_value_tooltip"), false);

local tactics_in_field = create_local_option("section_tactics", "tactics_in_field", "checkbox");
tactics_in_field:set_default_value(true);

local tactics_in_defence = create_local_option("section_tactics", "tactics_in_defence", "checkbox");
tactics_in_defence:set_default_value(true);

local tactics_build_defences = create_local_option("section_tactics", "tactics_build_defences", "checkbox");
tactics_build_defences:set_default_value(true);

local tactics_protect_heroes = create_local_option("section_tactics", "tactics_protect_heroes", "checkbox");
tactics_protect_heroes:set_default_value(true);

-- key renamed in 1.1.1 (was tactics_cycle_charge, off in 1.0.0): MCT saves every global option's value,
-- so the old key kept 1.0.0's "off" for players who updated, instead of the new default
local tactics_cavalry_cycle = create_local_option("section_tactics", "tactics_cavalry_cycle", "checkbox");
tactics_cavalry_cycle:set_default_value(true);

-- in no preset: a choice between fewer friendly fire losses and the measured best (T265)
local tactics_spare_own_men = create_local_option("section_tactics", "tactics_spare_own_men", "checkbox");
tactics_spare_own_men:set_default_value(false);

local tactics_siege_idle_seconds = create_local_option("section_tactics", "tactics_siege_idle_seconds", "slider");
tactics_siege_idle_seconds:slider_set_min_max(4, 30);
tactics_siege_idle_seconds:slider_set_precision(0);
tactics_siege_idle_seconds:set_default_value(8);
tactics_siege_idle_seconds:slider_set_step_size(1, 0);

local tactics_field_idle_seconds = create_local_option("section_tactics", "tactics_field_idle_seconds", "slider");
tactics_field_idle_seconds:slider_set_min_max(8, 60);
tactics_field_idle_seconds:slider_set_precision(0);
tactics_field_idle_seconds:set_default_value(20);
tactics_field_idle_seconds:slider_set_step_size(1, 0);

local army_abilities = create_local_option("section_tactics", "army_abilities", "dropdown");
army_abilities:add_dropdown_value("whole_army", L("mct_auto_combat_ai_ARMY_ABILITIES_WHOLE_ARMY_value_text"), L("mct_auto_combat_ai_ARMY_ABILITIES_WHOLE_ARMY_value_tooltip"), true);
army_abilities:add_dropdown_value("always", L("mct_auto_combat_ai_ARMY_ABILITIES_ALWAYS_value_text"), L("mct_auto_combat_ai_ARMY_ABILITIES_ALWAYS_value_tooltip"), false);
army_abilities:add_dropdown_value("off", L("mct_auto_combat_ai_ARMY_ABILITIES_OFF_value_text"), L("mct_auto_combat_ai_ARMY_ABILITIES_OFF_value_tooltip"), false);

local ai_spells = create_local_option("section_tactics", "ai_spells", "dropdown");
ai_spells:add_dropdown_value("all", L("mct_auto_combat_ai_AI_SPELLS_ALL_value_text"), L("mct_auto_combat_ai_AI_SPELLS_ALL_value_tooltip"), true);
ai_spells:add_dropdown_value("no_damage", L("mct_auto_combat_ai_AI_SPELLS_NO_DAMAGE_value_text"), L("mct_auto_combat_ai_AI_SPELLS_NO_DAMAGE_value_tooltip"), false);
ai_spells:add_dropdown_value("no_winds", L("mct_auto_combat_ai_AI_SPELLS_NO_WINDS_value_text"), L("mct_auto_combat_ai_AI_SPELLS_NO_WINDS_value_tooltip"), false);
ai_spells:add_dropdown_value("none", L("mct_auto_combat_ai_AI_SPELLS_NONE_value_text"), L("mct_auto_combat_ai_AI_SPELLS_NONE_value_tooltip"), false);

local tactics_write_log = create_local_option("section_tactics", "tactics_write_log", "checkbox");
tactics_write_log:set_default_value(false);

-------------------------------------------------------------------------------------------------------------------------------
--- @section Presets (Auto Combat AI): one choice sets every option below; they can still be changed afterwards
-------------------------------------------------------------------------------------------------------------------------------

local PRESETS = {
    -- everything automatic: the AI gets the whole army (lord, reinforcements, summons, rallying
    -- units), uses the army abilities, and every proven tactic is on
    full_auto = {
        start_with_units_given_to_AI = "ALL",
        start_with_auto_controlled_summons = true,
        start_with_auto_controlled_rallying = true,
        never_control_magic_users = false,
        prevent_AUTOMATIC_control_of = "--",
        prevent_AUTOMATIC_control_of_magic_users = false,
        extend_control_if_all_selected = true,
        extend_control_if_reverse_selected = true,
        enable_during_walled_siege_battles = true,
        tactics_mode = "assist",
        tactics_cavalry_cycle = true,
        tactics_in_field = true,
        tactics_in_defence = true,
        tactics_build_defences = true,
        tactics_protect_heroes = true,
        army_abilities = "always",
    },
    -- the AI fights with the troops; the player keeps the lord, the heroes with abilities
    -- (spells, buffs) and the army abilities
    semi_auto = {
        start_with_units_given_to_AI = "ALL_BUT_LORD",
        start_with_auto_controlled_summons = true,
        start_with_auto_controlled_rallying = true,
        never_control_magic_users = false,
        prevent_AUTOMATIC_control_of = "single_entities_with_abilities",
        prevent_AUTOMATIC_control_of_magic_users = false,
        tactics_mode = "assist",
        tactics_in_field = true,
        tactics_in_defence = true,
        tactics_build_defences = true,
        tactics_protect_heroes = true,
        army_abilities = "off",
    },
    -- the player decides which units the AI gets (button, hotkeys); the AI helps them
    assist = {
        start_with_units_given_to_AI = "no",
        start_with_auto_controlled_summons = false,
        start_with_auto_controlled_rallying = false,
        prevent_AUTOMATIC_control_of = "--",
        tactics_mode = "assist",
        tactics_in_field = true,
        tactics_in_defence = true,
        tactics_build_defences = true,
        tactics_protect_heroes = true,
        army_abilities = "whole_army",
    },
};

local preset = create_local_option("default", "preset", "dropdown");
preset:add_dropdown_value("custom", L("mct_auto_combat_ai_PRESET_CUSTOM_value_text"), L("mct_auto_combat_ai_PRESET_CUSTOM_value_tooltip"), true);
preset:add_dropdown_value("full_auto", L("mct_auto_combat_ai_PRESET_FULL_AUTO_value_text"), L("mct_auto_combat_ai_PRESET_FULL_AUTO_value_tooltip"), false);
preset:add_dropdown_value("semi_auto", L("mct_auto_combat_ai_PRESET_SEMI_AUTO_value_text"), L("mct_auto_combat_ai_PRESET_SEMI_AUTO_value_tooltip"), false);
preset:add_dropdown_value("assist", L("mct_auto_combat_ai_PRESET_ASSIST_value_text"), L("mct_auto_combat_ai_PRESET_ASSIST_value_tooltip"), false);

-- Choosing a preset sets the other options (shown at once in the panel, saved with them).
preset:add_option_set_callback(
    function(context)
        local values = PRESETS[context:setting()];
        if not values then return; end;   -- "custom": the options stay as they are
        for key, value in pairs(values) do
            local option = mct_mod:get_option_by_key(key);
            if option then
                pcall(function() option:set_selected_setting(value); end);
            end;
        end;
    end,
    true
);

-------------------------------------------------------------------------------------------------------------------------------
--- @section Option texts in the game's language
-------------------------------------------------------------------------------------------------------------------------------

for key, option in pairs(mct_mod:get_options()) do
    local text_key = "mct_auto_combat_ai_" .. key .. "_text";
    local text = L(text_key);
    if text ~= text_key then option:set_text(text); end;
    local tooltip_key = "mct_auto_combat_ai_" .. key .. "_tooltip";
    local tooltip = L(tooltip_key);
    if tooltip ~= tooltip_key then option:set_tooltip_text(tooltip); end;
end;

-- T219: on the campaign map this file runs before the game texts can be read (bench 10/12: the
-- language probe reads empty at script load, "Victoire " at the first tick), so every text above
-- is English there. At the first tick, put them into the game's language: MCT keeps them in its
-- fields and reads them only when it draws the panel.
local function retranslate_texts()
    if not (aca_i18n and aca_i18n.retranslate) or aca_i18n.language() == "en" then return; end;
    local changed = 0;
    -- R counts the texts it puts into the game's language: the log line below tells whether MCT's
    -- fields (_text, _values... read back here, measured 10/12) still have these names
    local function R(s) local t = aca_i18n.retranslate(s); if t ~= s then changed = changed + 1; end; return t; end;
    local ok, err = pcall(function()
        pcall(function() mct_mod:set_title(R(mct_mod._title)); mct_mod:set_description(R(mct_mod._description)); end);
        for _, section in ipairs({ default_section, section_init, section_chasing, section_hotkeys,
                                   section_ui_indicators, section_misc, section_tactics }) do
            pcall(function()
                if section._text then section:set_localised_text(R(section._text), true); end;
                if section._tooltip_text then section:set_tooltip_text(R(section._tooltip_text), true); end;
            end);
        end;
        for _, option in pairs(mct_mod:get_options()) do
            pcall(function()
                if option._text then option:set_text(R(option._text)); end;
                if option._tooltip_text then option:set_tooltip_text(R(option._tooltip_text)); end;
                for _, value in ipairs(option._values or {}) do value.text, value.tt = R(value.text), R(value.tt); end;
            end);
        end;
    end);
    if out then pcall(out, "Auto Combat AI: " .. tostring(changed) .. " MCT texts put into language "
        .. tostring(aca_i18n.lang) .. (ok and "" or (", error: " .. tostring(err)))); end;
end;
if aca_i18n and aca_i18n.lang == nil then
    core:add_listener("aca_retranslate_mct_texts", "FirstTickAfterWorldCreated", true, retranslate_texts, false);
end;

-------------------------------------------------------------------------------------------------------------------------------
--- @section MCT Listeners
-------------------------------------------------------------------------------------------------------------------------------

local function set_enabled_for_all_options(should_enable)
    local should_lock = not should_enable;

    local options_table = mct_mod:get_options();
    for k, current_option in next, options_table do
        if k ~= "option_which_config" then
            --current_option:set_uic_locked(should_lock);
            current_option:set_uic_visibility(should_enable);
        end;
    end;

    --this only collapses the section in the June 2022 version of MCT. It doesn't hide the UI elements
    for _, section in ipairs({ section_init, section_chasing, section_hotkeys, section_ui_indicators, section_misc, section_tactics }) do
        section:set_visibility(should_enable);
    end;
end;

local function update_my_option_states(option_which_config)
    local config_choice = option_which_config:get_selected_setting();
    local show_most_options = (config_choice == "mct");
    set_enabled_for_all_options(show_most_options);
end;

option_which_config:add_option_set_callback(
    function(option)
        update_my_option_states(option);
    end
);

core:add_listener(
    "mct_populated_enable_check_for_"..tostring(this_mod_key),
    "MctPanelPopulated",
    function(context) return context:mod():get_key() == this_mod_key end,
    function(context)

        --context:mod():get_option_by_key("option_which_config");
        update_my_option_states(option_which_config);

    end,
    true
);
