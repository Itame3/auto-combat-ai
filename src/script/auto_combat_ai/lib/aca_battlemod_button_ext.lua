-- T234: timer callbacks run under pcall once Auto Combat AI's guard is loaded (aca_util.guarded)
local function aca_guarded(name, fn)
    if aca_util and aca_util.guarded then return aca_util.guarded(name, fn); end;
    return fn;
end;
-- Script author: paperpancake

--[[ example usage:
require("battlemod_button_ext_dup");

local function aca_phase_startup()
    
    local uic_left = battlemod_button_ext:add_battle_order_button("left_test_1", true);
    --do other stuff with this button like setting images, etc
    local uic_other_right = battlemod_button_ext:add_battle_order_button("right_test_end", false);
    --do other stuff with this button like setting images, etc
    local uic_moar_example = battlemod_button_ext:add_battle_order_button("left_test_2", true);
    --do other stuff with this button like setting images, etc

end;

bm:register_phase_change_callback("Startup", function() aca_phase_startup() end);
]]--

local bm = battle_manager:new();

--just a helper method to avoid duplicate code
local function get_pancake_button_parent_width(uic_button_parent)
    local button_parent_padding = 84; --the width of the unusable decorative area on each side (this is just a guess for now)
    return 2 * button_parent_padding + uic_button_parent:Width();
end;

local function button_ext_out(msg)
    out(">>> button ext >>> "..tostring(msg));
end;

