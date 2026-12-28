-- What happens to a body that touches the Moon.
local Fragment = require("sim.fragment")
local Numbers = require("sim.numbers")
local Perch = require("sim.perch")
local Physics = require("sim.physics")
local Seats = require("sim.seats")

local OUTCOMES = {
  lit = { hot = "crater", cold = "latch" },
  dark = { hot = "burst", cold = "bump" },
  neutral = { hot = "bump", cold = "bump" },
}

local MoonContact = {}

local function outcome_of(leg, body, contact)
  if leg:spared(body) then return "bump" end
  local surface = leg.moon:surface_toward(contact.nx, contact.ny)
  return OUTCOMES[surface][Physics.is_hot(body) and "hot" or "cold"]
end

-- A hot body doesn't end where it touches: it sinks in first, and nothing can stop it. What
-- that does, and the energy it came with, are settled here, at the touch.
function MoonContact.strike(leg, body)
  local contact = Physics.contact(leg.moon, body)
  if not contact then return end

  if Perch.touch(leg, body, contact.nx, contact.ny) then return end

  local outcome = outcome_of(leg, body, contact)
  if outcome == "crater" or outcome == "burst" then
    body.sinking = { outcome = outcome, energy = Physics.kinetic_energy(body) }
    return
  end
  if outcome == "latch" and Seats.latch(leg, body, contact.nx, contact.ny) then return end

  leg:emit("bump", Physics.contact_event(body, "moon", contact))
  Physics.bump(leg.moon, body, contact, Numbers.contact.elastic)
end

-- Ends a sinking body once its centre reaches the rim. One that came in at a slant may never
-- get that deep, so it also ends when it stops getting closer.
function MoonContact.settle(leg, body)
  local moon = leg.moon
  local dx, dy = body.x - moon.x, body.y - moon.y
  local d = Physics.length(dx, dy)
  if d > moon.radius and body.vel.x * dx + body.vel.y * dy < 0 then return end

  local nx, ny = dx / d, dy / d
  local sinking = body.sinking
  if sinking.outcome == "crater" then
    local lost = moon:crater(sinking.energy, math.atan(ny, nx), body.radius)
    local event = moon:rim_event(body, nx, ny)
    event.radius, event.integrity = body.radius, lost
    leg:emit("crater", event)
    -- a piece is spent in its own crater, or the field would never empty
    if lost > 0 and body.kind ~= "fragment" then
      Fragment.shed(leg, nx, ny, body.radius, lost)
    end
  end
  leg:burst(body, "moon", nx, ny)
end

return MoonContact
