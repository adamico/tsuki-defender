-- The Edge, breathing so that it reads as something to bounce off.
local PERIOD = 2.5
local ALPHA_MIN, ALPHA_MAX = 0.4, 0.9
local MARGIN = 3

return function(leg)
  local wave = 0.5 - 0.5 * math.cos(neko.elapsed / PERIOD * 2 * math.pi)
  local left, top = MARGIN, MARGIN
  local right, bottom = leg.arena.w - MARGIN, leg.arena.h - MARGIN

  local function frame(color, alpha)
    gfx.line(left, top, right, top, color, alpha)
    gfx.line(left, bottom, right, bottom, color, alpha)
    gfx.line(left, top, left, bottom, color, alpha)
    gfx.line(right, top, right, bottom, color, alpha)
  end
  frame(Colors.BLUE, ALPHA_MIN + (ALPHA_MAX - ALPHA_MIN) * wave)
  frame(Colors.CYAN, wave ^ 4 * 0.9)
end
