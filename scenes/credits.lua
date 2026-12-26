local BACKGROUND_COLOR = Colors.NAVY
local TEXT_COLOR = Colors.WHITE

local Credits = {}

function Credits.init(_state)
end

function Credits.close(_state)
end

function Credits.update(_dt, state)
  if input.pressed(input.BTN1) or input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    Scene.switch_to(state, Scene.MAIN_MENU)
  end
end

function Credits.draw(_state)
  gfx.clear(BACKGROUND_COLOR)
  gfx.text("CREDITS", UI.padding, UI.padding, TEXT_COLOR)
  gfx.text("Game by kc00l", UI.padding, UI.padding * 4, TEXT_COLOR)
  gfx.text("Made with NEKOMATA", UI.padding, UI.padding * 8, TEXT_COLOR)

  if math.floor(neko.elapsed * 2) % 2 == 0 then
    gfx.text("Press [" .. input.mapping_for(input.BTN1) .. "] to return to Main Menu",
      UI.padding, neko.GAME_H - 20, TEXT_COLOR)
  end
end

return Credits
