package.path = "/script/auto_combat_ai/lib/?.lua;" .. package.path;
require("aca_config_loader");

local aca_default_config_text = 
[[
-- Anything that starts with a -- is a comment.
-- Comments are just notes to yourself. They don't do anything.
-- You can add, change, or delete comments all you'd like.
-- I put my comments above or on the line they refer to.

----------------------------------------------------------------------------------------------
-- Do you want the button on the buttom bar for adding or removing AI control?
-- Yes? Set this to true. No? Set this to false.
-- You can still use the hotkeys even without the button.

add_button_to_enable_ai = true


----------------------------------------------------------------------------------------------
-- Should some of your units be given to Auto Combat AI at the start of every battle?
--
-- If no, set the option below to false
--
-- To give all of your units to Auto Combat AI at the start of every battle, including reinforcements, set this to "ALL"
--      This is like selecting none of your units pressing the reverse AI selection.
--
-- To give all except one lord to Auto Combat AI at the start of every battle, set this to "ALL_BUT_LORD"
--      This is like selecting your first lord and pressing the reverse AI selection.
--
-- To give only reinforcements and summons to Auto Combat AI at the start of every battle, set this to "REINFORCEMENTS"
--      This is like selecting all of your units and pressing the reverse AI selection.
--      Note: This mod is not as robust as using the game's built-in check boxes for giving
--            supporting armies to Auto Combat AI, but this mod does allow you to change unit control during the battle

-- To start as in your last battle, set this to "LAST"
--      The units you kept stay with you, by type and number; new unit types go to Auto Combat AI.

start_with_units_given_to_AI = false


----------------------------------------------------------------------------------------------
-- If you give everything you currently have to Auto Combat AI, should this mod assume you want to
-- give reinforcements to Auto Combat AI as well?
-- Yes? Set this to true. No? Set this to false.

extend_control_if_all_selected = true


-- If you use the hotkey that gives everything except your selected units to Auto Combat AI, should
-- this mod assume you want to give reinforcements to Auto Combat AI as well?
-- Yes? Set this to true. No? Set this to false.

extend_control_if_reverse_selected = true


----------------------------------------------------------------------------------------------
-- By default, you have to press a hotkey to turn on auto-control for summoned and rallied units.
-- Change any of the following to true if you want the setting to be on at
-- the beginning of each battle. (You can still use the hotkey to turn it off and on.)
-- NOTE: start_with_auto_controlled_rallying affects ALL units that rally. If you only want
--       Auto Combat AI to control rallying units that were previously under AI control, leave this off.


start_with_auto_controlled_summons = false
start_with_auto_controlled_rallying = false


----------------------------------------------------------------------------------------------
-- Choose which script will control your units after victory is declared.
-- The game's AI planner doesn't chase routing enemies after victory, so all these are modder-created.
-- See the mod's discussion tab on Steam for more details.
-- The "current" channel uses the same script as "beta": it shares the fleeing enemies out between your units.
-- "original" keeps the older, simpler chase.
-- If you choose "original", you are opting out of any future changes (except for minor bug fixes).
-- Options:
--      chasing_channel = "beta"
--      chasing_channel = "current"
--      chasing_channel = "original"
--      chasing_channel = "beta_without_firing"              -- ^ similar to the counterparts above, but treat all units
--      chasing_channel = "current_without_firing"           -- ^ as melee and turn off "fire at will" (some insubordinate 
--      chasing_channel = "original_without_firing"          -- ^ fire-while-moving units might ignore this and fire anyway)

chasing_channel = "current"


----------------------------------------------------------------------------------------------
-- Newer chasing channels (see above) try to avoid friendly fire for your units. But
-- should friendly fire also be avoided for allies, even though they are
-- not controlled by the player? Or should they be expendable in friendly-fire considerations?
-- This setting only supports true or false (as of 03/2025)

allies_are_expendable = false


----------------------------------------------------------------------------------------------
-- These options allow you to change this mod's primary hotkeys or get rid of them altogether
-- You probably don't need to edit these unless you need them for another mod or you need
-- a lot of camera bookmark hotkeys and wish this mod didn't use so many.
-- Set these to true to use the hotkeys in the mods description ("Save Camera Bookmark 1", 2, 3, 4, 5, and 6)
-- Set any or all of these to false to not use it at all
-- Or you can set these to one of the allowed modding hotkeys (F2 to F4) like "script_shift_F2"

hotkey_for_set_ai_selection = true
hotkey_for_set_reverse_selection = true
hotkey_for_unit_responses = true
hotkey_for_controlled_summons = true
hotkey_for_controlled_rallying = true
hotkey_to_toggle_ai_for_selection = true


--Do you want this mod to think of units that stop rampaging as though they are rallying?
--If you set this to true, then the AI will automatically take control after rampaging, but ONLY IF
--you also have toggled on auto-controlled rallying using either the hotkey or this config's startup option.

treat_end_rampage_like_rally = false


-- This new hotkey will temporarily remove the selected units from the AI so that you can give orders
-- After the unit is idle for a few seconds, the unit will be returned to the AI's control

hotkey_to_override_ai = true


--if you use hotkey_to_override_ai for a unit, how many seconds should that unit be idle before Auto Combat AI takes control again?

seconds_for_initial_override = 5.0
seconds_idle_before_override_ends = 2.0


----------------------------------------------------------------------------------------------
-- When a unit is under Auto Combat AI's control, should the unit card visually change?
-- unit_card_opacity_for_ai and _for_overrides affects the unit card visibility. Set to 255 if you don't want it darker
-- show_ai_icon_on_unit_card puts a small icon at the bottom of the unit card
-- hide_unit_card_notifications_if_ai_controlled are for things like Zzz when idle or flashing if a unit is wavering

unit_card_opacity_for_ai = 150
unit_card_opacity_for_overrides = 255
show_ai_icon_on_unit_card = true
hide_unit_card_notifications_if_ai_controlled = true


----------------------------------------------------------------------------------------------
--This mod can sometimes automatically taking control of units, such as
--if you have it set to control reinforcements or rallying units.
--In those cases, do you want to prevent this mod from automatically taking control of ability users?
--You will still be able to give those units to Auto Combat AI using the button or hotkeys.
--Note that for this setting, spells ARE abilities, while passive abilities are NOT abilities.
--Options:
--      prevent_AUTOMATIC_control_of = "--"
--      prevent_AUTOMATIC_control_of = "single_entities_with_abilities"
--      prevent_AUTOMATIC_control_of = "any_with_abilities"
--      prevent_AUTOMATIC_control_of = "magic_users_only"

prevent_AUTOMATIC_control_of = "--"


-- If you don't want winds of magic users to be given to Auto Combat AI, even if you
-- accidentally try to use the button or hotkeys on a spellcaster, then set this to true.

never_control_magic_users = false


----------------------------------------------------------------------------------------------
-- Players of AI General 3 reported that it might sometimes cause a crash during walled siege battles
-- If you would like to disable this mod completely during walled siege battles, set this to false
-- The AI Planner comes with a warning that,
-- “It is not recommended to try and use ai planners during siege battles...”
-- Some players choose to use Auto Combat AI in siege battles anyway because they find it helpful.
-- Be aware that doing so is experimental.

enable_during_walled_siege_battles = true

]]

