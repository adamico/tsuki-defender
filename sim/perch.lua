-- The rat at rest on top of the Moon. A gentle touch there stops it, and it stays until it asks to
-- move off, the beam's recoil lifts it or a body hits it.
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local STEP = Numbers.STEP
local GENTLE_SPEED = Numbers.perch.gentle_speed
local HALF_WIDTH = Numbers.perch.half_width
local INTO_MOON = -math.cos(Numbers.perch.into_moon)
local COOLDOWN = Numbers.perch.cooldown

local Perch = {}

-- Whether x, y would take a body off the Moon there: it points anywhere but into it.
local function points_off(x, y, nx, ny)
  local length = Physics.length(x, y)
  return length > 0 and (x * nx + y * ny) / length > INTO_MOON
end

-- How far round from the top nx, ny is, in radians, more than 0 to the right.
local function slope_at(nx, ny)
  return math.atan(nx, -ny)
end

-- Lets the rat perch where it touches the Moon, and returns whether it does. Its whole speed counts,
-- so skimming fast over the top is not gentle.
function Perch.touch(leg, body, nx, ny)
  local pilot, staff = leg.pilot, leg.staff
  if body ~= pilot or pilot.perch_cd > 0 or staff:grip() then return false end

  local slope = slope_at(nx, ny)
  local gentle = Physics.length(pilot.vel.x, pilot.vel.y) < GENTLE_SPEED
  local leaving = points_off(pilot.asked_move.x, pilot.asked_move.y, nx, ny)
  if not gentle or leaving or math.abs(slope) > HALF_WIDTH then return false end

  local d = leg.moon.radius + pilot.radius
  pilot.x, pilot.y = leg.moon.x + nx * d, leg.moon.y + ny * d
  pilot.vel.x, pilot.vel.y = 0, 0
  pilot.perch = { nx = nx, ny = ny, slope = slope }
  leg:emit("perched", leg.moon:rim_event(pilot, nx, ny))
  return true
end

function Perch.leave(pilot)
  if not pilot.perch then return end
  pilot.perch, pilot.perch_cd = nil, COOLDOWN
end

-- Takes the rat off if it asks for that or the staff pulls it off. Call it before the motor adds its
-- force: a perched rat has no weight, so all it feels by then is the staff.
function Perch.step(leg, move)
  local pilot = leg.pilot
  pilot.perch_cd = math.max(0, pilot.perch_cd - STEP)
  local perch, force = pilot.perch, pilot.force
  if not perch then return end

  local weight = leg.gravity:at(leg.moon.radius + pilot.radius) * pilot.mass
  local lifted = Physics.length(force.x, force.y) > weight and points_off(force.x, force.y, perch.nx, perch.ny)
  if lifted or points_off(move.x, move.y, perch.nx, perch.ny) then Perch.leave(pilot) end
end

return Perch
