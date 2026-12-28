-- The whole run, stepped at 60 Hz with what the pilot asks for: the score, and what follows
-- the end of a leg. It knows nothing of the engine.
local Descriptors = require("sim.descriptors")
local Leg = require("sim.leg")
local Numbers = require("sim.numbers")

local STEP = Numbers.STEP
local INTEGRITY_BONUS = Numbers.journey.integrity_bonus

local NO_INTENT = {}

local Journey = {}
Journey.__index = Journey

-- options.rng: returns a number in [0, 1). options.leg: a descriptor, by default the Moon leg.
-- options.wave: the wave to start at, by default the first.
function Journey.new(options)
  return setmetatable({
    rng = options.rng,
    leg = Leg.new(options.leg or Descriptors.MOON, options.rng, options.wave),
    events = {},
    score = 0,
    seconds = 0,  -- played so far
    over = false,
    result = nil, -- once over, how the final score was reached
  }, Journey)
end

function Journey:finish(outcome)
  local moon = self.leg.moon
  local integrity = outcome == "won" and moon and math.floor(moon.integrity + 0.5) or 0
  local bonus = integrity * INTEGRITY_BONUS
  local wave = self.leg.wave
  self.over = true
  self.result = {
    outcome = outcome,
    points = self.score,
    integrity = integrity, -- in whole points, so that the sum on the end screen adds up
    integrity_bonus = INTEGRITY_BONUS,
    bonus = bonus,
    total = self.score + bonus,
    seconds = self.seconds,
    wave = wave and wave.index or 1, -- the one it reached
  }
end

-- intent.move is { x, y }, at most 1 long. Whatever is left out isn't asked for.
-- `events` holds what this step reported, until the next one. Returns "won" or "lost" on the
-- step that ends the run: `over` is true, and stepping it does nothing more.
function Journey:step(intent)
  self.events = {}
  if self.over then return nil end

  local outcome = self.leg:step(intent or NO_INTENT)
  self.events = self.leg.events
  self.seconds = self.seconds + STEP
  self.score = self.score + self.leg.earned
  self.leg.earned = 0
  if outcome then self:finish(outcome) end
  return outcome
end

return Journey