--Edited in June to read "magic_user" (formerly spellcaster)
--Edited in 07/2025 to remove the deprecated option for prevent_AUTOMATIC_control_of_magic_users, which is now part of the more general prevent_AUTOMATIC_control_of
local aca_2022_05_update_text = 
[[
----------------------------------------------------------------------------------------------
--        ******* New for 05/2022 *********
----------------------------------------------------------------------------------------------

-- Some settings for summoned units
hotkey_for_controlled_summons = true
start_with_auto_controlled_summons = false

----------------------------------------------------------------------------------------------
-- If you don't want winds of magic users to be given to Auto Combat AI, even if you
-- accidentally try to use the button or hotkeys on a spellcaster, then set this to true.

never_control_magic_users = false

]]

local aca_2022_10_update_text = 
[[
----------------------------------------------------------------------------------------------
--        ******* New for 10/2022 *********
----------------------------------------------------------------------------------------------
-- The old option for show_unit_card_indicator_when_ai_controlled is now ignored.
--          (I recommend you delete it in this file, above, to avoid confusion.)
-- The following options replace it, controling how unit cards change visually.
-- unit_card_opacity_for_ai and _for_overrides affects the unit card visibility. Set to 255 if you don't want it darker
-- show_ai_icon_on_unit_card puts a small icon at the bottom of the unit card
-- hide_unit_card_notifications_if_ai_controlled are for things like Zzz when idle or flashing if a unit is wavering

unit_card_opacity_for_ai = 150
unit_card_opacity_for_overrides = 255
show_ai_icon_on_unit_card = true
hide_unit_card_notifications_if_ai_controlled = true


----------------------------------------------------------------------------------------------
-- This new hotkey will temporarily remove the selected units from Auto Combat AI so that you can give orders
-- After the unit is idle for a few seconds, the unit will be returned to Auto Combat AI's control

hotkey_to_override_ai = true
seconds_for_initial_override = 5.0
seconds_idle_before_override_ends = 2.0

]]