--[[
    battlemod_button_ext is not a real component; it just serves to keep track of information for components added
    to the pre-exisiting bottom bar component.
    battlemod_button_ext should be global, not local
    there should only be one of these button extenders, so no battlemod_button_ext:new() function is provided
--]]
if not battlemod_button_ext then
    local init_margin = 10; --This is a guess for now
    battlemod_button_ext = {
        small_button_margin = init_margin,
        right_side_width = init_margin, -- The width starts out with a button's margin on one side. As buttons are added, the margin on the other side is added
        left_side_width = init_margin,
        original_bottom_bar_width = -1,
        cached_card_panel_width = -1,
    };

    local init_right_width = battlemod_button_ext.right_side_width;
    local init_left_width = battlemod_button_ext.left_side_width;
    function battlemod_button_ext:has_components()
        return (self.right_side_width > init_right_width) or (self.left_side_width > init_left_width);
    end;

    --@p new_name
    --@p [add_to_left_side = false] defaults to false, adding to the right side instead
    --                  buttons are added starting closest to the center, so...
    --                  buttons added to the right side are added from left to right
    --                  buttons added to the left side are added from right to left
    --@p [button_type = "ui/templates/square_medium_button"] string indicating the type of button to create
    function battlemod_button_ext:add_battle_order_button(new_name, add_to_left_side, button_type)

        local new_button = nil;

        local uic_orders_pane = find_uicomponent(core:get_ui_root(), "hud_battle", "battle_orders", "battle_orders_pane");
        if uic_orders_pane then

            local uic_bottom_bar = find_uicomponent(uic_orders_pane, "bottom_bar");
            if uic_bottom_bar then

                --if uic_orders_pane then

                    if not (button_type and is_string(button_type)) then
                        button_type = "ui/templates/square_medium_button";
                    end;

                    new_button = UIComponent(uic_bottom_bar:CreateComponent(new_name, button_type));

                    -- dock the new button
                    local button_parent_width = get_pancake_button_parent_width(uic_orders_pane);

                    --button_ext_out("button_parent_width acquired = "..tostring(button_parent_width));

                    local x_offset = math.floor(button_parent_width/2 + 0.5);
                    if add_to_left_side then
                        x_offset = -1 * (x_offset + self.left_side_width + self.small_button_margin);
                        self.left_side_width = self.left_side_width + self.small_button_margin + new_button:Width();
                    else
                        x_offset = x_offset + self.right_side_width + self.small_button_margin;
                        self.right_side_width = self.right_side_width + self.small_button_margin + new_button:Width();
                    end;

                    --button_ext_out("new_button:Height() = "..tostring(new_button:Height()));
                    --button_ext_out("uic_bottom_bar:Height() = "..tostring(uic_bottom_bar:Height()));
                    
                    --TOCONSIDER: I'm doing a kludge hard-coded value until I have more time to look into this
                    --local y_offset = math.floor((uic_bottom_bar:Height() - uic_bottom_bar:Height())/2 + 0.5);
                    local y_offset = 6;   -- (was a global: review 03/12)

                    new_button:SetDockingPoint(8); --DOCK_POINT_BC for bottom-center docking
                    new_button:SetDockOffset(x_offset, y_offset);

                    self:refresh_layout();
                    
                --end;
            end;
        end;

        return new_button;
    end;

    function battlemod_button_ext:refresh_layout()

        local uic_orders_pane = find_uicomponent(core:get_ui_root(), "hud_battle", "battle_orders", "battle_orders_pane");

        if uic_orders_pane then
            local uic_bottom_bar = find_uicomponent(uic_orders_pane, "bottom_bar");

            if uic_bottom_bar then

                local button_parent_width = get_pancake_button_parent_width(uic_orders_pane);

                --bottom_bar (the wider visual part)
                --With big armies, this could be already big enough if the player's army is large, since the bottom bar stretches under all the unit cards, too.
                local old_bottom_width = uic_bottom_bar:Width();
                if self.original_bottom_bar_width < 0 then
                    self.original_bottom_bar_width = old_bottom_width;
                end;
                local button_holder_on_right = find_uicomponent(uic_bottom_bar, "button_holder");
                local room_on_right = 0;
                if button_holder_on_right then
                    room_on_right = button_holder_on_right:Width();
                end;
                local bottom_bar_image_padding = 200; --the width of the button bar that is decorative only (this is just a guess for now)
                local total_mod_extension_width = 2*math.max(self.left_side_width, self.right_side_width);

                local middle_stuff_width = button_parent_width + total_mod_extension_width + room_on_right;

                --check that the bottom bar is also the right size as the card panel's width changes 
                local uic_card_panel = find_uicomponent(uic_orders_pane, "card_panel_docker", "cards_panel");
                if uic_card_panel then
                    self.cached_card_panel_width = uic_card_panel:Width();
                    if self.cached_card_panel_width > middle_stuff_width then
                        middle_stuff_width = self.cached_card_panel_width;
                    end;
                end;

                local min_bottom_bar_width = bottom_bar_image_padding + middle_stuff_width;

                if min_bottom_bar_width ~= old_bottom_width then
                    local old_bottom_height = uic_bottom_bar:Height();
                    --this is needed to correctly position the built-in button that hides unit cards
                    uic_bottom_bar:SetCanResizeWidth(true);
                    uic_bottom_bar:Resize(min_bottom_bar_width, old_bottom_height, false);
                    
                     --Setting CanResize to false prevents reinforcements from resizing the bottom bar, which isn't great,
                     --but without it, our buttons get resized, too
                     --the fix is probably to just straight up make this whole thing its own component,
                     --but I'm not sure of the best way to do that.
                     --What filepath would I give to uicomponent:CreateComponent()?
                     --Is there a way to see the code inside ui template files
                    uic_bottom_bar:SetCanResizeWidth(false);

                end;

                uic_bottom_bar:Layout();
                if self.aca_place_after_orders then self:aca_place_after_orders(); end;   -- Auto Combat AI
            end;
        end;
    end;

    local function battlemod_phase_deployed()
    
        --periodically check to see if the bottom bar needs to be resized
        --this is normally done by the game, but the layout changes we make somehow stop this from happening
        --so we need to do it ourselves
        bm:repeat_callback(
            aca_guarded("battlemod_check_for_resized_cards_panel", function()

                if battlemod_button_ext:has_components() then
                    local uic_card_panel = find_uicomponent(core:get_ui_root(), "hud_battle", "battle_orders",
                                                            "battle_orders_pane", "card_panel_docker", "cards_panel");

                    if uic_card_panel then
                        local current_card_panel_width = uic_card_panel:Width();
                        if current_card_panel_width ~= battlemod_button_ext.cached_card_panel_width then
                            battlemod_button_ext:refresh_layout();
                        end;
                    end;
                end;
            end),
            400,
            "battlemod_check_for_resized_cards_panel"
        );
    
    end;
    --button_ext_out("Before setting deployed callback");
    bm:register_phase_change_callback("Deployed", battlemod_phase_deployed);
    --button_ext_out("After setting deployed callback");
end;

