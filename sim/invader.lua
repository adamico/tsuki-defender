local Archetypes = require("sim.archetypes")
local Body = require("sim.body")

local Invader = {}

-- fields: name, an archetype's, then x, y, and vx, vy if it moves.
function Invader.new(fields)
  local name = fields.name
  local body = Body.new({
    kind = "invader",
    x = fields.x,
    y = fields.y,
    vx = fields.vx,
    vy = fields.vy,
    mass = Archetypes.mass(name),
    radius = Archetypes.radius(name),
  })
  body.name = name
  body.score_value = Archetypes.get(name).score
  return body
end

return Invader
