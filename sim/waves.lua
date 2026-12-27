-- The wave clock, for a leg whose descriptor has `waves`. It telegraphs each invader, sends it in,
-- and goes on to the next wave after a breather once the arena is clear of invaders.
local Archetypes = require("sim.archetypes")
local Entry = require("sim.entry")
local Numbers = require("sim.numbers")

local STEP = Numbers.STEP

local Waves = {}

-- `first` is the wave to start at. The state is "ready" until the first step, then "running" or
-- "breather", and "won" once the last wave is cleared. Nothing is rolled here, so a leg can be
-- built without dice.
function Waves.new(descriptor, first)
  local index = first or 1
  if not descriptor.list[index] then error("no such wave: " .. tostring(index)) end
  return {
    descriptor = descriptor,
    index = index,
    count = #descriptor.list,
    state = "ready",
    queue = {},      -- archetypes still to be telegraphed, the next one last
    telegraphs = {}, -- { archetype, x, y, entry, time left }, the next to arrive first
    next_in = 0,
    breather = 0,
    announce = 0,    -- how long the announcement still shows
  }
end

local function rule(wave, name)
  return wave.descriptor.list[wave.index][name] or wave.descriptor.defaults[name]
end

local function roll(leg, range)
  return range[1] + leg.rng() * (range[2] - range[1])
end

local function build_queue(leg, invaders)
  local queue = {}
  for _, entry in ipairs(invaders) do
    for _ = 1, entry[2] do queue[#queue + 1] = entry[1] end
  end
  for i = #queue, 2, -1 do
    local j = math.floor(leg.rng() * i) + 1
    queue[i], queue[j] = queue[j], queue[i]
  end
  return queue
end

local function start(leg, wave, index, delay)
  wave.index = index
  wave.state = "running"
  wave.queue = build_queue(leg, rule(wave, "invaders"))
  wave.next_in = delay or roll(leg, rule(wave, "spawn_interval"))
  wave.announce = rule(wave, "announce_time")
  leg:emit("wave_started", { index = index, count = wave.count, final = index == wave.count })
end

-- The side of the Moon to aim at: anywhere on the lit half or on the dark one. Without a sun,
-- anywhere at all.
local function pick_angle(leg, wave)
  local sun = leg.descriptor.tsuki.bearing
  if not sun then return leg.rng() * 2 * math.pi end

  local middle = leg.rng() < rule(wave, "lit_bias") and sun or sun + math.pi
  return middle + (leg.rng() - 0.5) * math.pi
end

-- Everything about the arrival is rolled here, so what is shown is what comes.
local function telegraph(leg, wave)
  local name = table.remove(wave.queue)
  local entry = leg:roll_entry(name, pick_angle(leg, wave))
  local at = Entry.launch(leg, Archetypes.radius(name), entry.angle, entry.impact_parameter)
  wave.telegraphs[#wave.telegraphs + 1] = {
    archetype = name, x = at.x, y = at.y, entry = entry, time = rule(wave, "telegraph_lead_time"),
  }
  leg:emit("telegraph", { archetype = name, x = at.x, y = at.y })
end

local function send_in_due(leg, wave)
  for _, shown in ipairs(wave.telegraphs) do shown.time = shown.time - STEP end
  while wave.telegraphs[1] and wave.telegraphs[1].time <= 0 do
    local due = table.remove(wave.telegraphs, 1)
    leg:spawn_invader(due.archetype, due.entry)
    leg:emit("spawned", { archetype = due.archetype, x = due.x, y = due.y })
  end
end

-- Loose pieces of the Moon don't count: only invaders keep a wave going.
local function is_cleared(leg, wave)
  if #wave.queue > 0 or #wave.telegraphs > 0 then return false end
  for _, body in ipairs(leg.bodies) do
    if body.kind == "invader" then return false end
  end
  return true
end

local function run(leg, wave)
  send_in_due(leg, wave)
  if #wave.queue > 0 then
    wave.next_in = wave.next_in - STEP
    if wave.next_in <= 0 then
      telegraph(leg, wave)
      wave.next_in = roll(leg, rule(wave, "spawn_interval"))
    end
  end
  if not is_cleared(leg, wave) then return end

  local final = wave.index == wave.count
  leg:emit("wave_cleared", { index = wave.index, count = wave.count, final = final })
  wave.state = final and "won" or "breather"
  wave.breather = rule(wave, "breather_time")
end

function Waves.step(leg)
  local wave = leg.wave
  wave.announce = math.max(0, wave.announce - STEP)

  if wave.state == "ready" then
    start(leg, wave, wave.index, rule(wave, "initial_delay"))
  elseif wave.state == "running" then
    run(leg, wave)
  elseif wave.state == "breather" then
    wave.breather = wave.breather - STEP
    if wave.breather <= 0 then start(leg, wave, wave.index + 1) end
  end
end

return Waves