--[[
    Auto Combat AI (not in AI General 3): where our buttons go.

    AI General's placement puts its buttons right of the unit cards. With a full army that is
    under the winds of magic dial on the right (seen on a 1600x900 HUD with 16 units: AI button
    half covered, army abilities button fully covered, so a player could not click it).
    Our buttons go in the row of the battle orders instead (melee, halt, group, guard,
    formations, the selected unit's behaviour slots, withdraw), after its last button and against
    the small round button at the end of that row: as far as the row allows from withdraw (T240:
    10 px away, two players clicked withdraw by mistake; 105 px on a 1600x900 HUD). The behaviour slots (fire at will, skirmish...)
    count even while hidden: they show up when a unit is selected and covered our buttons (1.2.0,
    owner's report of 02/12). If that row is not found (another HUD mod), AI General's placement stays.
    Another mod can put its buttons at the same place: Better Battle AI's two were drawn over ours (23/12, 1600x900:
    1166 and 1223, ours at 1154 and 1219). Ours then go between the row and them, closer together, or after them
    when there is no room before them. Placed again whenever the bottom bar is laid out again, and every second.
--]]
local ACA_BUTTON_IDS = { "aca_button_army_order", "aca_button_ai", "aca_button_army_abilities" };
local ACA_ORDER_ROW = { "button_melee", "button_halt", "button_group", "button_guard", "stack_formations", "behaviour_parent", "hud_extension" };

function battlemod_button_ext:aca_place_after_orders()
    local ok, placed = pcall(function()
        local pane = find_uicomponent(core:get_ui_root(), "hud_battle", "battle_orders", "battle_orders_pane");
        local bar = pane and find_uicomponent(pane, "bottom_bar");
        local orders = pane and find_uicomponent(pane, "orders_parent");
        if not bar or not orders then return false; end;

        -- right end of the battle orders row
        local right, top = nil, nil;
        for i = 1, #ACA_ORDER_ROW do
            local c = find_uicomponent(orders, ACA_ORDER_ROW[i]);
            if c and c:Visible() then
                local x, y = c:Position();
                local w = c:Width();
                if not right or x + w > right then right, top = x + w, y; end;
            end;
        end;
        if not right then return false; end;

        local buttons = {};
        for i = 1, #ACA_BUTTON_IDS do
            local b = find_uicomponent(bar, ACA_BUTTON_IDS[i]);
            if b then table.insert(buttons, b); end;
        end;
        if #buttons == 0 then return false; end;

        -- room until the small round button at the end of the row (when there is one), or another mod's buttons
        local holder = find_uicomponent(orders, "button_holder");
        local others = {};
        for i = 0, orders:ChildCount() - 1 do
            local c = UIComponent(orders:Find(i));
            local cx, cy = c:Position();
            if c:Visible() and cx >= right and math.abs(cy - top) <= 8 then table.insert(others, { cx, cx + c:Width() }); end;
        end;
        table.sort(others, function(a, b) return a[1] < b[1]; end);

        local function first_place()
            local margin, width, free = self.small_button_margin or 10, 0, right;
            for i = 1, #buttons do width = width + buttons[i]:Width(); end;
            local limit = holder and holder:Visible() and holder:Position() or nil;
            for i = 1, #others do
                if others[i][1] - free > width then limit = math.min(limit or others[i][1], others[i][1]); break; end;
                free = math.max(free, others[i][2]);
            end;
            local x = free + margin;
            if limit then
                if limit - x < width + #buttons * margin and #others > 0 then margin = 2; end;
                -- against the round button, away from withdraw (T240); without the room (another HUD mod),
                -- over the round button, not left at an old position (T244)
                x = math.max(x, limit - width - #buttons * margin);
            end;
            return x, margin, not limit or limit - free >= width;
        end;

        local x, margin, room = first_place();
        if buttons[1]:Id() == ACA_BUTTON_IDS[1] then   -- the army order leaves its place to the other two; its hotkey stays (T309)
            room = room and not self.aca_no_army_order;   -- no order without our tactics
            buttons[1]:SetVisible(room);
            if not room then
                table.remove(buttons, 1);
                if #buttons == 0 then return true; end;
                x, margin = first_place();
            end;
        end;

        for i = 1, #buttons do
            local bx, by = buttons[i]:Position();
            if bx ~= x or by ~= top then   -- only when something moved (checked every second)
                buttons[i]:SetDockingPoint(0);
                buttons[i]:MoveTo(x, top);
            end;
            x = x + buttons[i]:Width() + margin;
        end;
        return true;
    end);
    if not ok then button_ext_out("Auto Combat AI button placement failed: " .. tostring(placed)); end;
    return ok and placed == true;
end;

local function aca_place_soon(name)
    bm:callback(aca_guarded("aca_place_after_orders", function() battlemod_button_ext:aca_place_after_orders(); end), 500, name);
end;
local function aca_keep_placed()
    aca_place_soon("aca_place_buttons");
    -- the HUD can move at any time (unit cards hidden, reinforcements, interface scale, another mod's buttons made
    -- after ours): checked every second, the buttons only move when the orders row did
    bm:remove_process("aca_keep_buttons_placed");
    bm:repeat_callback(aca_guarded("aca_keep_buttons_placed", function() battlemod_button_ext:aca_place_after_orders(); end), 1000, "aca_keep_buttons_placed");
end;
bm:register_phase_change_callback("Deployment", aca_keep_placed);
bm:register_phase_change_callback("Deployed", aca_keep_placed);
