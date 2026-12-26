
--For compatibility, I need to know whether any other mods are controlling units.
--For WH3, I'm creating this separate manager to accomodate other situations.
--Most of the claim and release functions should not be called immediately in response to UI events
--  because some game functions might not be available in that part of the game loop (or that thread? idk)
--  one way around this has been to put calls into bm:callback with a 0 ms delay
--This replaces the modder_API_release_uc_for_ids that I created for WH2

--only create one instance for all mods
if modder_API_uc_manager and is_table(modder_API_uc_manager) then
    return
end

--The first function that a mod should call is modder_API_uc_manager:register_mod
---@class tp_uc_manager
---@field claimed_ui_ids table<string, string> map of claimed_ui_ids[string_ui_id] = mod_key
---@field registered_mods table<string, fun(list_of_string_ui_ids:string[])>
modder_API_uc_manager = {
    claimed_ui_ids = {},
    registered_mods = {}, --mods need to register so that we can release claims
    is_debug = false,
}

---@param msg string
function modder_API_uc_manager:out(msg)
    out(">> Modder API UnitController Manager >> "..msg)
end

function modder_API_uc_manager:debug(msg)
    if self.is_debug then
        self:out(msg)
    end
end

---This function should be called before any others
---@param mod_key string
---@param callback_to_release_claim fun(list_of_string_ui_ids:string[])
function modder_API_uc_manager:register_mod(mod_key, callback_to_release_claim)

    if is_function(callback_to_release_claim) then
        self.registered_mods[mod_key] = callback_to_release_claim
    else
        self:out("WARNING: register_mod("..tostring(mod_key)..", callback) was not given a function for the callback. It was not registered.")
    end

end

---@param string_ui_id string
---@return nil|string mod_key nil if the unit is not claimed, or the mod_key of the mod that has a claim on this unit
function modder_API_uc_manager:is_unit_claimed(string_ui_id)
    return self.claimed_ui_ids[string_ui_id]
end

---@param claiming_mod_key string
---@param list_of_string_ui_ids string[]
function modder_API_uc_manager:claim_units(claiming_mod_key, list_of_string_ui_ids)

    local ids_that_need_releasing = {}
    local need_to_release_ids = false
    
    --first, see if any need to be released
    for i = 1, #list_of_string_ui_ids do
        local current_ui_id = list_of_string_ui_ids[i]
        local prev_claimed_by_mod = self.claimed_ui_ids[current_ui_id]
        
        if prev_claimed_by_mod and prev_claimed_by_mod ~= claiming_mod_key then
            ids_that_need_releasing[current_ui_id] = prev_claimed_by_mod
            need_to_release_ids = true
        end

    end

    --release
    if need_to_release_ids then
        self:release_claims_using_callbacks(ids_that_need_releasing);
    end
    
    --proccess the new claim
    for i = 1, #list_of_string_ui_ids do
        local current_ui_id = list_of_string_ui_ids[i]
        self.claimed_ui_ids[current_ui_id] = claiming_mod_key
    end

end

--only use the mod_key param iff using a string[] instead of a table<string, string>
--This function is primarily for mods to release their own claims. See also release_all_claims_without_callbacks_for_mod
--this only releases the claims if the releasing_mod_key matches the mod_key that owns the current claim
---@param table_of_string_ui_ids string[]|table<string, string> table_of_string_ui_ids[ui_id] = releasing_mod_key
---@param mod_key? string provide this iff using a string[] instead of a table<string, string>
function modder_API_uc_manager:release_claims_without_callbacks(table_of_string_ui_ids, mod_key)

    if mod_key then

        for i = 1, #table_of_string_ui_ids do
            local given_id = table_of_string_ui_ids[i]
            if self.claimed_ui_ids[given_id] == mod_key then
                self.claimed_ui_ids[given_id] = nil
            end
        end

    else

        for ui_id, mod_key in next, table_of_string_ui_ids do
            if self.claimed_ui_ids[ui_id] == mod_key then
                self.claimed_ui_ids[ui_id] = nil
            end
        end
        
    end

end

---@param mod_key_to_release string
function modder_API_uc_manager:release_all_claims_without_callbacks_for_mod(mod_key_to_release)

    for ui_id, current_mod_key in next, self.claimed_ui_ids do
        if current_mod_key == mod_key_to_release then
            self.claimed_ui_ids[ui_id] = nil
        end
    end

end

--------------------------------------------------------------------------------------------

--this is primarily for internal use from modder_API_uc_manager:claim_units
---@param table_of_string_ui_ids table<string, string> table_of_string_ui_ids[ui_id] = mod_key
function modder_API_uc_manager:release_claims_using_callbacks(table_of_string_ui_ids)

    local table_of_lists_to_pass_to_mods = {} --[mod_key] = list_of_string_ui_ids
    for ui_id, mod_key in next, table_of_string_ui_ids do
        
        if not table_of_lists_to_pass_to_mods[mod_key] then
            table_of_lists_to_pass_to_mods[mod_key] = {}
        end

        table.insert(table_of_lists_to_pass_to_mods[mod_key], ui_id)
    end

    for mod_key, list_to_pass_to_mod in next, table_of_lists_to_pass_to_mods do
        local callback_to_release_claim = self.registered_mods[mod_key]
        pcall(
            function()
                callback_to_release_claim(list_to_pass_to_mod)
            end
        )
    end

    for ui_id, mod_key in next, table_of_string_ui_ids do
        self.claimed_ui_ids[ui_id] = nil
    end

end