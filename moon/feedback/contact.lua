-- Bumps and the Edge. A body pressed against the Moon or the Edge touches it again and again, so
-- those speak once, and again only after the body has moved clear.
local MOON_CLEARANCE = 2
local EDGE_CLEARANCE = 4

local at_moon = setmetatable({}, { __mode = "k" })
local at_edge = setmetatable({}, { __mode = "k" })

local function clear_of_moon(leg, body)
  local dx, dy = body.x - leg.moon.x, body.y - leg.moon.y
  return math.sqrt(dx * dx + dy * dy) > leg.moon.radius + body.radius + MOON_CLEARANCE
end

local function clear_of_edge(leg, body)
  local gap = body.radius + EDGE_CLEARANCE
  return body.x > gap and body.x < leg.arena.w - gap
      and body.y > gap and body.y < leg.arena.h - gap
end

local function shake(event)
  if State.screen_shake and event.body.kind == "pilot" then
    effect.screen_shake(0.2, event.speed / 100)
  end
end

local Contact = { on = {} }

function Contact.each_step(leg)
  for body in pairs(at_moon) do
    if clear_of_moon(leg, body) then at_moon[body] = nil end
  end
  for body in pairs(at_edge) do
    if clear_of_edge(leg, body) then at_edge[body] = nil end
  end
end

-- A soft thud. The rat also counts as at the Moon already, so that taking off makes no sound.
function Contact.on.perched(event)
  at_moon[event.body] = true
  Sfx.play(Sfx.ENTITY_BUMP, 0.35, 0.7)
end

function Contact.on.bump(event)
  if event.other == "moon" then
    if at_moon[event.body] then return end
    at_moon[event.body] = true
    shake(event)
  end
  Sfx.play_gated(Sfx.ENTITY_BUMP, Sfx.BUMP_SFX_DELAY)
  ParticleManager.bounce(event.x, event.y)
end

function Contact.on.edge(event)
  if at_edge[event.body] then return end
  at_edge[event.body] = true
  shake(event)
  Sfx.play_gated(Sfx.ENTITY_EDGE, Sfx.EDGE_SFX_DELAY)
  ParticleManager.explosion(event.x, event.y, 6, {
    angle = math.deg(math.atan(event.ny, event.nx)),
    spread = 60,
    speed_range = { 40, 70 },
    radius_range = { 2, 5 },
    lifetime_range = { 0.15, 0.5 },
  })
end

return Contact
