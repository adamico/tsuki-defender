local Glyphs = require("entities.glyphs")
local Gun = require("entities.gun")

local SIZE = 16
local MAX_SPEED = 150
local THRUST_STRENGTH = 500
local MAX_HEALTH = 100
local IFRAME_TIME = 1
local PUSH_RAMP = { "RED", "ORANGE", "YELLOW", "WHITE" }
local CAPTURE_RAMP = { "TEAL", "GREEN", "LIME", "WHITE" }
local MAX_DMG_PER_HIT = 40

local Player = {}

Player.SIZE = SIZE
Player.DAMAGE_FACTOR = 0.0006

Player.ACTIONS = {
  pull = { color = "GREEN", sign = -1, color_ramp = CAPTURE_RAMP },
  push = { color = "RED", sign = 1, color_ramp = PUSH_RAMP },
  idle = { color = "WHITE" }
}

Player.MAX_SPEED = MAX_SPEED
Player.THRUST = THRUST_STRENGTH

local function input_vector()
  local v = { x = 0, y = 0 }

  if input.held(input.LEFT) then
    v.x = -1
  end
  if input.held(input.RIGHT) then
    v.x = 1
  end
  if input.held(input.UP) then
    v.y = -1
  end
  if input.held(input.DOWN) then
    v.y = 1
  end

  return util.vec_normalize(v)
end

local function resolve_mode()
  local mode = "idle"

  if input.mouse_held(input.MOUSE_LEFT) then
    mode = "pull"
  end
  if input.mouse_held(input.MOUSE_RIGHT) then
    mode = "push"
  end

  return mode
end

local function calc_accel(p)
  local ax = p.input.x * THRUST_STRENGTH
  local ay = p.input.y * THRUST_STRENGTH

  local speed = math.sqrt(p.vel.x ^ 2 + p.vel.y ^ 2)

  if speed > MAX_SPEED then
    -- component of thrust along current velocity
    local ux, uy = p.vel.x / speed, p.vel.y / speed
    local along = ax * ux + ay * uy
    if along > 0 then -- only strip the accelerating part
      ax = ax - along * ux
      ay = ay - along * uy
    end
  end

  return ax, ay
end

local function draw_health(p)
  if p.invuln_timer <= 0 then return end

  local current_h = p.health
  local max_h = p.max_health
  local ratio = current_h / max_h
  local width = 20 * ratio
  local height = 4

  gfx.rect_fill(p.x - 2, p.y - 8, width, height, Colors.GREEN)
end

function Player.spawn(x, y, hp)
  local p = {
    x = x,
    y = y,
    w = SIZE,
    h = SIZE,
    sprite = Spr.PLAYER_TOP,
    density = 1,
    input = { x = 0, y = 0 },
    vel = { x = 0, y = 0 },
    max_speed = MAX_SPEED,
    max_health = hp or MAX_HEALTH,
    health = hp or MAX_HEALTH,
    dead = false,
    invuln_timer = 0,
    action = "idle",
    particles = true,
    shake = true,
    glyph = Glyphs.player,
    static = false,
    active = true,
    player = true,
    spawned = false,
  }

  Entity.finalize(p)

  p.gun = Gun.spawn(x, y)

  return p
end

function Player.materialize(p)
  p.spawned = true
  Sfx.play(Sfx.PLAYER_SPAWN)
  if State.screen_shake then effect.screen_shake(0.3, 2) end
end

function Player.damage(p, dmg)
  Sfx.play(Sfx.PLAYER_HIT)
  p.health = p.health - (math.min(dmg, MAX_DMG_PER_HIT))
  p.invuln_timer = IFRAME_TIME

  if p.health <= 0 then
    p.dead = true
    p.active = false
  end
end

function Player.update(dt, p, enemies, tsuki)
  if p.dead or not p.spawned then return end

  if p.invuln_timer > 0 then
    p.invuln_timer = p.invuln_timer - (dt)
  end

  p.input = input_vector()

  local moving = p.input.x ~= 0 or p.input.y ~= 0
  if moving and not p.moving then
    Sfx.play(Sfx.PLAYER_THRUSTER)
  end
  p.moving = moving

  local ax, ay = calc_accel(p)

  p.force.x = p.force.x + (ax)
  p.force.y = p.force.y + (ay)
  p.action = resolve_mode()

  Gun.update(p.gun, p.cx, p.cy)
  Gun.fire(p.gun, dt, p, enemies, tsuki)
  p.color = Colors[Player.ACTIONS[p.action].color]
end

function Player.draw(p, tsuki)
  if p.dead then return end

  if p.invuln_timer > 0 then
    p.blink = util.flash(IFRAME_TIME - p.invuln_timer, 10)
  else
    p.blink = false
  end

  draw_health(p)

  Gun.draw(p.gun, p.action, tsuki)

  if not p.blink then
    local glyph = p.glyph
    local rot = glyph.rotates and math.atan(p.vel.y, p.vel.x) + (math.pi / 2) or 0
    local scale = glyph.scale or 1
    for _, tl in ipairs(glyph.tiles) do
      local tint = tl.tint and p.color or Colors.WHITE
      Entity.draw_glyph(tl, p.cx, p.cy, rot, tint, scale)
    end
  end
end

return Player
