-- A piece of the Moon, carrying integrity the Moon lost. It moves, turns hot and latches like any
-- body, but it never eats.
local Body = require("sim.body")
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local MIN_RADIUS = Numbers.fragment.min_radius
local MAX_RADIUS = Numbers.fragment.max_radius

local Fragment = {}

-- fields: x, y, vx and vy if it moves, radius, and the integrity it carries. Its weight follows
-- from its size.
function Fragment.new(fields)
  local radius = fields.radius
  local body = Body.new({
    kind = "fragment",
    x = fields.x,
    y = fields.y,
    vx = fields.vx,
    vy = fields.vy,
    mass = (2 * radius / Numbers.invader.hull) ^ 2 * Numbers.fragment.density,
    radius = radius,
  })
  body.integrity = fields.integrity or 0
  return body
end

local function within_limits(radius)
  return math.max(MIN_RADIUS, math.min(MAX_RADIUS, radius))
end

-- Puts a piece on the rim toward nx, ny. `radius` is the size asked for, within limits.
local function leave(leg, nx, ny, radius, integrity)
  local moon = leg.moon
  radius = within_limits(radius)
  local d = moon.radius + radius
  return leg:place({ kind = "fragment", x = moon.x + nx * d, y = moon.y + ny * d,
    radius = radius, integrity = integrity })
end

local function send_off(piece, nx, ny, speed)
  piece.vel.x, piece.vel.y = nx * speed, ny * speed
end

-- What a crater knocks loose, sized by the body that made it.
function Fragment.shed(leg, nx, ny, striker_radius, integrity)
  local piece = leave(leg, nx, ny, striker_radius * Numbers.fragment.shed_size, integrity)
  send_off(piece, nx, ny, Numbers.fragment.shed_speed)
end

-- What is left of a crushed invader: a piece of its size, just hot. The beam that crushed it can't
-- catch it at once.
function Fragment.spit(leg, nx, ny, invader_radius, integrity)
  local piece = leave(leg, nx, ny, invader_radius, integrity)
  send_off(piece, nx, ny, Numbers.fragment.crush_hot_share * Physics.hot_speed(piece.mass))
  piece.fling_cd = Numbers.staff.fling_cooldown
end

-- How big a stolen piece is: the more it carries, the bigger.
function Fragment.stolen_radius(integrity)
  return within_limits(integrity * Numbers.fragment.stolen_radius)
end

-- What an invader drops of the Moon, right where it is. For a moment the beam can't catch the piece,
-- or it would swap the invader for it, and the piece passes through other bodies, or what killed the
-- invader would go on to destroy it.
function Fragment.free(leg, invader, integrity)
  local share = Numbers.fragment.freed_speed
  local piece = leg:place({ kind = "fragment", x = invader.x, y = invader.y,
    vx = share * invader.vel.x, vy = share * invader.vel.y,
    radius = Fragment.stolen_radius(integrity), integrity = integrity })
  piece.fling_cd = Numbers.staff.fling_cooldown
  piece.slip_cd = Numbers.staff.fling_cooldown
  return piece
end

return Fragment
