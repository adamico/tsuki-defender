-- An invader that has eaten its fill bites the piece off and runs with it, until the player
-- catches or kills it.
local Fragment = require("sim.fragment")
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")
local Seats = require("sim.seats")

local FULL_BITE = Numbers.invader.full_bite
local FLEE_GRAVITIES = Numbers.invader.flee_gravities

local Theft = {}

-- Slow enough that running never makes a thief hot.
local function flee_speed(body)
  return math.min(Numbers.invader.flee_speed,
    Numbers.invader.flee_hot_share * Physics.hot_speed(body.mass))
end

local function bite_off(leg, body)
  local event = Seats.rim_event(leg, body)
  event.integrity = body.eaten
  body.carrying, body.eaten = body.eaten, 0
  Seats.unlatch(body)
  body.fleeing = { x = event.nx, y = event.ny }
  local speed = flee_speed(body)
  body.vel.x, body.vel.y = event.nx * speed, event.ny * speed
  leg:emit("robbed", event)
end

function Theft.rob(leg)
  for _, body in ipairs(leg.bodies) do
    if body.latched and body.kind == "invader" and body.eaten >= FULL_BITE then
      bite_off(leg, body)
    end
  end
end

-- Pushes a running thief on whenever gravity has slowed it.
function Theft.run(leg, body)
  if not body.fleeing or Physics.length(body.vel.x, body.vel.y) >= flee_speed(body) then return end
  local force = FLEE_GRAVITIES * leg.gravity:at(leg.moon.radius) * body.mass
  body.force.x = body.force.x + body.fleeing.x * force
  body.force.y = body.force.y + body.fleeing.y * force
end

-- The Edge ends the run: from there the thief drifts, with its piece.
function Theft.turn_back(body)
  body.fleeing = nil
end

-- Makes a caught or dead body drop what it took from the Moon: the piece a thief carries, or what a
-- latched invader had eaten so far. Does nothing to any other body.
function Theft.drop(leg, body)
  local integrity = body.carrying + body.eaten
  if integrity <= 0 then return end

  body.carrying, body.eaten, body.fleeing = 0, 0, nil
  local piece = Fragment.free(leg, body, integrity)
  leg:emit("piece_freed", { body = piece, thief = body, x = body.x, y = body.y,
    integrity = integrity, caught = not body.dead })
end

return Theft
