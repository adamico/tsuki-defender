-- The legs, as data. A key that is missing means the leg doesn't have that thing: no `tsuki` is
-- no Moon and no gravity, and a `tsuki` with no `bearing` has no sun. Waves need a Moon to aim at.
-- Waves with a `soft` are a drift (sim/drift.lua).
local Freeze = require("sim.freeze")
local MoonWaves = require("sim.moon_waves")
local Numbers = require("sim.numbers")

local SIDE = Numbers.arena.side

local Descriptors = {}

-- What Waxing Moon and Waning Moon have in common, with a soft arc that stands still. Nothing in the game
-- plays it (ADR 0020). The specs do, for all that has nothing to do with a drift.
Descriptors.MOON = Freeze.deep({
  name = "Tsuki Defense",
  arena = { w = SIDE, h = SIDE, edges = { x = "mirror", y = "mirror" } },
  pilot = { x = Numbers.rat.spawn_x, y = SIDE / 2, health = Numbers.rat.start_health },
  tsuki = {
    radius = Numbers.moon.radius,
    integrity = Numbers.moon.start_integrity,
    grav_ceil = Numbers.moon.grav_ceil,
    bearing = math.pi, -- the sun is on the left
    band = Numbers.moon.band,
    phase = 0,
  },
  starfield = true,
  spawn_in = Numbers.rat.spawn_in,
  waves = MoonWaves,
})

local function copy(data)
  local own = {}
  for key, value in pairs(data) do own[key] = value end
  return own
end

-- The same, except that each wave has a soft arc of its own, this many degrees wide, instead of a
-- phase for the sun.
local function with_drift(name, widths)
  local leg = copy(Descriptors.MOON)
  leg.name = name
  leg.tsuki = copy(leg.tsuki)
  leg.tsuki.phase = nil
  leg.waves = { defaults = MoonWaves.defaults, list = {} }
  for index, wave in ipairs(MoonWaves.list) do
    leg.waves.list[index] = copy(wave)
    leg.waves.list[index].soft = widths[index]
  end
  return Freeze.deep(leg)
end

Descriptors.WAXING = with_drift("Waxing Moon", { 168, 184, 200, 216, 232 })
Descriptors.WANING = with_drift("Waning Moon", { 232, 216, 200, 184, 168 })

Descriptors.ALL = { Descriptors.MOON, Descriptors.WAXING, Descriptors.WANING }

return Descriptors
