-- What the beam does to a latched body: a job for each kind of body and each verb, which takes
-- time. It runs while the staff is locked onto the body, and picks up where it was after a break,
-- unless the other verb was used in between.
local Fragment = require("sim.fragment")
local Fuse = require("sim.fuse")
local Numbers = require("sim.numbers")
local Seats = require("sim.seats")
local Staff = require("sim.staff")

local PLUCK_DRIFT = Numbers.work.pluck_drift
local SPALL_SPEED = Numbers.work.spall_speed

local Work = {}

-- Takes a body off its seat and sends it out at this speed. nx, ny is the way out.
local function pop_off(body, nx, ny, speed)
  Seats.unlatch(body)
  body.vel.x, body.vel.y = nx * speed, ny * speed
end

-- Takes a body off the Moon and into the beam.
local function take_off(leg, body, nx, ny)
  pop_off(body, nx, ny, PLUCK_DRIFT)
  Staff.capture(leg, body)
end

-- The Moon gets back what the invader had eaten.
local function pluck(leg, body)
  local event = Seats.rim_event(leg, body)
  event.returned = leg.moon:give_back(body.eaten, Seats.bearing(leg.moon, body), body.radius)
  leg:emit("plucked", event)
  body.eaten = 0
  take_off(leg, body, event.nx, event.ny)
end

-- Drives an invader into the Moon. What it had eaten comes out as a piece, and none of it goes back.
local function crush(leg, body)
  local event = Seats.rim_event(leg, body)
  event.integrity = body.eaten
  leg:emit("crushed", event)
  body.eaten = 0 -- or it would drop that as it dies
  leg:burst(body, "crush", event.nx, event.ny)
  Fragment.spit(leg, event.nx, event.ny, body.radius, event.integrity)
end

local function lift(leg, body)
  local event = Seats.rim_event(leg, body)
  leg:emit("lifted", event)
  take_off(leg, body, event.nx, event.ny)
end

-- A piece with no scar in reach, or that the soft arc has moved away from, pops loose with all it
-- carries. The staff lets go of it here and not once everything has moved, since a body over it can
-- knock it back onto its seat before that.
function Work.spall(leg, body)
  local event = Seats.rim_event(leg, body)
  event.integrity = body.integrity
  leg:emit("spalled", event)
  pop_off(body, event.nx, event.ny, SPALL_SPEED)
  if leg.staff.working == body then Staff.finish(leg) end
end

-- Presses a piece back into the scars it reaches. What isn't returned is gone, so preventing a wound
-- is always worth more than mending it.
local function fuse(leg, body)
  local forecast = Fuse.forecast(leg.moon, body)
  if #forecast.scars == 0 then return Work.spall(leg, body) end

  local event = Seats.rim_event(leg, body)
  event.integrity = body.integrity
  event.returned = leg.moon:fuse(forecast.returned, forecast.scars)
  leg:emit("fused", event)
  body.dead = true
end

-- By kind of body, then by verb. `finish(leg, body)` runs once, when the time is up. A body that
-- it leaves on the Moon would be done again, so it must unlatch it or make it dead.
local JOBS = {
  invader = {
    pull = { seconds = Numbers.work.pluck_seconds, finish = pluck },
    push = { seconds = Numbers.work.crush_seconds, finish = crush },
  },
  fragment = {
    pull = { seconds = Numbers.work.lift_seconds, finish = lift },
    push = { seconds = Numbers.work.fuse_seconds, finish = fuse },
  },
}

function Work.step(leg)
  local body, verb = leg.staff.working, leg.staff.verb
  if not body then return end

  if body.work_verb ~= verb then body.work, body.work_verb = 0, verb end
  local job = JOBS[body.kind] and JOBS[body.kind][verb]
  if not job then return end

  body.work = math.min(1, body.work + Numbers.STEP / job.seconds)
  if body.work >= 1 then job.finish(leg, body) end
end

return Work
