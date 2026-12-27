-- What pushing a piece into the Moon does where it sits: the scars it reaches, and how much of it
-- they take. The job that ends a push and the marks on screen both ask here, so they can't disagree.
local Numbers = require("sim.numbers")
local Seats = require("sim.seats")

local REACH = Numbers.work.fuse_reach
local RETURN = Numbers.work.fuse_return

local Fuse = {}

-- What a fuse of this latched piece would do to the Moon as it is now:
--   reach     how far it reaches along the rim, each way from its bearing, in radians
--   scars     the scars within that, the nearest first. With none the piece spalls
--   offered   the integrity it gives back
--   returned  how much of that the scars take. The rest is lost
function Fuse.forecast(moon, piece)
  local reach = REACH * piece.radius / moon.radius
  local scars = moon.scars:near(Seats.bearing(moon, piece), reach)
  local offered, room = RETURN * piece.integrity, 0
  for _, scar in ipairs(scars) do room = room + scar.depth end
  return { reach = reach, scars = scars, offered = offered, returned = math.min(offered, room) }
end

return Fuse
