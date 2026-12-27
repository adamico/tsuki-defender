-- How an invader arrives: the line it comes in on, and how far from the Moon's centre that
-- line can pass and still end at the Moon.
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local STEP = Numbers.STEP
local MARGIN = 0.95 -- a rolled impact parameter stays this far inside what reaches the Moon
local SOLVE_ROUNDS = 24
local PROBE_STEPS = 2000

local Entry = {}

-- How far back along `direction` the body can start before its hull meets the Edge.
local function room_behind(position, direction, extent, radius)
  if direction > 0 then return (position - radius) / direction end
  if direction < 0 then return (extent - radius - position) / -direction end
  return math.huge
end

-- Where a body starts that aims at the side of the Moon at `angle`, and which way it heads. Its
-- line passes `impact_parameter` px beside the centre.
function Entry.launch(leg, radius, angle, impact_parameter)
  local moon, arena = leg.moon, leg.arena
  local dir_x, dir_y = -math.cos(angle), -math.sin(angle)
  local beside_x, beside_y = moon.x - dir_y * impact_parameter, moon.y + dir_x * impact_parameter
  local back = math.min(
    room_behind(beside_x, dir_x, arena.w, radius),
    room_behind(beside_y, dir_y, arena.h, radius))
  return { x = beside_x - dir_x * back, y = beside_y - dir_y * back, dir_x = dir_x, dir_y = dir_y }
end

-- Whether a body coming from the end of the Moon's pull, `impact_parameter` to the side, touches
-- the Moon.
local function reaches(gravity, touching, speed, impact_parameter)
  local x, y = -gravity.reach, impact_parameter
  local vx, vy = speed, 0
  for _ = 1, PROBE_STEPS do
    local d = Physics.length(x, y)
    if d <= touching then return true end
    if x > 0 and d > gravity.reach then return false end

    local pull = gravity:at(d) * STEP
    vx, vy = vx - x / d * pull, vy - y / d * pull
    x, y = x + vx * STEP, y + vy * STEP
  end
  return false
end

-- The widest impact parameter that still reaches the Moon at this speed. A slower body is bent
-- further, so solve for the fastest one.
function Entry.max_impact_parameter(gravity, radius, speed)
  local touching = gravity.moon.radius + radius
  local low, high = 0, gravity.reach
  for _ = 1, SOLVE_ROUNDS do
    local middle = (low + high) / 2
    if reaches(gravity, touching, speed, middle) then low = middle else high = middle end
  end
  return low * MARGIN
end

return Entry
