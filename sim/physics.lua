-- What moves bodies. It reads x, y (a body's centre), vel, force, mass, radius and static, and
-- nothing else (ADR 0005). Contact can't move a static body, but its mass still counts for the
-- energy of an impact.
local Numbers = require("sim.numbers")

local STEP = Numbers.STEP
local HOT_ENERGY = Numbers.contact.hot_energy
local EXCESS_COST = Numbers.contact.excess_cost
local BURST_ENERGY = Numbers.contact.burst_energy
local GRIP_FORCE = Numbers.staff.grip_force
local SERVO_STIFFNESS = Numbers.staff.servo_stiffness
local SERVO_DAMPING = Numbers.staff.servo_damping

local Physics = {}

function Physics.length(x, y)
  return math.sqrt(x * x + y * y)
end

function Physics.kinetic_energy(body)
  return 0.5 * body.mass * (body.vel.x ^ 2 + body.vel.y ^ 2)
end

-- A hot body destroys what it strikes. Its whole energy counts, however slanted the contact.
function Physics.is_hot(body)
  return Physics.kinetic_energy(body) > HOT_ENERGY
end

-- The speed above which a body of this mass is hot.
function Physics.hot_speed(mass)
  return math.sqrt(2 * HOT_ENERGY / mass)
end

-- What a hit with this energy takes, from the Moon's integrity or the rat's health: only what is
-- above being hot counts.
function Physics.excess_damage(energy)
  return math.max(0, energy / HOT_ENERGY - 1) * EXCESS_COST
end

-- The energy an impact needs to burst this body, and what doing it costs.
function Physics.burst_cost(body)
  return body.mass * BURST_ENERGY
end

-- The mass two bodies have when only the motion between them counts.
local function reduced_mass(a, b)
  return 1 / (1 / a.mass + 1 / b.mass)
end

-- What two bodies can do to each other at this contact. Only the speed they close at counts, so
-- a graze carries little.
function Physics.impact_energy(a, b, contact)
  return 0.5 * reduced_mass(a, b) * contact.closing ^ 2
end

-- Slows a moving body by an amount of energy. It keeps its direction.
function Physics.spend_energy(body, cost)
  local energy = Physics.kinetic_energy(body)
  local scale = math.sqrt(math.max(0, energy - cost) / energy)
  body.vel.x, body.vel.y = body.vel.x * scale, body.vel.y * scale
end

-- A damped spring that draws `body` to x, y, as strong as the beam's grip at most. vx, vy is the
-- body's speed against what holds the spring, and `mass` is what swings on it.
local function spring(body, x, y, vx, vy, mass)
  local damping = SERVO_DAMPING * math.sqrt(mass)
  local fx = SERVO_STIFFNESS * (x - body.x) - damping * vx
  local fy = SERVO_STIFFNESS * (y - body.y) - damping * vy
  local force = Physics.length(fx, fy)
  if force <= GRIP_FORCE then return fx, fy end
  return fx / force * GRIP_FORCE, fy / force * GRIP_FORCE
end

-- The beam's grip on a loose body. `ship` feels all of it in return, so the two swing against
-- each other, and the damping is for the pair and not for the body alone.
function Physics.servo(body, ship, x, y)
  local fx, fy = spring(body, x, y, body.vel.x - ship.vel.x, body.vel.y - ship.vel.y,
    reduced_mass(body, ship))
  body.force.x, body.force.y = body.force.x + fx, body.force.y + fy
  ship.force.x, ship.force.y = ship.force.x - fx, ship.force.y - fy
end

-- The beam's grip on a latched body. The Moon holds that one, so it is the ship that is drawn, to
-- `distance` from it on whichever side it is.
function Physics.moor(ship, body, distance)
  local dx, dy = ship.x - body.x, ship.y - body.y
  local d = Physics.length(dx, dy)
  if d == 0 then return end

  local fx, fy = spring(ship, body.x + dx / d * distance, body.y + dy / d * distance,
    ship.vel.x, ship.vel.y, ship.mass)
  ship.force.x, ship.force.y = ship.force.x + fx, ship.force.y + fy
end

function Physics.integrate(body)
  body.vel.x = body.vel.x + body.force.x / body.mass * STEP
  body.vel.y = body.vel.y + body.force.y / body.mass * STEP
  body.x = body.x + body.vel.x * STEP
  body.y = body.y + body.vel.y * STEP
end

-- How two bodies meet: overlapping, and closing in on each other. nil otherwise.
-- nx, ny points from a to b.
function Physics.contact(a, b)
  local dx, dy = b.x - a.x, b.y - a.y
  local reach = a.radius + b.radius
  local d2 = dx * dx + dy * dy
  if d2 == 0 or d2 >= reach * reach then return nil end

  local d = math.sqrt(d2)
  local nx, ny = dx / d, dy / d
  local closing = (a.vel.x - b.vel.x) * nx + (a.vel.y - b.vel.y) * ny
  if closing <= 0 then return nil end

  return { nx = nx, ny = ny, closing = closing, overlap = reach - d }
end

-- The event for a contact(other, body), with nx, ny pointing out of what the body met. Build it
-- before bump moves the bodies.
function Physics.contact_event(body, other, contact)
  return {
    body = body,
    other = other,
    x = body.x - contact.nx * body.radius,
    y = body.y - contact.ny * body.radius,
    nx = contact.nx,
    ny = contact.ny,
    speed = contact.closing,
  }
end

local function inverse_mass(body)
  return body.static and 0 or 1 / body.mass
end

-- Bounces two bodies off each other and moves them apart, the lighter one more.
function Physics.bump(a, b, contact, restitution)
  local inverse_a, inverse_b = inverse_mass(a), inverse_mass(b)
  local impulse = (1 + restitution) * contact.closing / (inverse_a + inverse_b)
  local shift = contact.overlap / (inverse_a + inverse_b)
  local nx, ny = contact.nx, contact.ny

  a.vel.x = a.vel.x - impulse * inverse_a * nx
  a.vel.y = a.vel.y - impulse * inverse_a * ny
  b.vel.x = b.vel.x + impulse * inverse_b * nx
  b.vel.y = b.vel.y + impulse * inverse_b * ny

  a.x = a.x - shift * inverse_a * nx
  a.y = a.y - shift * inverse_a * ny
  b.x = b.x + shift * inverse_b * nx
  b.y = b.y + shift * inverse_b * ny
end

return Physics
