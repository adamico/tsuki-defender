local RADIUS = 88
local ARENA_MIN = math.min(ARENA_W, ARENA_H)
local GRAV_REACH = math.sqrt(2 * (ARENA_MIN / 2) ^ 2)
local GRAV_BRACKET = (GRAV_REACH - RADIUS)
    - ((GRAV_REACH ^ 2) - (RADIUS ^ 2)) / (2 * GRAV_REACH)
local GRAV_CEIL = 42.5
local G = GRAV_CEIL ^ 2 / (2 * GRAV_BRACKET)

local MAX_INTEGRITY = 100
local MARGIN = -0.5

local LIT_COLOR = Colors.YELLOW
local DARK_COLOR = Colors.SHADOW
local SCAR_COLOR = Colors.NIGHT
local SCAR_FLOOR = 0.7
local CRATER_K = 1.1

local BAYER = {
  { 0,  8,  2,  10 },
  { 12, 4,  14, 6 },
  { 3,  11, 1,  9 },
  { 15, 7,  13, 5 },
}

local DITHER_W = 9

local Tsuki = {}

Tsuki.SUN_DIR = { x = 1, y = 0 }
Tsuki.DAMAGE_FACTOR = 0.0006
Tsuki.MAX_INTEGRITY = MAX_INTEGRITY
Tsuki.GRAV_REACH = GRAV_REACH
Tsuki.GRAV_CEIL = GRAV_CEIL
Tsuki.RADIUS = RADIUS

local function lit_dithered_at(px, py, ax, ay)
  local s = ((px + 0.5) * Tsuki.SUN_DIR.x) + ((py + 0.5) * Tsuki.SUN_DIR.y)
  local f = util.clamp((s + DITHER_W) / (2 * DITHER_W), 0, 1) -- 0 (dark) .. 1 (lit)
  local th = (BAYER[(ay % 4) + 1][(ax % 4) + 1] + 0.5) / 16   -- 0..1 threshold from pattern

  return f > th
end

local function die(tsuki)
  tsuki.dead = true
  tsuki.active = false
end

local function attract_entities(tsuki, entities, sign)
  for _, e in ipairs(entities) do
    local dx, dy = tsuki.cx - e.cx, tsuki.cy - e.cy
    local d = math.sqrt(dx * dx + dy * dy)
    if d > RADIUS and d <= tsuki.beam_reach
        and not e.latched_to and not e.captured then
      local strength = Tsuki.grav_accel(d)
      e.grav.x = e.grav.x + ((dx / d) * -sign * strength)
      e.grav.y = e.grav.y + ((dy / d) * -sign * strength)
    end
  end
end

local function two_pi_wrap(a) -- normalize to [0, 2π)
  a = a % (2 * math.pi)
  return a < 0 and a + 2 * math.pi or a
end

local function occupied_wedges(t, e)
  local e_r = e.w / 2
  local D = RADIUS + e_r
  local wedges = {}
  for _, l in ipairs(t.latchers) do
    if l.active and l.latched_to == t then
      wedges[#wedges + 1] = {
        a = math.atan(l.cy - t.cy, l.cx - t.cx),
        half_w = (l.w / 2 + e_r) / D + MARGIN,
      }
    end
  end

  return wedges
end

local function nearest_in_arc(entry_angle, lo, len)
  if two_pi_wrap(entry_angle - lo) <= len then return entry_angle, 0 end

  local d_lo = two_pi_wrap(lo - entry_angle)
  local d_hi = two_pi_wrap(entry_angle - (lo + len))

  if d_lo < d_hi then return lo, d_lo end

  return lo + len, d_hi
end

-- latchers occupy arcs on the crust circle
-- seat e at the angle nearest its touch point that fits in a free arc
-- or nil if none.
local function fit_seat(t, e)
  local entry_angle = math.atan(e.cy - t.cy, e.cx - t.cx)
  local wedge = occupied_wedges(t, e)
  if #wedge == 0 then return entry_angle end -- empty surface: latch where it touched

  table.sort(wedge, function(p, q) return p.a < q.a end)

  local n = #wedge
  local best_ang, best_cost = nil, math.huge
  for i = 1, n do
    local w1, w2 = wedge[i], wedge[(i % n) + 1]
    local sep = (n == 1) and (2 * math.pi) or two_pi_wrap(w2.a - w1.a)
    local len = sep - w1.half_w - w2.half_w -- free room for e's centre in this arc
    if len > 0 then
      local ang, cost = nearest_in_arc(entry_angle, w1.a + w1.half_w, len)
      if cost < best_cost then best_cost, best_ang = cost, ang end
    end
  end

  return best_ang -- nil only if every arc is fully closed
end

local function flush_latchers(t)
  for i = #t.latchers, 1, -1 do
    local l = t.latchers[i]
    if not (l.latched_to and l.active) then
      table.remove(t.latchers, i)
    end
  end
end

local function is_lit(t, px, py)
  return ((px - t.cx) * Tsuki.SUN_DIR.x + (py - t.cy) * Tsuki.SUN_DIR.y) > 0
end

