local Entity = {}

Entity.REF_AREA = 16 * 16
local EDGE_CLEAR_MARGIN = 4

local function get_spr_coords(index)
  local columns = 8
  local x = ((index - 1) % columns) * 8
  local y = math.floor((index - 1) / columns) * 8
  return x, y
end

local function accelerate(dt, e)
  e.vel.x = e.vel.x + (e.force.x * e.accel * dt + e.grav.x * dt)
  e.vel.y = e.vel.y + (e.force.y * e.accel * dt + e.grav.y * dt)
end

local function center(e)
  e.cx = e.x + e.w / 2
  e.cy = e.y + e.h / 2
end

local function move(dt, e)
  accelerate(dt, e)
  e.x = e.x + (e.vel.x * dt)
  e.y = e.y + (e.vel.y * dt)
end

local function rebound(e)
  local hit_x = e.x <= 0 or e.x + e.w >= neko.GAME_W
  local hit_y = e.y <= 0 or e.y + e.h >= neko.GAME_H
  local v = 0
  local nx, ny = 0, 0

  if hit_x then
    v = v + (math.abs(e.vel.x))
    if e.x <= 0 then nx = 1 else nx = -1 end
    e.vel.x = -e.vel.x
  end

  if hit_y then
    v = v + (math.abs(e.vel.y))
    if e.y <= 0 then ny = 1 else ny = -1 end
    e.vel.y = -e.vel.y
  end

  return v, math.deg(math.atan(ny, nx))
end

local function bounce(e)
  local v, normal_deg = rebound(e)
  local clear = e.x > EDGE_CLEAR_MARGIN and e.x + e.w < neko.GAME_W - EDGE_CLEAR_MARGIN
      and e.y > EDGE_CLEAR_MARGIN and e.y + e.h < neko.GAME_H - EDGE_CLEAR_MARGIN
  if v <= 0 then
    if clear then e.at_edge = false end
    return
  end

  if not e.at_edge and not e.captured then
    Sfx.play_gated(Sfx.ENTITY_EDGE, Sfx.EDGE_SFX_DELAY)
    if State.screen_shake and e.shake then effect.screen_shake(0.2, v / 100) end
    if e.particles then ParticleManager.bounce(e.cx, e.cy) end
  end
  e.at_edge = true
  if e.particles then
    ParticleManager.explosion(e.cx, e.cy, 6, {
      angle = normal_deg,
      spread = 60,
      speed_range = { 40, 70 },
      radius_range = { 2, 5 },
      lifetime_range = { 0.15, 0.5 },
    })
  end
end

local function clamp_position(e)
  e.x = util.clamp(e.x, 0, neko.GAME_W - e.w)
  e.y = util.clamp(e.y, 0, neko.GAME_H - e.h)
end

function Entity.get_mass_and_accel(e)
  local mass = e.w * e.h * e.density / Entity.REF_AREA
  return mass, 1 / mass
end

function Entity.is_hot(e)
  return 0.5 * e.mass * (e.vel.x ^ 2 + e.vel.y ^ 2) > Collision.IMPACT_THRESHOLD
end

function Entity.draw_glyph(glyph, cx, cy, rot, tint, scale, alpha)
  scale = scale or 1
  alpha = alpha or 1
  local c, s, d = math.cos(rot), math.sin(rot), 8 * scale

  local rdx = glyph.dx * scale * c - glyph.dy * scale * s
  local rdy = glyph.dx * scale * s + glyph.dy * scale * c
  local px = cx + rdx - d / 2
  local py = cy + rdy - d / 2
  px = math.floor(px + 0.5)
  py = math.floor(py + 0.5)
  local sx, sy = get_spr_coords(glyph.spr)
  gfx.sspr_ex(sx, sy, 8, 8,
    px, py, 8 * scale, 8 * scale,
    glyph.flip_h, glyph.flip_v, rot, tint, alpha)
end

function Entity.finalize(e)
  e.mass, e.accel = Entity.get_mass_and_accel(e)
  center(e)
end

function Entity.integrate(dt, entities)
  for _, e in ipairs(entities) do
    if not e.latched_to then
      move(dt, e)
      center(e)
      bounce(e)
      clamp_position(e)
    end
  end
end

function Entity.reap(pool)
  local n = #pool
  local i = 1
  while i <= n do
    if not pool[i].active then
      pool[i] = pool[n]
      pool[n] = nil
      n = n - (1)
    else
      i = i + (1)
    end
  end
end

function Entity.reset_force(entities)
  for _, e in ipairs(entities) do
    e.force = { x = 0, y = 0 }
    e.grav = { x = 0, y = 0 }
  end
end

return Entity
