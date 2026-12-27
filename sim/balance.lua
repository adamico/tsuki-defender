-- Bounds the leg's numbers must keep to be playable. Checked at start-up, for every leg.
local Archetypes = require("sim.archetypes")
local Descriptors = require("sim.descriptors")
local Leg = require("sim.leg")
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

-- How many times the Moon's `grav_ceil` the rat's acceleration must be, or the field wins.
local ESCAPE_RATIO = 8.34

local Balance = {}

local function need(ok, rule, got, bound)
  if not ok then error(string.format("balance: %s (%.2f against %.2f)", rule, got, bound)) end
end

-- An invader is either always hot on arrival or never, whatever speed it rolls.
local function check_invaders(grav_ceil)
  for _, name in ipairs(Archetypes.NAMES) do
    local range = Archetypes.get(name).entry_k
    if range[2] > 1 then
      need(range[1] > 1, "a fast invader must arrive hot: " .. name, range[1], 1)
    else
      local hot = Physics.hot_speed(Archetypes.mass(name))
      local landing = Physics.length(range[2] * hot, grav_ceil)
      need(landing < hot, "falling must not make a slow invader hot: " .. name, landing, hot)
    end
  end
end

local function check_leg(descriptor)
  if not descriptor.tsuki then return end

  local leg = Leg.new(descriptor)
  local rat = Numbers.rat
  local acceleration = rat.thrust / rat.mass
  local turn = rat.max_speed ^ 2 / acceleration + 2 * rat.radius
  local corridor = math.min(leg.arena.w, leg.arena.h) / 2 - leg.moon.radius
  need(corridor >= turn, "the rat must be able to turn between the Moon and the Edge", corridor, turn)

  need(leg.gravity.reach > leg.moon.radius, "gravity must reach past the Moon's surface",
    leg.gravity.reach, leg.moon.radius)
  check_invaders(descriptor.tsuki.grav_ceil)

  local pull = descriptor.tsuki.grav_ceil * ESCAPE_RATIO
  need(pull <= acceleration, "the rat's engine must beat the Moon's gravity", pull, acceleration)
end

function Balance.check()
  for _, descriptor in ipairs(Descriptors.ALL) do check_leg(descriptor) end
end

return Balance
