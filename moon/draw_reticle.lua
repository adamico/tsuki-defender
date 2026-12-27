-- Where the beam would stop: four ticks around a gap, a tick short of the Moon and the Edge.
local Beam = require("sim.beam")

local GAP, TICK, THICK = 5, 5, 2
local ARM = GAP + TICK

return function(leg)
  local staff = leg.staff
  local sight = Beam.sight(leg, staff, ARM)
  local x = math.floor(staff.x + staff.dir.x * sight + 0.5)
  local y = math.floor(staff.y + staff.dir.y * sight + 0.5)
  local half = THICK / 2

  gfx.rect_fill(x - ARM, y - half, TICK, THICK, Colors.SILVER)
  gfx.rect_fill(x + GAP, y - half, TICK, THICK, Colors.SILVER)
  gfx.rect_fill(x - half, y - ARM, THICK, TICK, Colors.SILVER)
  gfx.rect_fill(x - half, y + GAP, THICK, TICK, Colors.SILVER)
end
