-- The loose and latched pieces of the Moon, as wide as they hit.
local draw_piece = require("moon.draw_piece")

return function(leg)
  for _, body in ipairs(leg.bodies) do
    if body.kind == "fragment" then draw_piece(body.x, body.y, body.radius) end
  end
end
