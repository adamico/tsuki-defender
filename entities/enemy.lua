local Glyphs = require("entities.glyphs")

local BITE_INT_K = 0.05 -- interval = K * size (big fish -> slow cadence)
local BITE_DMG_K = 0.01 -- damage   = K * size ^ 2 (big fish -> hard bite)
local BITE_CAP = 15     -- one missed bite must be survivable
local PLUCK_K = 0.15
local CRUSH_K = 5
local CRUSH_HOLD = 1.5
local UNLATCH_KICK = 30

local function bite_params(e)
  return BITE_INT_K * e.w, math.min(BITE_DMG_K * e.w * e.w, BITE_CAP)
end

local function bite(e)
  if e.bite_timer > 0 then
    e.color = Colors.WHITE
    return
  end

  local interval, dmg = bite_params(e)
  Tsuki.damage(e.latched_to, dmg)
  e.color = Colors.RED
  e.bite_timer = interval
  Sfx.play(Sfx.ENEMY_BITE)
  ParticleManager.bite(e.cx, e.cy)
end

local function try_bite(dt, e)
  if not e.latched_to then return end

  e.bite_timer = e.bite_timer - (dt)
  bite(e)
end

local Enemy = {}

Enemy.BITE_INT_K = BITE_INT_K
Enemy.CRUSH_K = CRUSH_K
Enemy.LATCH_REJECT_CD = 0.5
Enemy.PLUCK_K = PLUCK_K

local function roll(b)
  return b[1] + math.random() * (b[3] - b[1])
end

local function pluck_or_crush(e, dt)
  if e.latched_to and e.beam_work then
    if e.beam_work == "pluck" then
      e.pluck_timer = e.pluck_timer - (dt)
      if e.pluck_timer <= 0 then
        Enemy.unlatch(e)
      end
    else -- crush
      e.crush_timer = e.crush_timer - (dt)
      if e.crush_timer <= 0 then
        local t = e.latched_to
        Enemy.die(e)
        Tsuki.damage(t, CRUSH_K * e.mass)
      end
    end
  end
  e.anim_work = e.beam_work
  e.beam_work = nil
end

local function set_latch_pos(e, t, ang)
  local D = t.w / 2 + e.w / 2
  e.cx, e.cy = t.cx + math.cos(ang) * D, t.cy + math.sin(ang) * D
  e.x, e.y = e.cx - e.w / 2, e.cy - e.h / 2
end

local function draw_pluck(e, rot)
  local hx, hy, hr = Enemy.anim_pose(e) -- beam head + radius

  -- radial normal (out of the crust surface)
  local t = e.latched_to
  local rx, ry = e.cx - t.cx, e.cy - t.cy
  local rd = math.sqrt(rx * rx + ry * ry)
  local nx, ny = rx / rd, ry / rd

  -- tail root: crust contact, lifted out by its own radius so it sits tangent
  local FLOOR = 0.6
  local r_tail = hr * FLOOR
  local sx, sy = t.cx + nx * (t.w / 2), t.cy + ny * (t.w / 2) -- surface point
  local ax, ay = sx + nx * r_tail, sy + ny * r_tail           -- tangent anchor

  local N = 8
  for i = 0, N do -- i=0 -> tail (r=FLOOR·hr), i=N -> head (r=hr)
    local s = i / N
    local px, py = ax + (hx - ax) * s, ay + (hy - ay) * s
    gfx.circ_fill(px, py, hr * (FLOOR + (1 - FLOOR) * s), e.color)
  end

  local scale = e.glyph.scale or 1
  for _, tl in ipairs(e.glyph.tiles) do
    Entity.draw_glyph(tl, hx, hy, rot, e.glyph_color, scale) -- glyph on head
  end
end

local function draw_crush(e, rot)
  local cx, cy, r = Enemy.anim_pose(e)
  Enemy.draw_one(cx, cy, r, e.glyph, rot, e.color, e.glyph_color)
end

function Enemy.spawn(x, y, cfg, aim_dir, state)
  local size = cfg.size_P
  local e = {
    x = x,
    y = y,
    w = size * Player.SIZE,
    h = size * Player.SIZE,
    density = cfg.density,
    particles = true,
    shake = false,
    glyph = Glyphs[cfg.glyph],
    static = false,
    enemy = true,
    latched_to = nil,
    active = true,
    color = Colors.WHITE,
    glyph_color = Colors.NIGHT,
    score_value = cfg.score_value,
  }

  local mass = e.w * e.h * e.density / Entity.REF_AREA
  e.mass = mass
  e.vel_burst = math.sqrt(2 * Collision.IMPACT_THRESHOLD / e.mass)
  e.entry_speed = roll(cfg.entry_k) * e.vel_burst
  Entity.finalize(e)

  local dir = util.vec_normalize(aim_dir)
  e.vel = { x = dir.x * e.entry_speed, y = dir.y * e.entry_speed }

  table.insert(state.enemies, e)
  table.insert(state.entities, e)
