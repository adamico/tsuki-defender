-- Tsuki. Its surface is a ring: what a body meets at each place on the rim, worked out once.
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")
local Scars = require("sim.scars")

local LIT, DARK, NEUTRAL = "lit", "dark", "neutral"

-- The lightest and darkest thresholds of the 4x4 dither the Moon was first drawn with.
local FULL_LIGHT = 15.5 / 16
local NO_LIGHT = 0.5 / 16
local FLAT = 1e-9 -- sin(pi) isn't quite 0

local Moon = {}
Moon.__index = Moon

local function clamp(value, low, high)
  return math.max(low, math.min(high, value))
end

-- What the penumbra counts as. A sun in front of the arena's plane (phase
-- above 0) gives it to the lit side, one behind to the dark side.
local function penumbra_surface(tilt)
  if tilt > FLAT then return LIT end
  if tilt < -FLAT then return DARK end
  return NEUTRAL
end

-- The sun a descriptor asks for, nil if there is none. A band wider than the Moon would leave it no
-- lit side, and one of nothing can't be drawn or divided by.
local function sun_of(descriptor)
  if not descriptor.bearing then return nil end
  return { bearing = descriptor.bearing, phase = descriptor.phase,
    band = clamp(descriptor.band, 1, descriptor.radius) }
end

local function build_ring(radius, sun)
  local count = math.ceil(2 * math.pi * radius)
  local ring = {}
  if not sun then
    for i = 1, count do ring[i] = NEUTRAL end
    return ring
  end

  local band = sun.band
  local sun_reach = radius * math.cos(sun.phase)
  local penumbra = penumbra_surface(math.sin(sun.phase))
  for i = 1, count do
    local angle = (i - 1) * 2 * math.pi / count
    local light = clamp((sun_reach * math.cos(angle - sun.bearing) + band) / (2 * band), 0, 1)
    ring[i] = light > FULL_LIGHT and LIT or light <= NO_LIGHT and DARK or penumbra
  end
  return ring
end

-- The bearings where the lit side starts and stops. None if it has no ends.
local function find_lit_ends(ring)
  local ends = {}
  for i, surface in ipairs(ring) do
    local before, after = ring[(i - 2) % #ring + 1], ring[i % #ring + 1]
    if surface == LIT and (before ~= LIT or after ~= LIT) then
      ends[#ends + 1] = (i - 0.5) * 2 * math.pi / #ring
    end
  end
  return ends
end

function Moon.new(descriptor, arena)
  local sun = sun_of(descriptor)
  local ring = build_ring(descriptor.radius, sun)
  return setmetatable({
    x = arena.w / 2,
    y = arena.h / 2,
    vel = { x = 0, y = 0 },
    mass = math.huge,
    static = true,
    radius = descriptor.radius,
    sun = sun, -- bearing, band and phase
    ring = ring,
    lit_ends = find_lit_ends(ring),
    scars = Scars.new(ring, descriptor.radius), -- their depths sum to the integrity lost
    integrity = descriptor.integrity,
    max_integrity = descriptor.integrity,
  }, Moon)
end

-- Takes integrity away, never more than is left, and returns how much that was. It leaves a scar at
-- this bearing, as wide as the body that did it.
function Moon:lose(amount, bearing, body_radius)
  local lost = math.min(self.integrity, amount)
  self.integrity = self.integrity - lost
  self.scars:cut(bearing, body_radius, lost)
  return lost
end

-- Gives integrity back, never above what the Moon started with, and returns how much that was.
local function restore(moon, amount)
  local gained = math.min(moon.max_integrity - moon.integrity, amount)
  moon.integrity = moon.integrity + gained
  return gained
end

-- Gives back what a body of this radius ate here, which closes the hole it dug.
function Moon:give_back(amount, bearing, body_radius)
  local gained = restore(self, amount)
  self.scars:uncut(bearing, body_radius, gained)
  return gained
end

-- Takes in what a fuse returns, into these scars, one after the other.
function Moon:fuse(amount, scars)
  local gained = restore(self, amount)
  self.scars:fill(scars, gained)
  return gained
end

-- Takes what a body that hit with this energy costs, where it hit. Returns the integrity really lost.
function Moon:crater(energy, bearing, body_radius)
  return self:lose(Physics.excess_damage(energy), bearing, body_radius)
end

-- One step of one invader eating where it sits. Returns what it got, which is what the Moon lost.
function Moon:feed(bearing, body_radius)
  return self:lose(self.max_integrity / Numbers.moon.eat_seconds * Numbers.STEP, bearing, body_radius)
end

-- The segment of the ring on the side of the Moon that dx, dy points to.
function Moon:segment_toward(dx, dy)
  local turn = math.atan(dy, dx) / (2 * math.pi) % 1
  return math.floor(turn * #self.ring) % #self.ring + 1
end

-- "lit", "dark" or "neutral": what a body meets there.
function Moon:surface_toward(dx, dy)
  return self.ring[self:segment_toward(dx, dy)]
end

-- An event of a body at the rim toward nx, ny: where that is, and the way out of the Moon.
function Moon:rim_event(body, nx, ny)
  return { body = body, x = self.x + nx * self.radius, y = self.y + ny * self.radius,
    nx = nx, ny = ny }
end

return Moon
