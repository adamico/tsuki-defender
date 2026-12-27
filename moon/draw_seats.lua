-- How far each latched invader has eaten: a red ring that closes as it fills up. It blinks once it
-- is nearly closed, for then the invader bites its piece off and runs. The ring is inside the hull, because seated
-- bodies touch each other.
local draw_arc = require("moon.draw_arc")
local Numbers = require("sim.numbers")

local THICKNESS = 3
local WARNING = 0.75 -- the share of a full bite from which it blinks
local BLINKS = 6 -- a second
local TOP = -math.pi / 2

return function(leg)
  for _, body in ipairs(leg.bodies) do
    if body.latched and body.kind == "invader" then
      local share = body.eaten / Numbers.invader.full_bite
      local lit = share >= WARNING and util.flash(neko.elapsed, BLINKS)
      draw_arc(body.x, body.y, body.radius - THICKNESS / 2, TOP, share * 2 * math.pi, THICKNESS,
        lit and Colors.YELLOW or Colors.RED)
    end
  end
end
