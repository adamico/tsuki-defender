-- Crumbs that drift off the lit arc. They say nothing about the rules.
local Bites = require("moon.bites")
local Numbers = require("sim.numbers")

local Motes = { on = {} }

local PER_SECOND = 32 -- off a Moon that is lit all round
local SPREAD = 30     -- degrees, either way from straight out

function Motes.each_step(leg)
  local moon = leg.moon
  if not moon or math.random() >= PER_SECOND * Numbers.STEP then return end
  -- One place on the whole rim, so that a wider soft arc gives off more.
  local segment = math.random(#moon.ring)
  if moon.ring[segment] ~= "lit" then return end

  local bearing = (segment - 0.5) / #moon.ring * 2 * math.pi
  local r = moon.radius - Bites.cut_of(moon.scars.depths[segment]) - 1
  ParticleManager.spawn(moon.x + math.cos(bearing) * r, moon.y + math.sin(bearing) * r, {
    num = 1,
    colors = { Colors.YELLOW, Colors.YELLOW, Colors.ORANGE, Colors.WHITE },
    speed_range = { 6, 16 },
    angle_range = { math.deg(bearing) + (2 * math.random() - 1) * SPREAD },
    lifetime_range = { 1.5, 3.5 },
    radius_range = { 1, 3 },
  })
end

return Motes