end

function Enemy.latch(e, t, ang)
  if e.latched_to then return end

  set_latch_pos(e, t, ang)
  e.latched_to = t
  t.latchers[#t.latchers + 1] = e
  e.bite_timer = bite_params(e)
  e.pluck_timer = PLUCK_K * e.mass
  e.crush_timer = CRUSH_HOLD * e.pluck_timer
  e.pluck_max = e.pluck_timer
  e.crush_max = e.crush_timer
  e.anim_work = nil
  e.penetrating = false
  e.anim_amt = 0
  e.vel.x, e.vel.y = 0, 0
  Sfx.play(Sfx.ENEMY_LATCHED)
end

function Enemy.unlatch(e)
  local t = e.latched_to
  local nx, ny = e.cx - t.cx, e.cy - t.cy
  local d = math.sqrt(nx * nx + ny * ny)
  local kick = UNLATCH_KICK
  e.vel.x, e.vel.y = nx / d * kick, ny / d * kick

  e.latched_to = nil
  e.bite_timer = 0
  e.latch_cd = Enemy.LATCH_REJECT_CD
  e.color = Colors.WHITE
  e.anim_work = nil
  e.anim_amt = 0
end

function Enemy.die(e, default_particles)
  default_particles = default_particles or true
  e.active = false
  if e.touched then
    State.score = State.score + e.score_value
  end

  if default_particles then
    ParticleManager.explosion(e.cx, e.cy, 12, {
      angle = math.deg(math.atan(e.vel.y, e.vel.x)),
      spread = 90, -- wide fan in the direction it was moving; drop to full 360 by omitting angle
    })
  end
  Sfx.play(Sfx.ENEMY_BURST)
end

function Enemy.update(dt, enemies)
  for _, e in ipairs(enemies) do
    try_bite(dt, e)
    if e.latch_cd then
      e.latch_cd = math.max(0, e.latch_cd - dt)
    end
    if e.fling_cd and e.fling_cd > 0 then
      e.fling_cd = e.fling_cd - dt
    end
    pluck_or_crush(e, dt)

    if e.latched_to and e.anim_work then
      local raw = (e.anim_work == "pluck")
          and (1 - e.pluck_timer / e.pluck_max)
          or (1 - e.crush_timer / e.crush_max)
      e.anim_amt = e.anim_amt + (raw - e.anim_amt) * math.min(1, dt * 12)
    elseif e.anim_amt then
      e.anim_amt = e.anim_amt + (0 - e.anim_amt) * math.min(1, dt * 8)
      if e.anim_amt < 0.01 then
        e.anim_amt, e.anim_work = 0, nil
      end
    end
    -- penetration -> crater is Tsuki's to settle now (Tsuki.settle_penetrators), driven from
    -- the scene loop over every body, so a fragment craters the same as an invader.
  end
end

function Enemy.anim_pose(e)
  local p = e.anim_amt or 0
  if e.latched_to and e.anim_work == "pluck" and p > 0.01 then
    local bx, by = e.beam_dx or 0, e.beam_dy or -1
    local PLUCK_REACH = 8
    local reach = p * PLUCK_REACH
    return e.cx - bx * reach, e.cy - by * reach, e.w / 2
  elseif e.latched_to and e.anim_work == "crush" and p > 0.01 then
    local bx, by = e.beam_dx or 0, e.beam_dy or 1
    local sink = p * (e.w / 2 + 2)
    return e.cx + bx * sink, e.cy + by * sink, (e.w / 2) * (1 - 0.35 * p)
  end
  return e.cx, e.cy, e.w / 2
end

function Enemy.draw_one(x, y, r, glyph, rot, color, glyph_color)
  gfx.circ_fill(x, y, r, color)
  local scale = glyph.scale or 1
  for _, tl in ipairs(glyph.tiles) do
    Entity.draw_glyph(tl, x, y, rot, glyph_color, scale)
  end
end

function Enemy.draw(enemies)
  for _, e in ipairs(enemies) do
    if e.active then
      local rot = e.glyph.rotates and math.atan(e.vel.y, e.vel.x) + (math.pi / 2) or 0

      if e.latched_to and e.anim_work == "pluck" and e.anim_amt > 0.01 then
        draw_pluck(e, rot)
      elseif e.latched_to and e.anim_work == "crush" and e.anim_amt > 0.01 then
        draw_crush(e, rot)
      else
        Enemy.draw_one(e.cx, e.cy, e.w / 2, e.glyph, rot, e.color, e.glyph_color)
      end
    end
  end
end

return Enemy
