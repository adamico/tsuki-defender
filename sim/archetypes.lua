-- The four invaders. They differ only in numbers.
local Freeze = require("sim.freeze")
local Numbers = require("sim.numbers")

local Archetypes = {}

-- entry_k is the range of an invader's entry speed, as a share of the speed that makes it hot.
Archetypes.ALL = Freeze.deep({
  pest = { size = 0.5, density = 1, entry_k = { 0.30, 0.50 }, score = 100 },
  dart = { size = 1.0, density = 1, entry_k = { 1.10, 1.25 }, score = 200 },
  bolide = { size = 1.2, density = 5, entry_k = { 1.20, 1.50 }, score = 500 },
  leech = { size = 1.5, density = 5, entry_k = { 0.45, 0.65 }, score = 300 },
})

Archetypes.NAMES = Freeze.deep({ "pest", "dart", "bolide", "leech" })

function Archetypes.get(name)
  return Archetypes.ALL[name] or error("no such archetype: " .. tostring(name))
end

function Archetypes.radius(name)
  return Archetypes.get(name).size * Numbers.invader.hull / 2
end

function Archetypes.mass(name)
  local archetype = Archetypes.get(name)
  return archetype.size ^ 2 * archetype.density
end

return Archetypes
