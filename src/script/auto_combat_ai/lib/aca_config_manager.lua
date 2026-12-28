--------------------------------------------------------
--Handles the loading of MCT and config file changes
--To set up MCT, see mct/settings/aca_pancake_settings.lua
--To set up the config file, see aca_config_writer.lua
--------------------------------------------------------

require("aca_config_loader"); --this file needs to be somewhere in package.path (if the file is in this same folder, it works)

local this_mod_key = "auto_combat_ai";

---@param msg any
local function pancm_out(msg)
    out(" >>> Auto Combat AI Config Manager >>> "..tostring(msg));
end;

aca_config_manager = {
    mct_local_reference = nil,
};

core:add_listener(
    "aca_mct_init_listener",
    "MctInitialized",
    true,
    function(context)

        aca_config_manager.mct_local_reference = context:mct();

        --TOCONSIDER: How likely is the following scenario: If we already have loaded configuration from the file and weren't supposed to,
        --       provide some kind of visual indication that the MCT settings are being ignored

    end,
    true
);

--
--note that the MctOptionSettingFinalized listener is in aca_iii_main.lua
--

function aca_config_manager:get_this_mod_key()
    return this_mod_key;
end;

function aca_config_manager:try_to_get_MCT()
    
    local mct_to_return = nil;

    --self.mct_local_reference will be nil unitl the MctInitialized event
    --we don't want to do anything with an uninitialized mct
    if self.mct_local_reference then
        if is_function(get_mct) then
            mct_to_return = get_mct();
            self.mct_local_reference = mct_to_return;
        else
            mct_to_return = self.mct_local_reference;
        end;
    end;
    
    return mct_to_return;
end;


---@return table default_config
function aca_config_manager:create_config_table_with_defaults()

    local default_config = {

        --popup_msg_duration = 0,   --TOCONSIDER: popup_msg_duration is intentionally not included in the config for III.
                                    --      I left it in this script for now in case I need to revert to this.
                                    --      Eventually, though, popup support should probably be removed.

        add_button_to_enable_ai = true,        
        start_with_units_given_to_AI = false,

        extend_control_if_all_selected = true,
        extend_control_if_reverse_selected = true,

        start_with_auto_controlled_rallying = nil,
        start_with_auto_controlled_summons = nil,
        spectator_camera = false,           -- T255

        chasing_channel = "current",
        allies_are_expendable = false,

        hotkey_for_set_ai_selection = true,
        hotkey_for_set_reverse_selection = true,
        hotkey_for_unit_responses = true,
        hotkey_for_controlled_summons = true,
        hotkey_for_controlled_rallying = true,
        treat_end_rampage_like_rally = false,
        hotkey_to_toggle_ai_for_selection = true,

        hotkey_to_override_ai = true,
        hotkey_for_spectator_camera = true,
        seconds_for_initial_override = 5,
        seconds_idle_before_override_ends = 2,

        unit_card_opacity_for_ai = 150,
        unit_card_opacity_for_overrides = 255,
        show_ai_icon_on_unit_card = true,
        hide_unit_card_notifications_if_ai_controlled = true,

        prevent_AUTOMATIC_control_of = "--",
        never_control_magic_users = nil,

        enable_during_walled_siege_battles = true,

        preset = "custom",                  -- MCT preset (it only sets the other options in the panel)

        -- Auto Combat AI tactics module (auto_combat_ai_tactics.lua)
        tactics_mode = "assist",            -- "assist" | "plan" | "off"
        tactics_in_field = true,
        tactics_in_defence = true,
        tactics_build_defences = true,   -- 1.3.0: towers and barricades in a settlement defence
        tactics_protect_heroes = true,
        tactics_cavalry_cycle = true,   -- was tactics_cycle_charge in 1.0.0 (off): renamed so MCT does not keep that saved value
        tactics_withdraw_rest = false,  -- badly hurt cavalry/monsters rest behind the army (was tactics_withdraw_hurt, on in 1.1.3-1.1.4)
        tactics_spare_own_men = false,  -- T265, field battles: shots at an enemy we fight go to another target
        tactics_siege_idle_seconds = 8,
        tactics_field_idle_seconds = 20,
        tactics_write_log = false,
        army_abilities = "whole_army",      -- "whole_army" | "always" | "off"
        ai_spells = "all",                  -- "all" | "no_damage" | "no_winds" | "none" (T241, T256)


        --for the user's configuration convenience, in case they forget to put things in ""
        REINFORCEMENTS = "REINFORCEMENTS",
        reinforcements = "REINFORCEMENTS",
        ALL = "ALL",
        all = "ALL",
        ALL_BUT_LORD = "ALL_BUT_LORD",
        all_but_lord = "ALL_BUT_LORD",
        LAST = "LAST",
        last = "LAST",
        NO = false,
        no = false,
        FALSE = false,
        TRUE = true,
        beta = "beta",
        BETA = "beta",
        beta_without_firing = "beta_without_firing",
        current = "current",
        CURRENT = "current",
        current_without_firing = "current_without_firing",
        original = "original",
        ORIGINAL = "original",
        original_without_firing = "original_without_firing"
    };

    return default_config;