local aca_2022_12_update_text = 
[[
----------------------------------------------------------------------------------------------
--        ******* New for 12/2022 *********
----------------------------------------------------------------------------------------------
-- Players of AI General 3 reported that it might sometimes cause a crash during walled siege battles
-- If you would like to disable this mod completely during walled siege battles, set this to false
-- The AI Planner comes with a warning that,
-- “It is not recommended to try and use ai planners during siege battles...”
-- Some players choose to use Auto Combat AI in siege battles anyway because they find it helpful.
-- Be aware that doing so is experimental.

enable_during_walled_siege_battles = true

]]

local aca_2025_03_update_text = 
[[
----------------------------------------------------------------------------------------------
--        ******* New for 03/2025 *********
----------------------------------------------------------------------------------------------
-- Choose which script will control your units after victory is declared.
-- The game's AI planner doesn't chase routing enemies after victory, so all these are modder-created.
-- See the mod's discussion tab on Steam for more details.
-- The "current" channel uses the same script as "beta": it shares the fleeing enemies out between your units.
-- "original" keeps the older, simpler chase.
-- If you choose "original", you are opting out of any future changes (except for minor bug fixes).
-- Options:
--      chasing_channel = "beta"
--      chasing_channel = "current"
--      chasing_channel = "original"
--      chasing_channel = "beta_without_firing"              -- ^ similar to the counterparts above, but treat all units
--      chasing_channel = "current_without_firing"           -- ^ as melee and turn off "fire at will" (some insubordinate 
--      chasing_channel = "original_without_firing"          -- ^ fire-while-moving units might ignore this and fire anyway)

chasing_channel = "current"


----------------------------------------------------------------------------------------------
-- Newer chasing channels (see above) try to avoid friendly fire for your units. But
-- should friendly fire also be avoided for allies, even though they are
-- not controlled by the player? Or should they be expendable in friendly-fire considerations?
-- This setting only supports true or false (as of 03/2025)

allies_are_expendable = false

]]

local aca_2025_07_update_text = 
[[
----------------------------------------------------------------------------------------------
--        ******* New for 07/2025 *********
----------------------------------------------------------------------------------------------
--Do you want this mod to think of units that stop rampaging as though they are rallying?
--If you set this to true, then the AI will automatically take control after rampaging, but ONLY IF
--you also have toggled on auto-controlled rallying using either the hotkey or this config's startup option.

treat_end_rampage_like_rally = false


----------------------------------------------------------------------------------------------
--This mod can sometimes automatically taking control of units, such as
--if you have it set to control reinforcements or rallying units.
--In those cases, do you want to prevent this mod from automatically taking control of ability users?
--You will still be able to give those units to Auto Combat AI using the button or hotkeys.
--Note that for this setting, spells ARE abilities, while passive abilities are NOT abilities.
--Options:
--      prevent_AUTOMATIC_control_of = "--"                                 --note that the old setting prevent_AUTOMATIC_control_of_magic_users can still apply
--      prevent_AUTOMATIC_control_of = "single_entities_with_abilities"
--      prevent_AUTOMATIC_control_of = "any_with_abilities"
--      prevent_AUTOMATIC_control_of = "magic_users_only"                   --This is redundant with the old setting of prevent_AUTOMATIC_control_of_magic_users.
--                                                                          --Either setting can prevent automatic control of magic users

prevent_AUTOMATIC_control_of = "--"

]]

