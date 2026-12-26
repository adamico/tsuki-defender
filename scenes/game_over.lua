local BACKGROUND_COLOR = Colors.PURPLE
local TEXT_COLOR = Colors.WHITE
local TITLE_COLOR = Colors.YELLOW
local SHADOW_COLOR = Colors.NIGHT

local draw_title = function()
  local text = "Game Over!"
  local scale = 4
  Scene.center_text(text, scale, 20, 2 * scale / 2, 2 * scale / 2, SHADOW_COLOR, 1)
  Scene.center_text(text, scale, 20, 0, 0, TITLE_COLOR, 1)
end

local function draw_score(y, state)
  Scene.center_text("Score: " .. state.score, 3, y, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Survived for: " .. util.round(state.survival_time) .. " seconds", 3, y + 40, 0, 0, TEXT_COLOR, 1)
end

local draw_instructions = function(y)
  local btn1 = input.mapping_for(input.BTN1) or "?"
  local btn2 = input.mapping_for(input.BTN2) or "?"

  local restart_text = "Press [" .. btn1 .. "/Left Mouse Button] to restart"
  local back_text = "Press [" .. btn2 .. "] to go back to title"
  Scene.center_text(restart_text, 2, y, 0, 0, TEXT_COLOR, 1)
  Scene.center_text(back_text, 2, y + 20, 0, 0, TEXT_COLOR, 1)
end

local GameOver = {}

function GameOver.init(state)
  Sfx.play(Sfx.GAME_OVER)
  Music.stop()
end

function GameOver.close(state)
  state.score = 0
end

function GameOver.update(dt, state)
  if input.mouse_released(input.MOUSE_LEFT) or input.released(input.BTN1) then
    Scene.switch_to(state, Scene.GAMEPLAY)
  end

  if input.released(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    Scene.switch_to(state, Scene.MAIN_MENU)
  end
end

function GameOver.draw(state)
  gfx.clear(BACKGROUND_COLOR)
  draw_title()
  draw_score(neko.GAME_H / 2 - 30, state)
  draw_instructions(neko.GAME_H / 2 + 100)
end

return GameOver
