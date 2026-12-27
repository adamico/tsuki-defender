-- What shows who to chase: a thief drags the piece it stole behind it, as big as it will be once
-- freed, and wears a ring in the Moon's colour. Drawn under the invaders.
local draw_piece = require("moon.draw_piece")
local Fragment = require("sim.fragment")
local Physics = require("sim.physics")

local TRAIL = 0.6 -- how far out of the thief the piece's centre is, as a share of its radius
local RING_GAP = 3
local BLINKS = 3 -- a second

-- The way opposite to where it is going, or down if it is going nowhere.
local function behind(body)
  local speed = Physics.length(body.vel.x, body.vel.y)
  if speed == 0 then return 0, 1 end
  return -body.vel.x / speed, -body.vel.y / speed
end

return function(leg)
  for _, body in ipairs(leg.bodies) do
    if body.carrying > 0 then
      local radius = Fragment.stolen_radius(body.carrying)
      local dx, dy = behind(body)
      local d = body.radius + TRAIL * radius
      local color = util.flash(neko.elapsed, BLINKS) and Colors.WHITE or Colors.YELLOW
      gfx.circ_ex(body.x, body.y, body.radius + RING_GAP, 2, color)
      draw_piece(body.x + dx * d, body.y + dy * d, radius)
    end
  end
end
