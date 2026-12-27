-- The rat's staff: where it points, how far it may see, where its crystal is, and the body it
-- holds, or works on if that is latched. The beam starts at the crystal, so staff.x, staff.y is
-- the crystal.
local Beam = require("sim.beam")
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local STEP = Numbers.STEP
local REACH = Numbers.staff.reach
local LEAST_RANGE = Numbers.staff.least_range
local HALF_WIDTH = Numbers.staff.beam_width / 2
local PUSH_SPEED = Numbers.staff.push_speed
local PULL_SPEED = Numbers.staff.pull_speed
local PARKING_GAP = Numbers.staff.parking_gap
local FLING_COOLDOWN = Numbers.staff.fling_cooldown

local TURN_MARGIN = Numbers.staff.turn_margin

local POSE = Numbers.staff.pose
local NOTCH_X, NOTCH_Y = POSE.notch.x, POSE.drawing_y + POSE.notch.y -- from the hull's centre

local Staff = {}
Staff.__index = Staff

function Staff.new(pilot)
  local staff = setmetatable({
    dir = { x = 1, y = 0 },
    facing = "down",
    range = REACH,
    verb = "idle",
    held = nil,    -- the loose body the beam has caught
    hold = 0,      -- how far from the crystal the beam wants it
    working = nil, -- the latched body the beam is locked onto
    station = 0,   -- how far from that one the rat is kept
    spent = false, -- whether this press has done its job, so that it catches nothing more
  }, Staff)
  staff:follow(pilot)
  return staff
end

-- The body at the end of the beam, held or worked on.
function Staff:grip()
  return self.held or self.working
end

function Staff:thrusting()
  return self.verb ~= "idle"
end

local function notch_from(x, y, step)
  return x + NOTCH_X + step.x, y + NOTCH_Y + step.y
end

-- Where the staff is held, for a rat at x, y.
function Staff:notch(x, y)
  return notch_from(x, y, self:thrusting() and POSE.thrust_step or POSE.idle_steps[self.facing])
end

-- Where a heading is measured from: the notch, without the part that depends on the facing.
-- Aim decides the facing, so if the facing moved this point the two would chase each other.
function Staff.aim_origin(pilot)
  return pilot.x + NOTCH_X, pilot.y + NOTCH_Y
end

-- Where the crystal is while the staff is held at x, y.
function Staff:crystal(x, y)
  return x + self.dir.x * POSE.crystal_arm, y + self.dir.y * POSE.crystal_arm
end

function Staff:follow(pilot)
  self.x, self.y = self:crystal(self:notch(pilot.x, pilot.y))
end

-- Turns the short way toward `target`, by at most `limit` radians.
local function turned(dir, target, limit)
  local cross = dir.x * target.y - dir.y * target.x
  local dot = dir.x * target.x + dir.y * target.y
  local angle = math.atan(cross, dot)
  if math.abs(angle) <= limit then return target.x, target.y end

  local turn = angle > 0 and limit or -limit
  local cos, sin = math.cos(turn), math.sin(turn)
  return dir.x * cos - dir.y * sin, dir.x * sin + dir.y * cos
end

local function facing_for(dir, facing)
  local across, down = math.abs(dir.x), math.abs(dir.y)
  if math.abs(across - down) <= TURN_MARGIN then return facing end
  if across > down then return dir.x > 0 and "right" or "left" end
  return dir.y > 0 and "down" or "up"
end

-- Turns the staff to the heading that `aim` names. None keeps the last one.
function Staff:point(aim)
  if not aim.dir then return end

  local limit = aim.turn_rate and aim.turn_rate * STEP or math.huge
  self.dir.x, self.dir.y = turned(self.dir, aim.dir, limit)
  self.facing = facing_for(self.dir, self.facing)
end

-- Sets how far the staff sees: to the place `aim` names as `at`, or as far as its `range`. With
-- neither, as far as the staff can. A place is measured from the crystal, so call it once that is
-- where it will be.
function Staff:look(aim)
  local range = aim.range or REACH
  if aim.at then range = Physics.length(aim.at.x - self.x, aim.at.y - self.y) end
  self.range = math.max(LEAST_RANGE, math.min(REACH, range))
end

-- How near the rat the beam brings a body.
local function parked(body, pilot)
  return body.radius + pilot.radius + PARKING_GAP
end

-- Takes a loose body into the beam, where it is.
function Staff.capture(leg, body)
  local staff = leg.staff
  staff.held, staff.working = body, nil
  staff.hold = Physics.length(body.x - staff.x, body.y - staff.y)
  leg:emit("captured", { body = body, x = body.x, y = body.y })
end

