aca_bm_ext = {};

-------------------------------------------------------------------------------------------------------------------------------
--- @section Extend the battle_manager's functionality
--- @desc This will allow us to more easily listen for any battle commands or selection changes
-------------------------------------------------------------------------------------------------------------------------------

function aca_bm_ext.extend_bm_for_aca()

    ----------------------------------------------------
    -- Extend listener for selections
    ----------------------------------------------------

    local dummy_callback = nil;

    --register a dummy listener so that the battle_manager registers its listener and keeps it registered
    --bm:register_unit_selection_callback(&&& needs a dummy unit &&&, function() --[[Do nothing]] end, "Pancake_Dummy_Selection");
    do
        dummy_callback = {
            unit = nil,
            callback = function() --[[do nothing]] end;
        };
        
        if #bm.unit_selection_callback_list == 0 then
            bm:register_unit_selection_handler("battle_manager_unit_selection_handler");
        end;
        
        table.insert(bm.unit_selection_callback_list, dummy_callback);
    end;

    --both the callback_key (string) and the callback (function) are required
    --the order that the listeners will be called in is not guaranteed
    ---@param callback_key string
    ---@param callback fun(unit:battle_unit, is_selected:boolean)
    function bm:aca_add_listener_for_selections(callback_key, callback)
        if not (callback_key and is_string(callback_key) and callback and is_function(callback)) then
            out("Auto Combat AI: Bad arguments provided to bm:aca_add_listener_for_battle_commands. Auto Combat AI might not update the button correctly when units are selected.");
            return;
        end;

        if not self.aca_listeners_for_selections then
            self.aca_listeners_for_selections = {};
        end;

        self.aca_listeners_for_selections[callback_key] = callback;
    end;

    function bm:aca_clear_listeners_for_selections()
        self.aca_listeners_for_selections = nil;
        aca_util.remove_from_list(bm.unit_selection_callback_list, dummy_callback);
    end;

    local original_selection_handler = battle_manager_unit_selection_handler;
    --overrides the old, global function
    ---@param unit battle_unit
    ---@param is_selected boolean
    battle_manager_unit_selection_handler = function(unit, is_selected) -- luacheck: ignore 111 (replaces the game's own global handler on purpose)

        --note that this is a function, not a method; you can't use the self variable here

        if bm.aca_listeners_for_selections then
            for k, aca_callback in next, bm.aca_listeners_for_selections do
                -- an error here must not stop the game's own handler below (QA audit 17/12)
                local ok, err = pcall(aca_callback, unit, is_selected);
                if not ok then out("Auto Combat AI: selection listener error: " .. tostring(err)); end;
            end;
        end;

        original_selection_handler(unit, is_selected);
    end;
end;