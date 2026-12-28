-- What happens when two bodies touch.
local Numbers = require("sim.numbers")
local Perch = require("sim.perch")
local Physics = require("sim.physics")
local Pilot = require("sim.pilot")

local BodyContact = {}

-- Being hot isn't enough: the impact must also be worth the target's weight.
local function bursts(leg, striker, target, energy)
  return Physics.is_hot(striker) and not leg:spared(target) and energy >= Physics.burst_cost(target)
end

-- A burst is no bounce: the winner pays for it and flies on. If both burst, nobody is left to pay.
function BodyContact.strike(leg, a, b)
  local contact = Physics.contact(a, b)
  if not contact then return end

  local met = Physics.contact_event(b, a, contact)
  if a == leg.pilot then Pilot.hurt(leg, b, met.x, met.y) end
  if b == leg.pilot then Pilot.hurt(leg, a, met.x, met.y) end
  if a == leg.pilot or b == leg.pilot then Perch.leave(leg.pilot) end

  -- both read before either changes
  local energy = Physics.impact_energy(a, b, contact)
  local a_bursts = bursts(leg, a, b, energy)
  local b_bursts = bursts(leg, b, a, energy)

  if not (a_bursts or b_bursts) then
    leg:emit("bump", met)
    Physics.bump(a, b, contact, Numbers.contact.lossy)
    return
  end

  if a_bursts then
    leg:burst(b, "body", contact.nx, contact.ny)
    if not b_bursts then Physics.spend_energy(a, Physics.burst_cost(b)) end
  end
  if b_bursts then
    leg:burst(a, "body", -contact.nx, -contact.ny)
    if not a_bursts then Physics.spend_energy(b, Physics.burst_cost(a)) end
  end
end

return BodyContact
