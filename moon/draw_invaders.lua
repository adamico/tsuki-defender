local draw_invader = require("moon.draw_invader")

return function(leg)
  for _, body in ipairs(leg.bodies) do
    if body.kind == "invader" then draw_invader(body.name, body.x, body.y, body.radius) end
  end
end