end;


--TOCONSIDER: if you update this, be sure to also update the MctOptionSettingFinalized listener
function aca_config_manager:unpack_config_from_mct(mct, my_mod, config)
    local config_log_msg = nil;

    if not config then
        config = self:create_config_table_with_defaults();
    end;

    local all_options = my_mod:get_options();
    for k, v in next, all_options do
        local finalized_setting = v:get_finalized_setting();

        --handle options that don't just directly transfer from MCT to file settings
        if finalized_setting == "no" then
            config[k] = false;
        else
            config[k] = finalized_setting;
        end;
    end;

    return config, config_log_msg;
    
end;

---@param config table
---@return table config
---@return string config_type
---@return string config_log_msg
function aca_config_manager:try_loading_config_from_mct(config)

    local config_type, config_log_msg = nil, nil;

    local mct = self:try_to_get_MCT();

    if mct then
        local mct_for_aca = mct:get_mod_by_key(this_mod_key);

        if mct_for_aca then

            local option_which_config = mct_for_aca:get_option_by_key("option_which_config");
            config_type = option_which_config:get_finalized_setting(); --"mct", "file", or "original" (shouldn't be nil here, but theoretically could be)

            if config_type == "mct" then
                config, config_log_msg = self:unpack_config_from_mct(mct, mct_for_aca, config);
            end;

        else
            --config_type = nil;
        end;
    else
        --config_type = nil;
    end;

    return config, config_type, config_log_msg;

end;

--this function is a modified version of CA's core_object:load_mods() in lib_core.lua
---@param config table
---@return table, string
function aca_config_manager:try_loading_lazy_config(config)

    local config_log_msg;

    local file_str = common.filesystem_lookup("/script/auto_combat_ai_lazy_config/", "*.lua");
    
    for filename in string.gmatch(file_str, '([^,]+)') do

        local success, file_found, msg;

        success, file_found, msg, config = aca_config_loader.load_file_from_packfile(filename, config);

        if (not file_found) or (not success) then
            --note: The file theoretically should be at least found, since we used common.filesystem_lookup,
            --      but perhaps permissions were wonky or something?

            if not config_log_msg then
                config_log_msg = "";
            end;

            config_log_msg = config_log_msg
                                .."One of your lazy_config_mods, "..filename..", could not be completely read.\n"
                                .."There might be an error in it.\n"
                                .."Loaded as much as could be read up to the error, which was:\n"
                                ..tostring(msg)
                                .."\n";
        else
            pancm_out("Lazy_config_mod "..filename.." was loaded.");
        end;
    end;

    --[[
    pancm_out("Default config changed by lazy config is: ");
    for k, v in next, config do
        pancm_out(tostring(k).." = "..tostring(v));
    end;
    ]]--

    return config, config_log_msg;

end;

---@param config table
---@return table config
---@return string config_log_msg
function aca_config_manager:try_loading_config_from_file(config)

    local success, file_found, msg;
    local config_log_msg;

    local config_filename_and_path = "./mod_config/auto_combat_ai_config.txt";

    success, file_found, msg, config = aca_config_loader.load_file(config_filename_and_path, config);

    if not file_found then
        --This might be a common, intentional use case, so don't provide a visual dialog
        pancm_out("No config file found (or it was invalid syntax); using default values.");
    else
        if not success then
            config_log_msg = "The config file could not be completely read. There might be an error in it.\n"
                            .."Loaded as much as could be read up to the error, which was:\n"
                            ..tostring(msg)
                            .."\n";
            pancm_out(config_log_msg);
            --config_log_msg is also used further below
        else
            pancm_out("Config file ("..config_filename_and_path..") was loaded.");
        end;
    end;

    return config, config_log_msg;
end;

---@function convert_to_ms
---@desc This function can be called after you have the config environment set or loaded from the file (or with any table)
--       converts seconds to milliseconds, rounded to the nearest 100 milliseconds
--       negative and non-numeric values (except false) are converted to nil
--@p value to convert
--@p true_is_allowed is optional. It will leave a value of true unconverted
--@return the converted value
local function convert_to_ms(value, true_is_allowed)

    if value then
        if true_is_allowed and value == true then
            --leave value as is
        elseif not is_number(value) or value < 0 then
            value = nil;
        else
            --convert to milliseconds, rounded to nearest 100 milliseconds
            value = math.floor(math.floor(value * 10 + 0.5) * 100 + 0.5);
        end;
    end;

    return value;
end;

---@param config table
---@return table config
function aca_config_manager:_extra_config_processing(config)
    if is_string(config.start_with_units_given_to_AI) then
        config.start_with_units_given_to_AI = string.upper(config.start_with_units_given_to_AI);
    end;

    if config.start_with_units_given_to_AI == "FALSE" then
        config.start_with_units_given_to_AI = false;
    elseif (config.start_with_units_given_to_AI == true) or (config.start_with_units_given_to_AI == "TRUE") then
        config.start_with_units_given_to_AI = "ALL";
    end;

    if is_string(config.chasing_channel) then
        config.chasing_channel = string.lower(config.chasing_channel);
    else
        config.chasing_channel = "current";
    end;

    if not is_number(config.unit_card_opacity_for_ai) or config.unit_card_opacity_for_ai < 0 then
        config.unit_card_opacity_for_ai = 0;
    elseif config.unit_card_opacity_for_ai > 255 then
        config.unit_card_opacity_for_ai = 255;
    end;

    if not is_number(config.unit_card_opacity_for_overrides) or config.unit_card_opacity_for_overrides < 0 then
        config.unit_card_opacity_for_overrides = 0;
    elseif config.unit_card_opacity_for_overrides > 255 then
        config.unit_card_opacity_for_overrides = 255;
    end;

    --since this is compared to os.clock, which is in seconds, DON'T convert_to_ms for seconds_for_initial_override
    if not is_number(config.seconds_for_initial_override) then
        config.seconds_for_initial_override = 5;
    end;

    config.seconds_idle_before_override_ends = convert_to_ms(config.seconds_idle_before_override_ends, false);
    if not config.seconds_idle_before_override_ends then
        config.seconds_idle_before_override_ends = 2000;
    end;

    --make sure config.prevent_AUTOMATIC_control_of has an allowed value
    if config.prevent_AUTOMATIC_control_of ~= "single_entities_with_abilities"
        and config.prevent_AUTOMATIC_control_of ~= "any_with_abilities"
        and config.prevent_AUTOMATIC_control_of ~= "single_entities_with_abilities"
        and config.prevent_AUTOMATIC_control_of ~= "magic_users_only" then

            config.prevent_AUTOMATIC_control_of = "--";
    end;

    --Backwards compatibility for old config files that mistakenly say spellcaster instead of magic_user.
    --Some units with "spellcaster" in their description use bound spells, not Winds of Magic
    --AI General config values affect Winds of Magic users. They have no affect on "spellcasters" that don't use winds of magic.
    if config.never_control_spellcasters and config.never_control_magic_users == nil then
        config.never_control_magic_users = config.never_control_spellcasters;
    end;
    if config.prevent_AUTOMATIC_control_of_spellcasters and config.prevent_AUTOMATIC_control_of_magic_users == nil then
        config.prevent_AUTOMATIC_control_of_magic_users = config.prevent_AUTOMATIC_control_of_spellcasters;
    end;

    return config;
end;

---@return table config
---@return string config_log_msg
function aca_config_manager:load_config()

    local msg_lazy, msg_file, msg_mct;
    local config, config_type, config_log_msg;

    config = self:create_config_table_with_defaults();

    config, msg_lazy = self:try_loading_lazy_config(config);

    config, config_type, msg_mct = self:try_loading_config_from_mct(config);

    if config_type == "file" or config_type == nil then
        if config_type == nil then
            config_type = "file";
            --TOCONSIDER: watch for the mct initialized event and... tell the user that their load order is incorrect?
        end;
        config, msg_file = self:try_loading_config_from_file(config);

    elseif config_type == "original" then
        config = self:create_config_table_with_defaults(); --reset to defaults
    elseif config_type == "mct" then
        --config should already be set above using self:try_loading_config_from_mct
    end;

    --combine into one message, but watch out for nil values. The messages should already have \n at the end of each.
    if msg_lazy or msg_mct or msg_file then
        msg_lazy = msg_lazy or "";
        msg_mct = msg_mct or "";
        msg_file = msg_file or "";
        config_log_msg = tostring(msg_lazy)..tostring(msg_mct)..tostring(msg_file);
    else
        config_log_msg = nil;
    end;

    self:_extra_config_processing(config);

    return config, config_log_msg;
end;