local aca_2026_12_update_text =
[[
----------------------------------------------------------------------------------------------
--        ******* New for 12/2026: Auto Combat AI's own tactics *********
----------------------------------------------------------------------------------------------
-- Auto Combat AI helps the units you gave to the AI: idle or stuck units get an order, wounded
-- lords fall back, cavalry charges again...
--      tactics_mode = "assist"         -- everything below
--      tactics_mode = "plan"           -- only asks the game's AI to attack
--      tactics_mode = "off"            -- the game's AI alone (army abilities and spells options off too)

tactics_mode = "assist"

-- Also help in the field battles you attack, and in the battles you defend? (true or false)

tactics_in_field = true
tactics_in_defence = true

-- Defending a settlement: buy towers and barricades with your supplies?

tactics_build_defences = true

-- A lord or hero below 30% of its health, fighting away from your army, walks back to it?

tactics_protect_heroes = true

-- Cavalry stuck in melee pulls back, then charges again (field battles)?

tactics_cavalry_cycle = true

-- Seconds a unit may stand idle before it gets an order

tactics_siege_idle_seconds = 8
tactics_field_idle_seconds = 20

-- Army abilities (the powers on the right of the battle screen) cast for you:
--      army_abilities = "whole_army"   -- when your whole army is with the AI
--      army_abilities = "always"       -- as soon as one unit is with the AI
--      army_abilities = "off"

army_abilities = "whole_army"

-- Spells the AI may cast with the lords and heroes you gave it:
--      ai_spells = "all"
--      ai_spells = "no_damage"         -- only buffs, debuffs, healing and summons
--      ai_spells = "no_winds"          -- only what costs no Winds of Magic
--      ai_spells = "none"

ai_spells = "all"

-- auto_combat_ai_log.txt, in the game folder, is written once when a battle ends. Also during the battle, with a line for each unit (useful for bug reports)?

tactics_write_log = false

]]

-- its own block: a file written by 1.8.0 already has the one above
local aca_1_9_0_update_text =
[[
----------------------------------------------------------------------------------------------
--        ******* New in 1.9.0 *********
----------------------------------------------------------------------------------------------
-- The spells option above has a new choice: ai_spells = "no_winds" (only what costs no Winds of Magic).

-- Your army with the AI: does the camera go from fight to fight by itself? The hotkey (Save Camera Bookmark 8)
-- turns it on or off in any battle.

spectator_camera = false
hotkey_for_spectator_camera = true

]]

-- its own block too: a file written by 1.8.0 to 1.9.2 has the ones above
local aca_1_10_0_update_text =
[[
----------------------------------------------------------------------------------------------
--        ******* New in 1.10.0 *********
----------------------------------------------------------------------------------------------
-- Field battles: artillery and shooters aimed at an enemy your units are fighting take another target? Without one,
-- artillery holds its fire. Fewer of your men killed by your own shots, but some armies lose more units.

tactics_spare_own_men = false

]]

