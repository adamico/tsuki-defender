-- How far the beam can go: a straight line from the staff's crystal, the way the staff points.
--
-- `staff` below is the leg's own, or a table with only the fields that the function names, to ask
-- about a staff held elsewhere.
local Physics = require("sim.physics")

local Beam = {}

-- How far along the line the Moon begins. nil if the line misses it, 0 from inside it.
function Beam.moon_distance(x, y, dir, moon)
  local fx, fy = x - moon.x, y - moon.y
  local along = fx * dir.x + fy * dir.y
  local outside = fx * fx + fy * fy - moon.radius ^ 2
  if outside < 0 then return 0 end

  local inside = along * along - outside
  if along >= 0 or inside < 0 then return nil end
  return -along - math.sqrt(inside)
end

local function edge_distance(x, y, dir, arena)
  local across, down = math.huge, math.huge
  if dir.x ~= 0 then across = ((dir.x > 0 and arena.w or 0) - x) / dir.x end
  if dir.y ~= 0 then down = ((dir.y > 0 and arena.h or 0) - y) / dir.y end
  return math.min(across, down)
end

-- How far the staff sees now: to its range, or to the Moon or the Edge if that is nearer.
-- `gap` keeps it that much short of those two. Reads the staff's x, y, dir and range.
function Beam.sight(leg, staff, gap)
  gap = gap or 0
  local sight = math.min(staff.range, edge_distance(staff.x, staff.y, staff.dir, leg.arena) - gap)
  local moon = leg.moon and Beam.moon_distance(staff.x, staff.y, staff.dir, leg.moon)
  if moon then sight = math.min(sight, moon - gap) end
  return math.max(0, sight)
end

-- Whether the Moon is between the crystal and this body. Reaching its hull is enough, or a body
-- on the rim would hide behind the ground it sits on. Reads the staff's x and y.
function Beam.is_blocked(leg, staff, body)
  local dx, dy = body.x - staff.x, body.y - staff.y
  local d = Physics.length(dx, dy)
  if not leg.moon or d == 0 then return false end

  local moon = Beam.moon_distance(staff.x, staff.y, { x = dx / d, y = dy / d }, leg.moon)
  return moon ~= nil and moon < d - body.radius
end

-- Where the lit beam runs from the crystal: its direction and its length. Free, it goes where the
-- staff points as far as that sees. On a body it goes there, and ends.
function Beam.line(leg)
  local staff = leg.staff
  local body = staff:grip()
  if not body then return staff.dir, Beam.sight(leg, staff) end

  local dx, dy = body.x - staff.x, body.y - staff.y
  local d = Physics.length(dx, dy)
  if d == 0 then return staff.dir, 0 end
  return { x = dx / d, y = dy / d }, d
end

-- How far this body's centre is from a beam that runs `length` along `dir`. Reads the
-- staff's x and y.
function Beam.offset(staff, body, dir, length)
  local dx, dy = body.x - staff.x, body.y - staff.y
  local along = math.max(0, math.min(length, dx * dir.x + dy * dir.y))
  return Physics.length(dx - dir.x * along, dy - dir.y * along)
end

return Beam