-- Locks onto a latched body. The rat's station is taken once, from where it is now.
local function lock(leg, body)
  local staff, pilot = leg.staff, leg.pilot
  local d = Physics.length(body.x - pilot.x, body.y - pilot.y)
  staff.working = body
  staff.station = math.max(parked(body, pilot), math.min(REACH, d))
  leg:emit("locked", { body = body, x = body.x, y = body.y })
end

-- What a beam from `staff` that runs `length` along `dir` lands on: all of those bodies, and the one
-- nearest its line that it could catch, if any.
local function landed_on(leg, staff, dir, length)
  local hits, nearest, least = {}, nil, math.huge
  for _, body in ipairs(leg.bodies) do
    local offset = Beam.offset(staff, body, dir, length)
    local hit = body ~= leg.pilot and not body.sinking
      and offset <= HALF_WIDTH + body.radius and not Beam.is_blocked(leg, staff, body)
    if hit then
      hits[#hits + 1] = body
      if body.fling_cd <= 0 and offset < least then nearest, least = body, offset end
    end
  end
  return hits, nearest
end

-- Marks everything the lit beam lands on as touched. Returns the body it could catch, if any.
local function sweep(leg)
  local hits, nearest = landed_on(leg, leg.staff, Beam.line(leg))
  for _, body in ipairs(hits) do body.touched = true end
  return nearest
end

-- The body that the beam would catch if a verb were used now, nil if none or while one is in use.
-- Asking lights no beam, so it touches nothing.
function Staff.would_catch(leg)
  local staff, pilot = leg.staff, leg.pilot
  if staff:thrusting() then return nil end

  -- using a verb moves the crystal before the beam looks for anything
  local x, y = staff:crystal(notch_from(pilot.x, pilot.y, POSE.thrust_step))
  local raised = { x = x, y = y, dir = staff.dir, range = staff.range }
  local _, nearest = landed_on(leg, raised, staff.dir, Beam.sight(leg, raised))
  return nearest
end

local function catch(leg, body)
  if body.latched then lock(leg, body) else Staff.capture(leg, body) end
end

local function release(leg, flung)
  local staff = leg.staff
  local body = staff:grip()
  staff.held, staff.working = nil, nil
  if flung then
    body.fling_cd = FLING_COOLDOWN
    staff.spent = true
  end
  leg:emit("released", { body = body, x = body.x, y = body.y, flung = flung })
end

-- Lets go of a body whose job is over. This press has done its job too.
function Staff.finish(leg)
  release(leg, false)
  leg.staff.spent = true
end

-- Pull draws the body in and parks it clear of the rat. Push walks it out, and at full reach lets
-- it go with the speed it has. Where the cursor is only limits catching.
local function drive(leg)
  local staff, pilot = leg.staff, leg.pilot
  local body = staff.held
  if Beam.is_blocked(leg, staff, body) then return release(leg, false) end

  if staff.verb == "pull" then
    staff.hold = math.max(parked(body, pilot), math.min(REACH, staff.hold - PULL_SPEED * STEP))
  else
    staff.hold = staff.hold + PUSH_SPEED * STEP
    if staff.hold >= REACH then return release(leg, true) end
  end
  Physics.servo(body, pilot, staff.x + staff.dir.x * staff.hold, staff.y + staff.dir.y * staff.hold)
end

local function use_verb(leg, verb, aim)
  local staff = leg.staff
  if verb ~= staff.verb then
    leg:emit("verb", { verb = verb, was = staff.verb, x = staff.x, y = staff.y })
    staff.spent = false
  end
  staff.verb = verb
  staff:follow(leg.pilot) -- turning and working the staff move the crystal
  staff:look(aim)

  if verb == "idle" then
    if staff:grip() then release(leg, false) end
    return
  end

  local nearest = sweep(leg)
  if staff.held then
    drive(leg)
  elseif nearest and not staff.working and not staff.spent then
    catch(leg, nearest)
  end
  if staff.working then Physics.moor(leg.pilot, staff.working, staff.station) end
end

local NO_AIM = {}

-- Aims and works the beam, before anything moves.
function Staff.step(leg, intent)
  for _, body in ipairs(leg.bodies) do body.fling_cd = math.max(0, body.fling_cd - STEP) end
  local aim = intent.aim or NO_AIM
  leg.staff:point(aim)
  use_verb(leg, intent.verb or "idle", aim)
end

-- Once everything has moved: lets go of a body worked on that is no longer on the Moon, and
-- brings the crystal along.
function Staff.catch_up(leg)
  local staff = leg.staff
  local body = staff.working
  if body and (body.dead or not body.latched) then Staff.finish(leg) end
  staff:follow(leg.pilot)
end

return Staff
