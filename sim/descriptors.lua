-- The legs, as data. A key that is missing means the leg doesn't have that thing: no `tsuki` is
-- no Moon and no gravity, and a `tsuki` with no `bearing` has no sun. Waves need a Moon to aim at.
local Freeze = require("sim.freeze")
local MoonWaves = require("sim.moon_waves")
local Numbers = require("sim.numbers")

local SIDE = Numbers.arena.side

local Descriptors = {}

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

Descriptors.ALL = { Descriptors.MOON }

return Descriptors
