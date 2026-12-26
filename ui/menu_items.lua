local MenuItems = {}

function MenuItems.screen_shake(state)
  Menu:add_toggle("Screen shake",
    function() return state.screen_shake end,
    function() state.screen_shake = not state.screen_shake end)
end

function MenuItems.back_to_main_menu(state)
  Menu:add_action("Back to Main Menu", function()
    Scene.switch_to(state, Scene.MAIN_MENU)
  end)
end

function MenuItems.common(state)
  MenuItems.screen_shake(state)
end

return MenuItems
