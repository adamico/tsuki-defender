-- A column of options to pick from, by keyboard, pad or a click. The screen keeps which one is current.
local SCALE, ROW = 2, 32
local CURSOR_GAP, CURSOR_RADIUS = 16, 6

local OptionList = {}

-- Returns which option is current now, and whether it was just confirmed.
function OptionList.update(labels, current)
  local step = (input.pressed(input.DOWN) and 1 or 0) - (input.pressed(input.UP) and 1 or 0)
  if step ~= 0 then
    current = (current - 1 + step) % #labels + 1
    Sfx.play(Sfx.NAVIGATE)
  end
  return current, input.mouse_pressed(input.MOUSE_LEFT) or input.pressed(input.BTN1)
end

function OptionList.draw(labels, current, x, y)
  for i, label in ipairs(labels) do
    local row_y = y + (i - 1) * ROW
    local color = Colors.SILVER
    if i == current then
      color = Colors.YELLOW
      gfx.circ_fill(x - CURSOR_GAP + math.cos(neko.elapsed * 8), row_y + 13, CURSOR_RADIUS, color)
      gfx.text_ex(label, x + 2, row_y + 2, SCALE, 0, Colors.NIGHT, 1, 0)
    end
    gfx.text_ex(label, x, row_y, SCALE, 0, color, 1, 0)
  end
end

return OptionList
