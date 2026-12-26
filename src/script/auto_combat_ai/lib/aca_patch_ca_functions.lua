-------------------------------------------------------------------------------------------------------------------------------
--- @section Bugfixes for CA's script_ai_planner
--- @desc Critical bugfixes for both remove_sunits and add_sunits, plus a semantic bugfix for script_ai_planner:release
---		  Do a CTRL+F for pancake to see the edits (though a diff would be more reliable, of course)
-------------------------------------------------------------------------------------------------------------------------------


--- @function add_sunits
--- @desc Adds one or more @script_unit objects to the script_ai_planner. Each @script_unit added must be in the same alliance as those already in the script_ai_planner.
--- @p object scriptunits to add, Scriptunits to add. Supported argument types are a single @script_unit, @script_units or a table of @script_unit objects.
function script_ai_planner:add_sunits(input)	
	-- construct a table out of our input (if it's not already)
	if is_scriptunit(input) then
		input = {input};
	elseif is_scriptunits(input) then
		input = input:get_sunit_table();
	end;

	if not is_table(input) then
		script_error(self.name .. " ERROR: add_sunits() called but supplied list " .. tostring(input) .. " is not a table or a sunit!");
		
		return false;
	end;
	
	-- make a copy of our input in case bits of it start disappearing
	-- as we remove units from other script_ai_planners
	local new_sunits = {};
	
	for i = 1, #input do
		new_sunits[i] = input[i];
	end;
	
	local count_sunits_added = 0;
	local sunits_added_string = "";

	local aca_to_add = {};
	
	for i = 1, #new_sunits do
		local new_sunit = new_sunits[i];
	
		if not is_scriptunit(new_sunit) then
			script_error(self.name .. " ERROR: add_sunits() called but object " .. i .. " in list is not a scriptunit but a " .. tostring(new_sunit));
			
			return false;
		end;
		
		-- if we don't have an alliance, then take the one from this script unit
		if not self.alliance then
			self.alliance = new_sunit:alliance();
		else
		
			-- check that this scriptunit is in the same alliance
			if new_sunit:alliance() ~= self.alliance then
				script_error(self.name .. " ERROR: add_sunits() called but scriptunit " .. i .. " in list, " .. new_sunit.name .. ", is not of required alliance " .. tostring(self.alliance) .. " but of alliance " .. tostring(new_sunit:alliance()) .. " instead");
				
				return false;
			end;
		end;
		
		-- check to see if we already have this sunit
		local skip_sunit = false;
		
		for j = 1, #self.sunit_list do
			if new_sunit.name == self.sunit_list[j].name then
				skip_sunit = true;
			end;
		end;
		
		if not skip_sunit then
			
			-- if this sunit is currently attached to a different script_ai_planner, detach it
			if new_sunit.planner then
				new_sunit.planner:remove_sunits(new_sunit);
			end;

            -- pancake edit: I moved table.insert below the remove_sunits check
            -- add this sunit to our internal list
			table.insert(self.sunit_list, new_sunit);
			
			-- add unit to planner
			-- adds callback with name built from planner and sunit name to allow this callback to be cancelled
			--self.planner:add_units(new_sunit.unit);
			-- self.planner:add_units(new_sunit.unit);
			table.insert(aca_to_add, new_sunit.unit);
			
			-- register this planner on the sunit
			new_sunit.planner = self;
			
			if count_sunits_added == 0 then
				sunits_added_string = new_sunit.name;
			else
				sunits_added_string = sunits_added_string .. "|" .. new_sunit.name;
			end;
			
			count_sunits_added = count_sunits_added + 1;
		else
			skip_sunit = false;
		end;
	end;

	if #aca_to_add > 0 then
		self.planner:add_units(unpack(aca_to_add));
	end;
	
	if self.is_debug then
		if count_sunits_added > 0 then
			sunits_added_string = " [" .. sunits_added_string .. "]";
		end;
		bm:out(self.name .. ":add_sunits() called, added " .. tostring(count_sunits_added) .. sunits_added_string);
	end;
	
	return true;
end;

-- pancake note: CA fixed their deep-copy bug in v2.0, so this function might no longer be needed to be patched,
--			but I'm especially hesitant to comment it out because it might not be
--			identical to the new CA version, since in this patched function I batch-remove.
--			This version was tested with Auto Combat AI.
--
-- There was originally a bug in the interaction of script_ai_planner:release() and script_ai_planner:remove_sunits() in
-- the way that remove_sunits() removes units during the loop. It caused problems when input == self.sunit_list
-- That original bug existed in Troy. WH3 tried to indirectly fix this with table.copy in script_ai_planner:remove_sunits,
-- but WH3's attempted fix introduced a new bug:
-- table.copy creates a deep copy that bypasses the efforts to ensure that only one script_unit per unit gets created
-- That deep copy gets the script_unit.planner = nil, but the original script_unit still erroneously keeps its reference
-- This only causes problems if a unit is removed from a script_ai_planner and then added again to a script_ai_planner.
-- script_ai_planner:add_sunits checks new_sunit.planner (which was not correctly set to nil)
-- and so it erroneously calls new_sunit.planner:remove_sunits, which causes issues in the C++ code.
-- Ultimately, this bug can manifest by causing the C++ AI Planner to not track the correct units.
--
-- Below, I fix the bug in WH3 by overriding script_ai_planner:remove_sunits() with a loop that doesn't use any copy, but instead
-- iterates backwards to fix the original input == self.sunit_list bug.
--- @function remove_sunits
--- @desc Removes one or more @script_unit objects from the script_ai_planner.
--- @p object scriptunits to remove, Scriptunits to remove. Supported argument types are a single @script_unit, @script_units or a table of @script_unit objects.
function script_ai_planner:remove_sunits(input)
	-- construct a table out of our input (if it's not already)

	if is_scriptunit(input) then
		input = {input};
	elseif is_scriptunits(input) then
		input = input:get_sunit_table();
	end;

	if not is_table(input) then
		script_error(self.name .. " ERROR: remove_sunits() called but supplied list " .. tostring(input) .. " is not a table or a sunit!");
		return false;
	end;
	
	local count_sunits_deleted = 0;
	local sunits_deleted_string = "";

	local aca_to_remove = {};
	
	for i = #input, 1, -1 do --pancake edit: changed this to iterate backwards to prevent removing from the list while iterating (in case input == self.sunit_list)
		local current_sunit = input[i];
	
		if not is_scriptunit(current_sunit) then
			script_error(self.name .. " ERROR: remove_sunits() called but object " .. i .. " in list is not a scriptunit but a " .. tostring(current_sunit));
			
			return false;
		end;
		
		-- remove any pending process that would add this sunit to the planner
		bm:remove_process(self.name .. "_adding_" .. current_sunit.name);
			
		-- try and remove this sunit from our sunit list
		for j = 1, #self.sunit_list do
			if current_sunit.name == self.sunit_list[j].name then
				count_sunits_deleted = count_sunits_deleted + 1;
				
				if self.is_debug then
					if sunits_deleted_string == "" then --pancake edit: This line needed a change because of the other change I made above
						sunits_deleted_string = current_sunit.name;
					else
						sunits_deleted_string = sunits_deleted_string .. "|" .. current_sunit.name;
					end;
				end;
				
				table.remove(self.sunit_list, j);
				
				-- remove from our planner object
				--self.planner:remove_units(current_sunit.unit);
				table.insert(aca_to_remove, current_sunit.unit);
				
				-- unmark this sunit
				current_sunit.planner = nil;
				
				break;
			end;
		end;
	end;

	if #aca_to_remove > 0 then
		self.planner:remove_units(unpack(aca_to_remove));
	end;

	if self.is_debug then
		bm:out(self.name .. ":remove_sunits() called, removed " .. count_sunits_deleted .. " sunits [" .. sunits_deleted_string .. "]");
	end;

end;

--this only needs to be patched because my work-around for Locked Group unit_controllers means some script_unit objects won't have a uc
function script_ai_planner:ensure_units_are_released()
	for i = 1, #self.sunit_list do
		local current_sunit = self.sunit_list[i];
		if current_sunit.uc then --pancake edit: make sure .uc exists
			current_sunit.uc:release_control();
		end;
	end;
end;

-------------------------------------------------------------------------------------------

--- @function create_unitcontroller
--- @desc Shorthand method for creating a unitcontroller. Supply zero or more units belonging to the same army that will be placed within the unitcontroller
---					--pancake edit: I changed this description, since even in CA's version, the first for-loop does not allow any arguments besides units
--- @p army host army
--- @p ... list of units
--- @return unitcontroller
function create_unitcontroller(...)
	local army;

	-- check that all supplied units belong to the supplied army
	for i = 1, arg.n do
		if not is_unit(arg[i]) then
			script_error("ERROR: create_unitcontroller() called but supplied arg [" .. i .. "] is not a valid unit object, its value is [" .. tostring(arg[i]) .. "]");
			return false;
		end;

		if not army then
			army = arg[i]:army();
		elseif arg[i]:army() ~= army then
			script_error("ERROR: create_unitcontroller() called but unit [" .. i .. "] with id [" .. arg[i]:unique_ui_id() .. "] belongs to army [" .. tostring(arg[i]:army()) .. "] which is different from army [" .. tostring(army) .. "] of the first supplied scriptunit (id: [" .. arg[1]:unique_ui_id() .. "])");
			return false;
		end;
	end;

	local uc = army:create_unit_controller();
	
	if not is_unitcontroller(uc) then
		script_error("ERROR: create_unitcontroller() failed to create a unitcontroller on the army, possibly everyone in the army is dead? The army [" .. tostring(army) .. "] thinks it has " .. army:count() .. " units");
		return false;
	end;
	
    local success, msg = pcall(function() uc:add_units(unpack(arg)); end); --pancake edit: most importantly, this is wrapped in a pcall
																   --			   because uc:add_units will fail if the unit is in a locked group
																   --			   (I also removed the for loop to simplify the code now that all the arguments are units
																   --				but I did not thoroughly test that add_units will correctly handle it if, say,
																   --				the third unit were to fail. What happens then to the first couple in that case?
																   --				Even if this isn't correctly handled in my edit, though, it shouldn't be any worse than the original
																   --				script without any error handling at all.)

	if not success then --pancake edit: return nil if uc:add_units failed
		uc = nil;
		--out("In create_unitcontroller, pcall failed with message = "..tostring(msg));
	end;
	
	return uc;
end;

-------------------------------------------------------------------------------------------

-- internal function to actually create the script_unit
function script_unit:new_impl(unit, unit_ref)

	-- if the battle manager exists then it should already have created a handle to this scriptunit during construction, so let's return that
	if bm then
		local sunit = bm:get_scriptunit_for_unit(unit);
		if sunit then
			
			-- we have found a sunit and should return it, but if a unit_ref has been provided then use it to reset the sunit name
			if unit_ref then
				sunit:set_name(unit_ref);
			end;
			return sunit;
		end;

		-- no existing scriptunit was found and we're not in construction, so throw an error but proceed
		-- pancake edit: I commented out the script_error below.
		--				 It is true that "this should be investigated", as it says. For one thing, there's
		--				 a bad interaction between locked unit groups and create_unitcontroller
		--				 But it was distracting to have this error appear in every battle with
		--				 summoned or transformed units when I am creating it deliberately.
		-- 				 (I originally avoided patching this function by overriding the script_error function,
		--				  but that suppressed other helpful script_errors, too.)
		--script_error("WARNING: script_unit:new() called but no existing scriptunit could be found for unit [" .. tostring(unit) .. "] with supplied reference [" .. tostring(unit_ref) .. "] with army index [" .. unit:army_index() .. "] and alliance index [" .. unit:alliance_index() .. "], and we're not in construction. Creating one, but this should be investigated");
	end;

	-- get the bm this way as the battle manager is mid-construction, but it will be registered with core
	local bm = core:get_static_object("battle_manager");
	
	-- set up the script unit
	local su = {};

	-- store unit and unitcontroller
	su.unit = unit;
	su.uc = create_unitcontroller(unit);

	set_object_class(su, self);

	-- store alliance and enemy alliance indexes
	local alliance_num = unit:alliance_index();
	
	su.alliance_num = alliance_num;

	-- determine an enemy alliance number
	if alliance_num == 2 then
		su.enemy_alliance_num = 1;
	else
		su.enemy_alliance_num = 2;
	end;

	-- give this sunit a unique name for output purposes
	su:set_name(unit_ref);
	
	su.start_position = unit:ordered_position();
	su.start_bearing = unit:bearing();
	su.start_width = unit:ordered_width();

	-- register the scriptunit with the battle manager, which keeps a flat list of all scriptunits in the battle for reference
	bm:register_scriptunit_for_unit(unit, su);
	
	return su;
end;