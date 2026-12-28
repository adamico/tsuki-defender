-- The rat: the body the player flies.
local Body = require("sim.body")
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local STEP = Numbers.STEP
local MAX_SPEED = Numbers.rat.max_speed
local THRUST = Numbers.rat.thrust
local LEAN_GAIN = Numbers.rat.lean_gain
local EASE_GAIN = Numbers.rat.ease_gain

local MAX_DAMAGE = Numbers.rat.max_damage
local INVULNERABLE_SECONDS = Numbers.rat.invulnerable_seconds

local Pilot = {}

function Pilot.new(descriptor)
  local pilot = Body.new({
    kind = "pilot",
    x = descriptor.x,
    y = descriptor.y,
    mass = Numbers.rat.mass,
    radius = Numbers.rat.radius,
  })
  pilot.asked_move = { x = 0, y = 0 } -- the move asked for in this step
  pilot.health = descriptor.health
  pilot.max_health = descriptor.health
  pilot.perch = nil -- while it rests on top of the Moon, the way out of the Moon there and the slope
  pilot.perch_cd = 0 -- seconds before it can perch
  pilot.invuln = 0 -- seconds left in which nothing can hurt it
  return pilot
end

-- At the speed cap only the part of the thrust that would add speed is dropped. So the ship can
-- still turn and brake there, and nothing ever slows it down but the player.
local function push(pilot, move)
  local fx, fy = move.x * THRUST, move.y * THRUST
  local speed = Physics.length(pilot.vel.x, pilot.vel.y)
  if speed <= MAX_SPEED * math.min(1, Physics.length(move.x, move.y)) then return fx, fy end

  local ux, uy = pilot.vel.x / speed, pilot.vel.y / speed
  local along = math.max(0, fx * ux + fy * uy)
  return fx - along * ux, fy - along * uy
end

-- A course names a velocity, and the motor closes a share of the gap to it each step. The gap is
-- the same whatever opened it, so the ship also comes back from a bounce or a pull. The motor is
-- no stronger than a push's, so either can win for a while.
local function chase(pilot, move)
  local asked_x, asked_y = move.x * MAX_SPEED, move.y * MAX_SPEED
  local leaning = Physics.length(asked_x, asked_y) >= Physics.length(pilot.vel.x, pilot.vel.y)
  local pull = pilot.mass * (leaning and LEAN_GAIN or EASE_GAIN) / STEP
  local fx, fy = (asked_x - pilot.vel.x) * pull, (asked_y - pilot.vel.y) * pull

  local force = Physics.length(fx, fy)
  if force <= THRUST then return fx, fy end
  return fx / force * THRUST, fy / force * THRUST
end

-- What touching `other` does to the rat's health. Something must be hot: the other body or, if
-- that is cold, the rat itself. The damage is what the hot one carries above being hot. Call it
-- before the contact changes any speed.
function Pilot.hurt(leg, other, x, y)
  local pilot = leg.pilot
  local killer = Physics.is_hot(other) and other or pilot
  if pilot.invuln > 0 or not Physics.is_hot(killer) then return end

  local excess = Physics.excess_damage(Physics.kinetic_energy(killer))
  local damage = math.min(pilot.health, MAX_DAMAGE, excess)
  pilot.health = pilot.health - damage
  pilot.invuln = INVULNERABLE_SECONDS
  leg:emit("pilot_hit", { x = x, y = y, damage = damage, health = pilot.health })
end

local function is_asking(move)
  return move.x ~= 0 or move.y ~= 0
end

function Pilot.fly(leg, move)
  local pilot = leg.pilot
  pilot.invuln = math.max(0, pilot.invuln - STEP)
  if is_asking(move) and not is_asking(pilot.asked_move) then
    leg:emit("thrust", { x = pilot.x, y = pilot.y })
  end
  pilot.asked_move.x, pilot.asked_move.y = move.x, move.y

  local steer = move.course and chase or push
  local fx, fy = steer(pilot, move)
  pilot.force.x = pilot.force.x + fx
  pilot.force.y = pilot.force.y + fy
end

return Pilot