local function stamp_crater(t, x, y, r)
  local radius = CRATER_K * r
  local r2 = radius * radius
  local lx, ly = x - t.cx, y - t.cy
  for _, m in ipairs(t.color_mask) do
    local dx, dy = m[1] - lx, m[2] - ly
    local d2 = dx * dx + dy * dy
    if d2 <= r2 then
      local a = 1 - math.sqrt(d2) / radius
      if not m[4] then t.scarred[#t.scarred + 1] = m end
      m[4] = math.min(SCAR_FLOOR, (m[4] or 0) + a)
    end
  end
end

-- The disc as horizontal runs of one shade, { x, y, length, lit }: about 1,750 draw calls
-- where one per pixel is over 24,000. Reads color_mask in the order spawn writes it, row by
-- row and left to right.
local function build_runs(mask)
  local runs = {}
  local run
  for _, m in ipairs(mask) do
    if run and m[2] == run[2] and m[3] == run[4] and m[1] == run[1] + run[3] then
      run[3] = run[3] + 1
    else
      run = { m[1], m[2], 1, m[3] }
      runs[#runs + 1] = run
    end
  end
  return runs
end

local function try_seat(t, e)
  if is_lit(t, e.cx, e.cy) and (e.latch_cd or 0) <= 0 then
    local seat = fit_seat(t, e)
    if seat then
      Enemy.latch(e, t, seat)
      return true
    else
      e.latch_cd = Enemy.LATCH_REJECT_CD
    end
  end
  return false
end

function Tsuki.spawn(max_integrity)
  local t = {
    x = ARENA_W / 2,
    y = ARENA_H / 2,
    w = RADIUS * 2,
    h = RADIUS * 2,
    vel = { x = 0, y = 0 },
    mass = 1e9,
    beam_reach = GRAV_REACH,
    static = true,
    max_integrity = max_integrity or MAX_INTEGRITY,
    dead = false,
    active = true,
  }

  t.integrity = t.max_integrity

  local r = RADIUS
  local cx, cy = t.x, t.y
  t.color_mask = {}
  for py = -r + 1, r - 1 do
    for px = -r + 1, r - 1 do
      if px * px + py * py <= r * r then
        local ax, ay = cx + px, cy + py
        t.color_mask[#t.color_mask + 1] = {
          px, py, lit_dithered_at(px, py, ax, ay),
        }
      end
    end
  end

  t.runs = build_runs(t.color_mask)
  t.scarred = {} -- the color_mask entries a crater has darkened

  t.latchers = {}
  t.cx, t.cy = t.x, t.y

  return t
end

function Tsuki.grav_accel(d)
  if d <= RADIUS or d > GRAV_REACH then return 0 end

  return G * math.max(0, 1 - d / GRAV_REACH)
end

function Tsuki.burst(t, e, E, nx, ny, smears)
  local r = e.w / 2
  local ecx, ecy = e.cx, e.cy
  Enemy.die(e, false)
  ParticleManager.disintegrate(ecx, ecy, nx, ny)
  Smear.spawn(smears, ecx, ecy, -ny, nx, r)
  stamp_crater(t, ecx, ecy, r)
  if is_lit(t, ecx, ecy) then
    Tsuki.damage(t, Tsuki.DAMAGE_FACTOR * (E - Collision.IMPACT_THRESHOLD))
  end
  e.penetrating = nil
  e.pen_tsuki = nil
  e.pen_E = nil
end

-- A hot body that cleared the hard gate is flagged `penetrating` and keeps sinking; its
-- burst is deferred until it reaches the crust. Tsuki owns that settlement: it walks every
-- body each tick and craters the ones that have arrived. Type-blind on purpose -- an invader
-- and a returning fragment penetrate the same way, so both route through here.
function Tsuki.settle_penetrators(t, bodies, smears)
  for _, e in ipairs(bodies) do
    if e.penetrating then
      local pt = e.pen_tsuki
      local d2 = util.vec_dist_sq({ x = e.cx, y = e.cy }, { x = pt.cx, y = pt.cy })
      if d2 <= Tsuki.RADIUS ^ 2 then
        local n = util.vec_normalize({ x = e.cx - pt.cx, y = e.cy - pt.cy })
        Tsuki.burst(pt, e, e.pen_E, n.x, n.y, smears)
      end
    end
  end
end

function Tsuki.try_contact(a, b, E)
  local t, e = Collision.as_pair(a, b, "enemy")
  if not (t and e) then return false end
  if e.captured then return false end

  if Collision.is_hard(E) then
    e.penetrating = true
    e.pen_tsuki = t
    e.pen_E = E
    return true
  end

  return try_seat(t, e)
end

function Tsuki.damage(t, amount)
  t.integrity = math.max(0, t.integrity - amount)

  if t.integrity <= 0 then
    die(t)
  end
end

function Tsuki.update(t, entities)
  if not t.active then return end

  t.cx, t.cy = t.x, t.y
  attract_entities(t, entities, -1)
  flush_latchers(t)
end

function Tsuki.draw(t)
  if not t.active then return end

  for _, run in ipairs(t.runs) do
    gfx.rect_fill(t.cx + run[1], t.cy + run[2], run[3], 1, run[4] and LIT_COLOR or DARK_COLOR)
  end
  for _, m in ipairs(t.scarred) do
    gfx.px(t.cx + m[1], t.cy + m[2], SCAR_COLOR, m[4])
  end
end

return Tsuki
