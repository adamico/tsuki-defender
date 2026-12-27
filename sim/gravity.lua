-- The Moon's pull. It is strongest at the surface and gone at `reach`, the arena's corners. Its
-- strength follows from one number: a body falling from there lands at `grav_ceil`.
local Physics = require("sim.physics")

local Gravity = {}
Gravity.__index = Gravity

function Gravity.new(moon, grav_ceil, arena)
  local reach = math.sqrt(2) * math.min(arena.w, arena.h) / 2
  local radius = moon.radius
  local bracket = (reach - radius) - (reach ^ 2 - radius ^ 2) / (2 * reach)
  return setmetatable({
    moon = moon,
    reach = reach,
    strength = grav_ceil ^ 2 / (2 * bracket),
  }, Gravity)
end

-- The acceleration `d` px from the Moon's centre.
function Gravity:at(d)
  if d < self.moon.radius or d > self.reach then return 0 end
  return self.strength * (1 - d / self.reach)
end

function Gravity:pull(body)
  local dx, dy = self.moon.x - body.x, self.moon.y - body.y
  local d = Physics.length(dx, dy)
  local force = self:at(d) * body.mass
  if force == 0 then return end

  body.force.x = body.force.x + dx / d * force
  body.force.y = body.force.y + dy / d * force
end

return Gravity
