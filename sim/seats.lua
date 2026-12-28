-- Bodies latched to the Moon: where each one sits, and what it eats there.
local Numbers = require("sim.numbers")

local FULL_TURN = 2 * math.pi
local HAIR = 1e-3 -- radians between neighbours, so that they never quite touch

local Seats = {}

-- The angle between two directions, the short way round.
local function gap_between(a, b)
  local turn = (a - b) % FULL_TURN
  return math.min(turn, FULL_TURN - turn)
end

-- How far apart round the rim two bodies must sit to touch without overlapping.
local function room_between(moon, a, b)
  local da, db = moon.radius + a.radius, moon.radius + b.radius
  local touching = a.radius + b.radius
  return math.acos((da * da + db * db - touching * touching) / (2 * da * db))
end

local function is_lit(moon, angle)
  return moon:surface_toward(math.cos(angle), math.sin(angle)) == "lit"
end

-- Where on the rim a latched body sits.
function Seats.bearing(moon, body)
  return math.atan(body.y - moon.y, body.x - moon.x)
end

-- Whether the surface under a latched body is still one it can hold on to.
function Seats.holds(moon, body)
  return is_lit(moon, Seats.bearing(moon, body))
end

-- The seats already taken, each with the room `body` must leave it.
local function taken_seats(leg, body)
  local moon = leg.moon
  local seats = {}
  for _, other in ipairs(leg.bodies) do
    if other.latched and not other.dead then
      seats[#seats + 1] = {
        angle = Seats.bearing(moon, other),
        room = room_between(moon, body, other),
      }
    end
  end
  return seats
end

local function is_free(moon, seats, angle)
  if not is_lit(moon, angle) then return false end
  for _, seat in ipairs(seats) do
    if gap_between(angle, seat.angle) < seat.room then return false end
  end
  return true
end

-- The free place nearest to `touched`, or nil on a full rim. That is `touched` itself, or else
-- a place right beside a neighbour or at an end of the lit side.
local function find_seat(leg, body, touched)
  local moon = leg.moon
  local seats = taken_seats(leg, body)
  if is_free(moon, seats, touched) then return touched end

  local nearest, least = nil, math.huge
  local function consider(angle)
    local turn = gap_between(angle, touched)
    if turn < least and is_free(moon, seats, angle) then nearest, least = angle, turn end
  end
  for _, seat in ipairs(seats) do
    consider(seat.angle - seat.room - HAIR)
    consider(seat.angle + seat.room + HAIR)
  end
  for _, angle in ipairs(moon.lit_ends) do consider(angle) end
  return nearest
end

-- The rim event of a latched body, where it sits.
function Seats.rim_event(leg, body)
  local moon = leg.moon
  local d = moon.radius + body.radius
  return moon:rim_event(body, (body.x - moon.x) / d, (body.y - moon.y) / d)
end

-- Latches a body that touched the lit side toward nx, ny. Returns false if it has to bounce:
-- there is no place left, it was turned away a moment ago, or it carries a stolen piece.
function Seats.latch(leg, body, nx, ny)
  if body.latch_cd > 0 or body.carrying > 0 then return false end

  local moon = leg.moon
  local angle = find_seat(leg, body, math.atan(ny, nx))
  if not angle then
    body.latch_cd = Numbers.invader.latch_cooldown
    leg:emit("turned_away", moon:rim_event(body, nx, ny))
    return false
  end

  local d = moon.radius + body.radius
  body.x, body.y = moon.x + math.cos(angle) * d, moon.y + math.sin(angle) * d
  body.vel.x, body.vel.y = 0, 0
  body.latched, body.static = true, true
  leg:emit("latched", Seats.rim_event(leg, body))
  return true
end

-- Takes a body off its seat. What the beam had done on it is lost.
function Seats.unlatch(body)
  body.latched, body.static = false, false
  body.work, body.work_verb = 0, nil
end

-- Reports a bite each time another whole point is gone.
local function eat(leg, body)
  local before = body.eaten
  body.eaten = before + leg.moon:feed(Seats.bearing(leg.moon, body), body.radius)
  if math.floor(body.eaten) > math.floor(before) then
    local bite = Seats.rim_event(leg, body)
    bite.eaten = body.eaten
    leg:emit("bite", bite)
  end
end

function Seats.step(leg)
  for _, body in ipairs(leg.bodies) do
    body.latch_cd = math.max(0, body.latch_cd - Numbers.STEP)
    if body.latched and body.kind == "invader" then eat(leg, body) end
  end
end

return Seats
