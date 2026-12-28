-- Where the player picks the three letters they sign their scores with. Confirming them is the yes to
-- posting; leaving isn't.
local Leaderboard = require("lib.leaderboard")
local MovingSky = require("vfx.moving_sky")

local LETTER_SCALE, LETTER_Y = 8, 250
local FIRST_X, SLOT = 170, 90 -- the middle of the first letter, and how far apart they are

local Sign = {}

function Sign.init(state)
  state.picker = Leaderboard.new_picker(state.board.player.letters)
  state.refused = Leaderboard.needs_letters(state.board)
end

function Sign.close(state)
  state.picker, state.refused = nil, nil
end

local function turned(back, forward)
  return (input.pressed(forward) and 1 or 0) - (input.pressed(back) and 1 or 0)
end

function Sign.update(dt, state)
  MovingSky.update(dt)
  local picker = state.picker
  local turn, move = turned(input.DOWN, input.UP), turned(input.LEFT, input.RIGHT)
  if turn ~= 0 or move ~= 0 then Sfx.play(Sfx.NAVIGATE) end
  Leaderboard.turn(picker, turn)
  Leaderboard.move(picker, move)

  if input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    Scene.switch_to(state, Scene.LEADERBOARD)
  elseif input.pressed(input.BTN1) or input.mouse_pressed(input.MOUSE_LEFT) then
    local letters = Leaderboard.confirm(picker)
    if not letters then
      Sfx.play(Sfx.NAVIGATE)
    elseif Leaderboard.sign(state.board, letters) then
      Scene.switch_to(state, Scene.LEADERBOARD)
    else
      state.refused, picker.slot = true, 1
    end
  end
end

local function draw_slot(slot, text, is_current)
  local x, color = FIRST_X + (slot - 1) * SLOT, is_current and Colors.YELLOW or Colors.WHITE
  local scale = slot == Leaderboard.OK and 4 or LETTER_SCALE
  local w, h = neko.measure_text(text, scale)
  local middle = LETTER_Y + LETTER_SCALE * 5
  gfx.text_ex(text, x - w / 2, middle - h / 2, scale, 0, color, 1, 0)
  if not is_current or slot == Leaderboard.OK then return end
  local top, bottom = middle - h / 2 - 8, middle + h / 2 + 8
  gfx.tri_fill(x - 10, top, x + 10, top, x, top - 12, color)
  gfx.tri_fill(x - 10, bottom, x, bottom + 12, x + 10, bottom, color)
end

local function key(action)
  return "[" .. (input.mapping_for(action) or "?") .. "]"
end

function Sign.draw(state)
  local picker = state.picker
  MovingSky.draw()
  Scene.center_text("Sign your scores", 4, 40, 4, 4, Colors.NIGHT, 1)
  Scene.center_text("Sign your scores", 4, 40, 0, 0, Colors.YELLOW, 1)
  Scene.center_text("Everyone sees these letters and your best score", 2, 130, 0, 0, Colors.WHITE, 1)
  if state.refused then
    Scene.center_text("Those letters are refused: choose others", 2, 170, 0, 0, Colors.ORANGE, 1)
  end
  for slot, letter in ipairs(picker.letters) do draw_slot(slot, letter, slot == picker.slot) end
  draw_slot(Leaderboard.OK, "OK", picker.slot == Leaderboard.OK)

  Scene.center_text("Letter: " .. key(input.UP) .. "/" .. key(input.DOWN)
    .. "   Move: " .. key(input.LEFT) .. "/" .. key(input.RIGHT), 2, 460, 0, 0, Colors.SILVER, 1)
  Scene.center_text("Confirm: " .. key(input.BTN1) .. " or a click   Cancel: " .. key(input.BTN2),
    2, 490, 0, 0, Colors.SILVER, 1)
end

return Sign
