-- One leg being played: what its descriptor gives it, its bodies, and the order of a step.
local Archetypes = require("sim.archetypes")
local Arena = require("sim.arena")
local Body = require("sim.body")
local BodyContact = require("sim.body_contact")
local Drift = require("sim.drift")
local Entry = require("sim.entry")
local Fragment = require("sim.fragment")
local Gravity = require("sim.gravity")
local Invader = require("sim.invader")
local Moon = require("sim.moon")
local MoonContact = require("sim.moon_contact")
local Numbers = require("sim.numbers")
local Perch = require("sim.perch")
local Physics = require("sim.physics")
local Pilot = require("sim.pilot")
local Seats = require("sim.seats")
local Staff = require("sim.staff")
local Theft = require("sim.theft")
local Waves = require("sim.waves")
local Work = require("sim.work")

local STEP = Numbers.STEP
local BUILDERS = { invader = Invader.new, fragment = Fragment.new }
local NO_INTENT = {}
local NO_MOVE = { x = 0, y = 0 }

local Leg = {}
Leg.__index = Leg

-- `first_wave` is the wave to start at, for a leg that has waves.
function Leg.new(descriptor, rng, first_wave)
  local tsuki = descriptor.tsuki
  local drift = tsuki and descriptor.waves and Drift.new(descriptor.waves, first_wave)
  local moon = tsuki and Moon.new(tsuki, descriptor.arena, drift and drift.soft)
  local pilot = Pilot.new(descriptor.pilot)
  local spawn_in = descriptor.spawn_in
  return setmetatable({
    descriptor = descriptor,
    rng = rng,
    arena = Arena.new(descriptor.arena),
    moon = moon,
    gravity = moon and Gravity.new(moon, tsuki.grav_ceil, descriptor.arena),
    pilot = pilot,
    bodies = spawn_in and {} or { pilot }, -- every body in play, the pilot first
    pilot_in_play = not spawn_in,
    spawning = spawn_in and 0, -- seconds into the pilot's spawn, nil once it is over
    staff = Staff.new(pilot),
    wave = descriptor.waves and Waves.new(descriptor.waves, first_wave),
    drift = drift, -- nil if the soft arc never changes
    events = {},
    earned = 0, -- score the journey hasn't counted yet
    widest = {}, -- impact parameters, by archetype, once asked for
  }, Leg)
end

