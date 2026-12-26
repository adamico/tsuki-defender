local SIZE = 8
local BEAM_WIDTH = SIZE
local RAY_COUNT = 5
local GUN_OFFSET_RADIUS = 5
local REACH = 180
local FIELD_SPEED = 350 -- field speed
local FLING_SPEED = 200
local FLING_COOLDOWN = 0.4

local FREQ = 0.1      -- bands along the beam
local BAND_SPEED = 16 -- bands travel speed
local PULL_SPEED = 100
local PULL_OFFSET = 16
local SERVO_K = 80 -- spring
local SERVO_C = 20 -- damping
local RECOIL_SCALE = 0.6

-- capture ring tunables
local PINGPONG_SPEED, MOTION = 1, 2
local RING_COUNT = RAY_COUNT
local CAPTURE_BEAM_PULSE_WIDTH = 24

local Gun = {}

Gun.FIELD_SPEED = FIELD_SPEED
Gun.FLING_SPEED = FLING_SPEED

local function perp(dir)
  return { x = -dir.y, y = dir.x }
end

local function tsuki_blocks(gcx, gcy, ecx, ecy, tsuki)
  local tx, ty, r = tsuki.cx, tsuki.cy, tsuki.w / 2
  local dx, dy = ecx - gcx, ecy - gcy -- gun -> enemy
  local fx, fy = gcx - tx, gcy - ty   -- tsuki -> gun
  local a = dx * dx + dy * dy
  local b = 2 * (fx * dx + fy * dy)
  local c = fx * fx + fy * fy - r * r
  local disc = b * b - 4 * a * c

  if disc < 0 then return false end -- ray misses tsuki
  disc = math.sqrt(disc)

  local t1 = (-b - disc) / (2 * a) -- entry point along gun -> enemy

  return t1 > 0 and t1 < 1         -- tsuki crossed before reaching enemy
end

local function in_beam(ecx, ecy, ew, gcx, gcy, bdir, bw, breach)
  local t = util.clamp((ecx - gcx) * bdir.x + (ecy - gcy) * bdir.y, 0, breach)

  local cpt = { x = gcx + (bdir.x * t), y = gcy + (bdir.y * t) }
  local dist = util.vec_dist({ x = ecx, y = ecy }, cpt)
  return dist <= (bw / 2) + (ew / 2), dist
end

local function get_mouse_dir(ox, oy)
  local mx, my = input.mouse()
  return util.vec_normalize({ x = mx - ox, y = my - oy }), mx, my
end

local function release(g)
  if g.held then g.held.captured = false end
  g.held = nil
  g.worked = nil
end

local function apply_servo(g, e, p)
  local gcx, gcy = g.cx, g.cy
  local bdir = g.ray_dir
  local hold_R = g.hold_R
  -- get target position along the beam
  local tx = gcx + bdir.x * hold_R
  local ty = gcy + bdir.y * hold_R

  -- get spring error (target - enemy)
  local ex = tx - e.cx
  local ey = ty - e.cy

  -- relative enemy velocity to the player
  local rvx = e.vel.x - p.vel.x
  local rvy = e.vel.y - p.vel.y

  -- spring force - damper
  local damping = SERVO_C * math.sqrt(e.mass)
  local fx = SERVO_K * ex - damping * rvx
  local fy = SERVO_K * ey - damping * rvy

  -- apply force to the enemy and player
  e.force.x = e.force.x + fx
  e.force.y = e.force.y + fy
  p.force.x = p.force.x - fx * RECOIL_SCALE
  p.force.y = p.force.y - fy * RECOIL_SCALE
end

local function targetable(gcx, gcy, e, tsuki)
  return e.active and not tsuki_blocks(gcx, gcy, e.cx, e.cy, tsuki)
end

local function acquire(g, enemies, tsuki, action)
  local best_dist = math.huge
  g.worked = nil
  for _, e in ipairs(enemies) do
    if targetable(g.cx, g.cy, e, tsuki) and not (e.fling_cd and e.fling_cd > 0) then
      local hit, dist = in_beam(e.cx, e.cy, e.w, g.cx, g.cy,
        g.ray_dir, g.beam_width, g.beam_reach)
      if hit then
        e.touched = true
        if e.latched_to then
          e.beam_work = (action == "pull") and "pluck" or "crush"
          local dx, dy = e.cx - g.cx, e.cy - g.cy
          local d = math.sqrt(dx * dx + dy * dy)
          e.beam_dx, e.beam_dy = dx / d, dy / d
          if dist < best_dist then
            best_dist = dist
            g.worked = e
          end
        elseif best_dist > dist then
          g.worked, best_dist = e, dist
          g.hold_R = util.vec_dist({ x = e.cx, y = e.cy }, { x = g.cx, y = g.cy })
          g.held, e.captured = e, true
          Sfx.play(Sfx.ENEMY_CAPTURED)
        end
      end
    end
  end
end

local function pull(g, dt, p, tsuki)
  local e = g.held
  if not targetable(g.cx, g.cy, e, tsuki) then
    g.held, e.captured = nil, false
    return
  end
  local r_min = e.w / 2 + Player.SIZE / 2 + PULL_OFFSET
  g.hold_R = util.clamp(g.hold_R - PULL_SPEED * dt, r_min, g.beam_reach)
  apply_servo(g, e, p)
end

local function push(g, dt, p, tsuki)
  local e = g.held
  if not targetable(g.cx, g.cy, e, tsuki) then
    g.held, e.captured = nil, false
    return
  end

  g.hold_R = g.hold_R + FLING_SPEED * dt
  if g.hold_R >= g.beam_reach then
    e.fling_cd = FLING_COOLDOWN
    g.held, e.captured = nil, false
    return
  end
  apply_servo(g, e, p)
