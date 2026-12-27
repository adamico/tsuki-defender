-- The board and what its boundaries do to a body that reaches them.
local Arena = {}
Arena.__index = Arena

function Arena.new(descriptor)
  for axis, kind in pairs(descriptor.edges) do
    if kind ~= "mirror" then error("unknown boundary on " .. axis .. ": " .. kind) end
  end
  return setmetatable({ w = descriptor.w, h = descriptor.h }, Arena)
end

local function keep_inside(body, axis, extent)
  body[axis] = math.max(body.radius, math.min(extent - body.radius, body[axis]))
end

-- Puts back a body that contact pushed past the Edge. It didn't fly there, so this is no bounce.
function Arena:keep_inside(body)
  keep_inside(body, "x", self.w)
  keep_inside(body, "y", self.h)
end

-- The Edge: turns the body back on this axis, at full speed. Returns the way it now faces, or
-- nil if the body isn't touching.
local function mirror(body, axis, extent)
  local side
  if body[axis] < body.radius then
    side = 1
    body[axis] = body.radius
  elseif body[axis] > extent - body.radius then
    side = -1
    body[axis] = extent - body.radius
  else
    return nil
  end
  body.vel[axis] = -body.vel[axis]
  return side
end

-- Returns whether the body met the Edge.
function Arena:contain(leg, body)
  local nx = mirror(body, "x", self.w)
  if nx then
    leg:emit("edge", { body = body, x = body.x - nx * body.radius, y = body.y,
      nx = nx, ny = 0, speed = math.abs(body.vel.x) })
  end
  local ny = mirror(body, "y", self.h)
  if ny then
    leg:emit("edge", { body = body, x = body.x, y = body.y - ny * body.radius,
      nx = 0, ny = ny, speed = math.abs(body.vel.y) })
  end
  return nx ~= nil or ny ~= nil
end

return Arena
