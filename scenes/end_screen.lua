-- What the two end screens share. `State.run_result` is the journey's result, with the scene to
-- restart as `retry_scene`.
local Leaderboard = require("lib.leaderboard")
local OptionList = require("ui.option_list")

local TEXT_COLOR = Colors.WHITE
local SHADOW_COLOR = Colors.NIGHT

local TITLE_Y, TITLE_SCALE = 80, 4
local HELP_Y = 500
local ONLINE_Y, ANSWERS_X, ANSWERS_Y = 440, 290, 480
local YES, NO = "Yes", "No"
local ANSWERS = { YES, NO }

-- The sum, as three columns: what it is, how it is worked out, what it comes to.
local SUM_Y, ROW = 190, 44
local LEFT, MIDDLE, RIGHT = 90, 300, 550
local SCALE, DETAIL_SCALE, TOTAL_SCALE = 3, 2, 4
local DETAIL_DROP = 10 -- so that the smaller text stands on the same line

local EndScreen = {}

local function draw_title(look)
  local offset = TITLE_SCALE
  Scene.center_text(look.title, TITLE_SCALE, TITLE_Y, offset, offset, SHADOW_COLOR, 1)
  Scene.center_text(look.title, TITLE_SCALE, TITLE_Y, 0, 0, look.title_color, 1)
end

local function draw_time(look, y, seconds)
  Scene.center_text(look.time_label .. ": " .. util.round(seconds) .. " seconds", 3, y, 0, 0, TEXT_COLOR, 1)
end

local function draw_total(y, total, color)
  local x = RIGHT - neko.measure_text(tostring(total), TOTAL_SCALE)
  local function draw(offset, shade)
    gfx.text_ex("Total", LEFT + offset, y + offset, TOTAL_SCALE, 0, shade, 1, 0)
    gfx.text_ex(total, x + offset, y + offset, TOTAL_SCALE, 0, shade, 1, 0)
  end
  draw(TOTAL_SCALE, SHADOW_COLOR)
  draw(0, color)
end

local function draw_row(y, label, detail, value)
  gfx.text_ex(label, LEFT, y, SCALE, 0, TEXT_COLOR, 1, 0)
  gfx.text_ex(detail, MIDDLE, y + DETAIL_DROP, DETAIL_SCALE, 0, TEXT_COLOR, 1, 0)
  gfx.text_ex(value, RIGHT - neko.measure_text(tostring(value), SCALE), y, SCALE, 0, TEXT_COLOR, 1, 0)
end

local function draw_sum(look, result)
  local integrity = result.outcome == "won" and result.integrity .. " x " .. result.integrity_bonus
    or "only for a win"
  draw_row(SUM_Y, "Points", "", result.points)
  draw_row(SUM_Y + ROW, "Integrity", integrity, "+" .. result.bonus)
  gfx.rect_fill(LEFT, SUM_Y + 2 * ROW + 8, RIGHT - LEFT, 2, TEXT_COLOR)
  draw_total(SUM_Y + 2 * ROW + 20, result.total, look.title_color)
  draw_time(look, SUM_Y + 2 * ROW + 100, result.seconds)
end

local function draw_help()
  local btn1 = input.mapping_for(input.BTN1) or "?"
  local btn2 = input.mapping_for(input.BTN2) or "?"
  Scene.center_text("Press [" .. btn1 .. "/Left Mouse Button] to restart", 2, HELP_Y, 0, 0, TEXT_COLOR, 1)
  Scene.center_text("Press [" .. btn2 .. "] to go back to title", 2, HELP_Y + 20, 0, 0, TEXT_COLOR, 1)
end

-- What became of the score online, or the question whether it may go there.
local function draw_online(state)
  if Online.should_ask(state) then
    Scene.center_text("Put your score on the online leaderboard?", 2, ONLINE_Y, 0, 0, TEXT_COLOR, 1)
    OptionList.draw(ANSWERS, state.current_option, ANSWERS_X, ANSWERS_Y)
    return
  end
  local status = Online.status(state.board)
  if status then Scene.center_text(status, 2, ONLINE_Y, 0, 0, TEXT_COLOR, 1) end
  draw_help()
end

local function update_question(state)
  local confirmed
  state.current_option, confirmed = OptionList.update(ANSWERS, state.current_option)
  if not confirmed then return end
  if ANSWERS[state.current_option] == YES then
    Scene.switch_to(state, Scene.SIGN)
  else
    Leaderboard.leave(state.board)
  end
end

-- look: title, title_color, background, time_label, sound.
function EndScreen.new(look)
  local screen = {}
  local restarting -- a button still held from play must not skip the screen when it comes up

  function screen.init(state)
    restarting = false
    state.current_option = 1
    Music.stop()
    Sfx.play(look.sound)
  end

  function screen.close(state)
    state.run_result, state.current_option = nil, nil
  end

  function screen.update(_dt, state)
    if Online.should_ask(state) then
      update_question(state)
    elseif input.mouse_pressed(input.MOUSE_LEFT) or input.pressed(input.BTN1) then
      restarting = true
    end
    if restarting and (input.mouse_released(input.MOUSE_LEFT) or input.released(input.BTN1)) then
      Scene.switch_to(state, state.run_result.retry_scene)
    end

    if input.released(input.BTN2) then
      Sfx.play(Sfx.CANCEL)
      Scene.switch_to(state, Scene.MAIN_MENU)
    end
  end

  function screen.draw(state)
    gfx.clear(look.background)
    draw_title(look)
    draw_sum(look, state.run_result)
    draw_online(state)
  end

  return screen
end

return EndScreen
