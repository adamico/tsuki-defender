-- What the soft arc is about to do. A pointer at each side shows where the arc will end next, until it
-- gets there. Before it moves, the part of the rim that will change blinks: yellow where the arc will
-- grow, silver where it will leave.
local draw_arc = require("moon.draw_arc")

local POINTER = { gap = 4, length = 11, half_width = 5 }
local OUTLINE = 2
local BLINKS = 8 -- a second
local THICKNESS = 12 -- of the part that blinks

-- A triangle outside the rim, its tip toward the Moon.
local function draw_pointer(moon, bearing, grow, color)
  local nx, ny = math.cos(bearing), math.sin(bearing)
  local tip = moon.radius + POINTER.gap - 1.5 * grow
  local base = moon.radius + POINTER.gap + POINTER.length + grow
  local half = POINTER.half_width + grow
  local bx, by = moon.x + nx * base, moon.y + ny * base
  gfx.tri_fill(moon.x + nx * tip, moon.y + ny * tip,
    bx - ny * half, by + nx * half, bx + ny * half, by - nx * half, color)
end

return function(leg)
  local drift, moon = leg.drift, leg.moon
  if not (drift and drift.to) or leg.ending then return end

  local next_end = math.rad(drift.to) / 2
  for _, side in ipairs({ -1, 1 }) do
    if drift:is_warning() and util.flash(drift.clock, BLINKS) then
      local color = next_end > moon.lit_to and Colors.YELLOW or Colors.SILVER
      draw_arc(moon.x, moon.y, moon.radius - THICKNESS / 2, moon.sun.bearing + side * moon.lit_to,
        side * (next_end - moon.lit_to), THICKNESS, color)
    end
    local bearing = moon.sun.bearing + side * next_end
    draw_pointer(moon, bearing, OUTLINE, Colors.NIGHT)
    draw_pointer(moon, bearing, 0, Colors.WHITE)
  end
end
