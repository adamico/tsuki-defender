-- The drift of a leg whose waves have a `soft`: how wide the Moon's soft arc is while that wave is on, in
-- degrees. In the pause after a wave there is a warning, and then the arc slides to the next one's width.
local Numbers = require("sim.numbers")
local Seats = require("sim.seats")
local Work = require("sim.work")

local STEP = Numbers.STEP
local WARNING = Numbers.drift.warning_seconds
local SLIDE = Numbers.drift.slide_seconds

local Drift = {}
Drift.__index = Drift

-- Whether these waves have a drift. All of them do or none does.
local function has_widths(waves)
  local any = false
  for _, wave in ipairs(waves.list) do any = any or wave.soft ~= nil end
  if not any then return false end

  for index, wave in ipairs(waves.list) do
    if not wave.soft then error("wave " .. index .. " has no soft arc, and others do") end
    if index < #waves.list and (wave.breather_time or waves.defaults.breather_time) < WARNING + SLIDE then
      error("the pause after wave " .. index .. " is too short for the soft arc to drift")
    end
  end
  return true
end

function Drift:rest_at(index)
  local list = self.waves.list
  self.index = index
  self.soft = list[index].soft
  self.to = list[index + 1] and list[index + 1].soft -- where it goes next, nil if nowhere
  self.clock = 0                                     -- seconds into the pause
end

-- `first` is the wave to start at. nil if the waves have no drift.
function Drift.new(waves, first)
  if not has_widths(waves) then return nil end
  local drift = setmetatable({ waves = waves }, Drift)
  drift:rest_at(first or 1)
  return drift
end

-- Whether what is about to change is being pointed out.
function Drift:is_warning()
  return self.clock > 0 and self.clock <= WARNING
end

-- Only pieces can be left behind: a wave isn't over while an invader is there.
local function shake_off(leg)
  for _, body in ipairs(leg.bodies) do
    if body.latched and not Seats.holds(leg.moon, body) then Work.spall(leg, body) end
  end
end

function Drift.step(leg)
  local drift, wave = leg.drift, leg.wave
  if wave.state == "running" and wave.index ~= drift.index then drift:rest_at(wave.index) end
  if wave.state ~= "breather" or not drift.to then return end

  local before = drift.clock
  drift.clock = before + STEP
  if drift.clock <= WARNING then return end
  if before <= WARNING then leg:emit("drifting", { from = drift.soft, to = drift.to }) end

  local slid = math.min(1, (drift.clock - WARNING) / SLIDE)
  leg.moon:set_soft(drift.soft + (drift.to - drift.soft) * slid)
  shake_off(leg)
  if slid == 1 then drift.to = nil end
end

return Drift