-- its own block too: a file written by 1.10.0 to 1.13.0 has the ones above
local aca_1_14_0_update_text =
[[
----------------------------------------------------------------------------------------------
--        ******* New in 1.14.0 *********
----------------------------------------------------------------------------------------------
-- Your whole army with the AI: does the battle start by itself after the deployment?

auto_start_battle = false

-- The army order (attack, follow my lord, hold here) also has a hotkey (Save Camera Bookmark 9: give it a key in the
-- game's controls, or write one here, for example "script_F3").

hotkey_for_army_order = true

-- Spells of the AI's units off, or on again, during the battle (Save Camera Bookmark 10, no key by default either).

hotkey_for_ai_spells = true

]]

local config_filename = "./mod_config/auto_combat_ai_config.txt";

--@param a config table that reflects the current environmnet state (variables and their values) that are in the config file
local function aca_update_config_file_if_needed(config)

    local text_to_append = "";

    --update for May 2022
    --note that this checks settings for both _magic_users and _spellcasters for backwards compatibility
    if config.hotkey_for_controlled_summons == nil
       and config.start_with_auto_controlled_summons == nil
       and config.never_control_spellcasters == nil
       and config.never_control_magic_users == nil then
        --deprecated: and config.prevent_AUTOMATIC_control_of_magic_users == nil
        --            and config.prevent_AUTOMATIC_control_of_spellcasters == nil

        text_to_append = text_to_append .. aca_2022_05_update_text;
    end;

    if config.unit_card_opacity_for_ai == nil
       and config.unit_card_opacity_for_overrides == nil
       and config.show_ai_icon_on_unit_card == nil
       and config.hide_unit_card_notifications_if_ai_controlled == nil
       and config.hotkey_to_override_ai == nil
       and config.seconds_for_initial_override == nil
       and config.seconds_idle_before_override_ends == nil then

        text_to_append = text_to_append .. aca_2022_10_update_text;
    end;

    if config.enable_during_walled_siege_battles == nil then
        text_to_append = text_to_append .. aca_2022_12_update_text;
    end;

    if config.chasing_channel == nil
       and config.allies_are_expendable == nil then
            
        text_to_append = text_to_append .. aca_2025_03_update_text;
    end;

    if config.treat_end_rampage_like_rally == nil
       and config.prevent_AUTOMATIC_control_of == nil then
            
        text_to_append = text_to_append .. aca_2025_07_update_text;
    end;

    if config.tactics_mode == nil
       and config.army_abilities == nil
       and config.ai_spells == nil then

        -- an option the player already wrote himself keeps his value (the last one in the file wins)
        text_to_append = text_to_append .. string.gsub(aca_2026_12_update_text, "([^\r\n]+)", function(line)
            local key = string.match(line, "^([%w_]+)%s*=");
            if key and config[key] ~= nil then return "-- " .. line; end;
        end);
    end;

    if config.spectator_camera == nil
       and config.hotkey_for_spectator_camera == nil then

        text_to_append = text_to_append .. aca_1_9_0_update_text;
    end;

    if config.tactics_spare_own_men == nil then
        text_to_append = text_to_append .. aca_1_10_0_update_text;
    end;

    if config.auto_start_battle == nil then
        text_to_append = text_to_append .. aca_1_14_0_update_text;
    end;

    if text_to_append ~= "" then
        local file, err_str = io.open(config_filename, "a");
        if file then
            file:write("");
            file:write(text_to_append);
            file:close();
            out("&&&& added an update to the end of "..tostring(config_filename));
        else
            out("&&&& Could not update the config file at "..tostring(config_filename));
            out("&&&& "..tostring(err_str));
        end;
    end;
    
end;

--check whether the file exists before calling this function
local function aca_write_default_file(config_filename)

    local file, err_str = io.open(config_filename, "w");
    if file then
        file:write(aca_default_config_text .. aca_2026_12_update_text .. aca_1_9_0_update_text .. aca_1_10_0_update_text
            .. aca_1_14_0_update_text);
        file:close();
        out("&&&& created default config file: "..config_filename);
    else
        --out("&&&& pancake could not write the config file. Perhaps the folder doesn't exist.\n"..tostring(err_str));
    end;
end;

local load_success, file_found, msg;
local config;

--TOCONSIDER: Ideally this would inform the user if there was an error in their config file, but can we use the advisor on the front end?
--            If not, we can always try to make our own dialog

--set default values before loading the config file
config = {};

load_success, file_found, msg, config = aca_config_loader.load_file(config_filename, config);

if load_success then
    aca_update_config_file_if_needed(config);
else
    if not file_found then
        aca_write_default_file(config_filename);
    else
        out("&&&& "..config_filename.." was found, but it could not be read perhaps due to an error in it.");
        out("&&&& The message: "..tostring(msg));
    end;
end;