-- Puts a body on the board: x, y, and vx, vy if it moves. An invader is kind = "invader" and
-- the name of its archetype, a piece of the Moon is kind = "fragment", a radius and the integrity
-- it carries, and any other body needs a radius and a mass.
function Leg:place(fields)
  local build = BUILDERS[fields.kind] or Body.new
  local body = build(fields)
  self.bodies[#self.bodies + 1] = body
  return body
end

-- Sends an invader in from the Edge. `entry` says how: `angle`, the side of the Moon it aims at,
-- `impact_parameter`, how far its line passes from the centre, and `entry_k`, its share of hot speed.
function Leg:spawn_invader(name, entry)
  local start = Entry.launch(self, Archetypes.radius(name), entry.angle, entry.impact_parameter)
  local speed = entry.entry_k * Physics.hot_speed(Archetypes.mass(name))
  return self:place({ kind = "invader", name = name, x = start.x, y = start.y,
    vx = start.dir_x * speed, vy = start.dir_y * speed })
end

-- The entry of an invader aimed at `angle`, with the rest rolled.
function Leg:roll_entry(name, angle)
  local range = Archetypes.get(name).entry_k
  local side = self.rng() < 0.5 and -1 or 1
  return {
    angle = angle,
    impact_parameter = side * self.rng() * self:max_impact_parameter(name),
    entry_k = range[1] + self.rng() * (range[2] - range[1]),
  }
end

-- How far from the Moon's centre this invader's line can pass and still end at the Moon.
function Leg:max_impact_parameter(name)
  if not self.widest[name] then
    local fastest = Archetypes.get(name).entry_k[2] * Physics.hot_speed(Archetypes.mass(name))
    self.widest[name] = Entry.max_impact_parameter(self.gravity, Archetypes.radius(name), fastest)
  end
  return self.widest[name]
end

-- Reports something that happened in this step, for sound and particles.
function Leg:emit(name, event)
  event.name = name
  self.events[#self.events + 1] = event
end

-- Whether contact can't destroy this body: the pilot, and whatever the staff holds.
function Leg:spared(body)
  return body == self.pilot or body == self.staff.held
end

-- Destroys a body. It leaves the board at the end of the step. `on` is what it died against,
-- "moon", "body" or "crush", and nx, ny points out of that if it is known. It scores only if the
-- beam ever touched it.
function Leg:burst(body, on, nx, ny)
  if body.dead then return end
  body.dead = true
  if body.touched then self.earned = self.earned + body.score_value end
  self:emit("burst", { body = body, archetype = body.name, on = on, x = body.x, y = body.y,
    vx = body.vel.x, vy = body.vel.y, nx = nx, ny = ny })
  Theft.drop(self, body)
end

-- Whether something keeps this body where it is, so that it neither falls nor moves.
local function at_rest(body)
  return body.latched or body.perch
end

-- A dead body touches nothing, and neither does one sinking into the Moon.
local function touchable(body)
  return not (body.dead or body.sinking)
end

-- Whether two bodies go through each other: a piece that has just been freed and anything, or a
-- thief on the run and its neighbours on the rim, which would otherwise wedge it in.
local function pass(a, b)
  return a.slip_cd > 0 or b.slip_cd > 0
    or (a.fleeing and b.latched) or (b.fleeing and a.latched)
end

-- Each body against every later one, then against the Moon.
function Leg:resolve_contacts()
  for i, body in ipairs(self.bodies) do
    for j = i + 1, #self.bodies do
      local other = self.bodies[j]
      if touchable(body) and touchable(other) and not pass(body, other) then
        BodyContact.strike(self, body, other)
      end
    end
    if self.moon and touchable(body) then MoonContact.strike(self, body) end
  end
end

function Leg:remove_dead()
  local kept = 0
  local count = #self.bodies
  for i = 1, count do
    local body = self.bodies[i]
    self.bodies[i] = nil
    if not body.dead then
      kept = kept + 1
      self.bodies[kept] = body
    end
  end
end

-- The pilot appears part-way through its spawn, and the waves wait for the end of it.
function Leg:spawn_pilot()
  local pilot, spawn_in = self.pilot, self.descriptor.spawn_in
  if self.spawning == 0 then self:emit("pilot_spawning", { x = pilot.x, y = pilot.y }) end

  self.spawning = self.spawning + STEP
  if not self.pilot_in_play and self.spawning >= spawn_in.pilot then
    self.pilot_in_play = true
    table.insert(self.bodies, 1, pilot)
    self:emit("pilot_spawned", { x = pilot.x, y = pilot.y })
  end
  if self.spawning >= spawn_in.waves then self.spawning = nil end
end

-- Ends the leg if it is decided, and returns "lost" once it can't go on or "won" once its last wave
-- is cleared. Losing comes first, and only one ending counts: `ending` is "moon", "pilot" (what was
-- lost) or "won".
function Leg:conclude()
  if self.moon and self.moon.integrity <= 0 then
    self.ending = "moon"
    self:emit("leg_lost", { cause = "moon" })
    return "lost"
  end
  if self.pilot.health <= 0 then
    self.ending = "pilot"
    self:emit("leg_lost", { cause = "pilot" })
    return "lost"
  end
  if self.wave and self.wave.state == "won" then
    self.ending = "won"
    self:emit("leg_won", {})
    return "won"
  end
end

-- Returns "won" or "lost" on the step the leg ends. The order is part of the rules: forces, then
-- movement, then contact.
function Leg:step(intent)
  self.events = {}
  if self.spawning then
    self:spawn_pilot()
  elseif self.wave then
    Waves.step(self)
    if self.drift then Drift.step(self) end
  end
  if not self.pilot_in_play then intent = NO_INTENT end

  for _, body in ipairs(self.bodies) do
    body.force.x, body.force.y = 0, 0
    if self.gravity and not at_rest(body) then self.gravity:pull(body) end
    if self.gravity then Theft.run(self, body) end
  end
  Staff.step(self, intent)
  Work.step(self)
  if self.staff.held then Theft.drop(self, self.staff.held) end
  Perch.step(self, intent.move or NO_MOVE)
  Pilot.fly(self, intent.move or NO_MOVE)

  for _, body in ipairs(self.bodies) do
    if not at_rest(body) then Physics.integrate(body) end
    body.slip_cd = math.max(0, body.slip_cd - STEP)
  end
  for _, body in ipairs(self.bodies) do
    if self.arena:contain(self, body) then Theft.turn_back(body) end
  end
  self:resolve_contacts()
  for _, body in ipairs(self.bodies) do
    if body.sinking then MoonContact.settle(self, body) end
  end
  self:remove_dead()
  for _, body in ipairs(self.bodies) do self.arena:keep_inside(body) end

  if self.moon then
    Seats.step(self)
    Theft.rob(self)
  end
  Staff.catch_up(self)
  return self:conclude()
end

return Leg