end

local function capture(g, dt, enemies, tsuki, p)
  local action = p.action
  if g.held then
    g.held.touched = true
    if action == "pull" then
      pull(g, dt, p, tsuki)
    else
      push(g, dt, p, tsuki)
    end
  else
    acquire(g, enemies, tsuki, action)
  end
end

local function beam_columns(dir, ox, oy, w, n)
  local columns = {}
  local step = w / (n - 1)

  for i = 0, n - 1 do
    local offset = -w / 2 + (i * step)
    table.insert(columns, {
      ox + perp(dir).x * offset,
      oy + perp(dir).y * offset
    })
  end

  return columns
end

local function draw_capture_rings(g, capturing, ramp, p01)
  if not capturing then return end
  local e = g.held or g.worked
  local rcx, rcy, er = e.cx, e.cy, e.w / 2
  if g.worked and Enemy.anim_pose then
    rcx, rcy, er = Enemy.anim_pose(e) -- follow head + shrunk radius
  end
  local gap = 1 + MOTION * p01
  local focus = 1 + p01 * (RING_COUNT - 1)
  local r = er + 1

  for i = 1, RING_COUNT do
    local t = util.clamp(1 - math.abs(i - focus), 0, 1)
    local idx = util.clamp(math.floor(t * (#ramp - 1)) + 1, 1, #ramp)

    gfx.circ(rcx, rcy, r, Colors[ramp[idx]])
    r = r + gap
  end
end

function Gun.spawn(x, y)
  return {
    x = x,
    y = y,
    w = SIZE,
    h = SIZE,
    angle = -math.pi / 2,
    angle_offset = math.pi / 2,
    beam_reach = REACH,
    beam_width = BEAM_WIDTH,
  }
end

function Gun.fire(g, dt, p, enemies, tsuki)
  local action = p.action

  if action ~= g.action then -- edge: action changed this frame
    local start = Sfx.ACTION_START[action]
    if start then Sfx.play(start) end
    if action == "idle" and g.action then
      Sfx.play(Sfx.GUN_RELEASE) -- left any active beam
    end
    g.action = action
  end

  if action == "idle" then
    release(g)
  else
    capture(g, dt, enemies, tsuki, p)
  end
end

function Gun.update(g, pcx, pcy)
  local mouse_dir, mx, my = get_mouse_dir(pcx, pcy)
  g.angle = math.atan(mouse_dir.y, mouse_dir.x) - g.angle_offset
  g.x = pcx - g.w / 2 + mouse_dir.x * GUN_OFFSET_RADIUS
  g.y = pcy - g.h / 2 + mouse_dir.y * GUN_OFFSET_RADIUS
  g.cx, g.cy = g.x + g.w / 2, g.y + g.h / 2
  g.ray_dir = util.vec_normalize({ x = mx - g.cx, y = my - g.cy })
end

function Gun.draw(g, action, tsuki)
  if action == "idle" then return end

  local mx, my = input.mouse()
  local dist = util.vec_dist_sq({ x = mx, y = my }, { x = g.cx, y = g.cy })
  if dist <= GUN_OFFSET_RADIUS ^ 2 then return end

  local cfg = Player.ACTIONS[action]
  local ramp = cfg.color_ramp
  local time = neko.elapsed
  local dir = g.ray_dir
  local reach = REACH

  -- shared p01 triangle oscillator for capture beam and ring nest
  -- pings pong between 0 and 1 over time
  local pp_phase = (time * PINGPONG_SPEED) % 1
  local p01 = 2 * math.abs(pp_phase - 0.5)

  -- REFACTOR: extract draw capture held helper
  local capturing = g.held or g.worked
  draw_capture_rings(g, capturing, ramp, p01)

  -- REFACTOR: extract beam columns helper
  local columns = beam_columns(dir, g.cx, g.cy, BEAM_WIDTH, RAY_COUNT)

  if capturing then
    local e = g.held or g.worked
    local ex, ey = e.cx, e.cy
    if g.worked then ex, ey = Enemy.anim_pose(e) end
    dir = util.vec_normalize({ x = ex - g.cx, y = ey - g.cy })
    reach = util.vec_dist({ x = ex, y = ey }, { x = g.cx, y = g.cy })
    local pulse_pos = (1 - p01) * reach
    for _, o in ipairs(columns) do
      for i = 2, reach do
        local density = 1 - (i / reach)
        local env = util.clamp(1 - math.abs(i - pulse_pos) / CAPTURE_BEAM_PULSE_WIDTH, 0, 1)
        local idx = util.clamp(math.floor(env * (#ramp - 1)) + 1, 1, #ramp)
        local x = o[1] + dir.x * i
        local y = o[2] + dir.y * i
        if tsuki_blocks(g.cx, g.cy, x, y, tsuki) then break end
        local cond = (i + math.floor(time * 6)) % 3 < density * 3
        if cond then
          gfx.px(x, y, Colors[ramp[idx]])
        end
      end
    end
  else
    for _, o in ipairs(columns) do
      for i = 2, reach do
        local phase = i * FREQ - time * BAND_SPEED * cfg.sign
        local wave = (math.sin(phase) + 1) / 2
        local density = 1 - (i / reach)
        local idx = util.clamp(math.floor(wave * (#ramp - 1)) + 1, 1, #ramp)
        local x = o[1] + dir.x * i
        local y = o[2] + dir.y * i
        if tsuki_blocks(g.cx, g.cy, x, y, tsuki) then break end
        local cond = (i + math.floor(time * 6)) % 3 < density * 3
        if cond then
          gfx.px(x, y, Colors[ramp[idx]])
        end
      end
    end
  end
end

return Gun
