local Collision = {}

Collision.IMPACT_THRESHOLD = 22000
Collision.SAFETY = 1.5

-- Energy per unit of target mass needed for a hot body to burst it, and the energy that
-- burst costs the burster. Distinct from IMPACT_THRESHOLD, which is an absolute KE floor
-- for player damage — different units, kept separate on purpose.
Collision.BURST_TOUGHNESS = 1500

local function calc_restitution(a, b)
  local restitution = 1
  if (a.enemy and b.enemy)
      or (a.player and b.enemy)
      or (b.player and a.enemy) then
    restitution = 0.6
  end

  return restitution
end

local function calc_r(wa, wb)
  return wa / 2 + wb / 2
end

local function check(a, b)
  local dx, dy = b.cx - a.cx, b.cy - a.cy
  local d2 = dx * dx + dy * dy
  local r = calc_r(a.w, b.w)
  return d2 > 0 and d2 < r * r, dx, dy, d2
end

local function calc_vn(a, b, dx, dy, d2)
  local d = math.sqrt(d2)
  local nx, ny = dx / d, dy / d
  local rvx, rvy = b.vel.x - a.vel.x, b.vel.y - a.vel.y

  return rvx * nx + rvy * ny, nx, ny
end

local function calc_impact_energy(a, b, vn)
  return 0.5 * (a.mass * b.mass) / (a.mass + b.mass) * vn * vn
end

-- The work needed to break `target`: the gate tests impact energy against it, and a
-- successful burst charges the burster the same amount. One dial, one quantity.
local function burst_cost(target)
  return target.mass * Collision.BURST_TOUGHNESS
end

-- Exposed so headless checks can drive the shipped physics instead of re-deriving it.
Collision.impact_energy = calc_impact_energy
Collision.burst_cost = burst_cost

local function calc_inv_mass(e)
  return (e.static or e.latched_to or e.penetrating) and 0 or 1 / e.mass
end

local function resolve_velocity(a, b, vn, nx, ny)
  if vn > 0 then return end

  local inv_a_m = calc_inv_mass(a)
  local inv_b_m = calc_inv_mass(b)
  local j = -(1 + calc_restitution(a, b)) * vn / (inv_a_m + inv_b_m)
  a.vel.x = a.vel.x - (j * inv_a_m * nx)
  a.vel.y = a.vel.y - (j * inv_a_m * ny)
  b.vel.x = b.vel.x + (j * inv_b_m * nx)
  b.vel.y = b.vel.y + (j * inv_b_m * ny)
end

local function resolve_position(a, b, nx, ny, d2)
  local overlap = calc_r(a.w, b.w) - math.sqrt(d2)
  local inv_a_m = calc_inv_mass(a)
  local inv_b_m = calc_inv_mass(b)
  local corr = overlap / (inv_a_m + inv_b_m)
  a.cx = a.cx - (corr * inv_a_m * nx)
  a.cy = a.cy - (corr * inv_a_m * ny)
  b.cx = b.cx + (corr * inv_b_m * nx)
  b.cy = b.cy + (corr * inv_b_m * ny)
  if inv_a_m > 0 then
    a.x = a.cx - a.w / 2
    a.y = a.cy - a.h / 2
  end
  if inv_b_m > 0 then
    b.x = b.cx - b.w / 2
    b.y = b.cy - b.h / 2
  end
end

-- A burst costs the burster the work it took to break the target, so the loss scales off
-- the same dial as the gate: a barely-sufficient burst nearly stops the burster, a large
-- overshoot barely slows, and a body ploughing a line decelerates until it drops below
-- threshold and starts ricocheting instead.
local function spend_energy(burster, e_cost)
  local ke = 0.5 * burster.mass * (burster.vel.x ^ 2 + burster.vel.y ^ 2)
  if ke <= 0 then return end

  local scale = math.sqrt(math.max(0, ke - e_cost) / ke)
  burster.vel.x = burster.vel.x * (scale)
  burster.vel.y = burster.vel.y * (scale)
end

local function resolve_contact(a, b, vn)
  if vn > 0 then return false end

  local E = calc_impact_energy(a, b, vn)
  if Tsuki.try_contact(a, b, E) then return false end
  local a_hot, b_hot = Entity.is_hot(a), Entity.is_hot(b)

  -- player vs enemy
  local p = (a.player and a) or (b.player and b) or nil
  if p and (a_hot or b_hot) and p.invuln_timer <= 0 then
    local other = (p == a) and b or a
    local killer = Entity.is_hot(other) and other or p
    local E_killer = 0.5 * killer.mass * (killer.vel.x ^ 2 + killer.vel.y ^ 2)
    Player.damage(p, Player.DAMAGE_FACTOR * (E_killer - Collision.IMPACT_THRESHOLD))
  end

  -- A hot body bursts a target only if the impact clears the target's mass-scaled
  -- toughness; otherwise it ricochets off via the normal bounce path below.
  local a_bursts = a_hot and b.enemy and E >= burst_cost(b)
  local b_bursts = b_hot and a.enemy and E >= burst_cost(a)

  if a_bursts and b_bursts then
    Enemy.die(a)
    Enemy.die(b)
    return true
  end

  if a_bursts then
    Enemy.die(b)
    spend_energy(a, burst_cost(b))
    return true
  end

  if b_bursts then
    Enemy.die(a)
    spend_energy(b, burst_cost(a))
    return true
  end

  return false
end

local function resolve_pair(a, b)
  local coll, dx, dy, d2 = check(a, b)
  if not coll then return end

  local vn, nx, ny = calc_vn(a, b, dx, dy, d2)
  if resolve_contact(a, b, vn) then return end

  if calc_inv_mass(a) + calc_inv_mass(b) == 0 then return end

  resolve_velocity(a, b, vn, nx, ny)
  resolve_position(a, b, nx, ny, d2)

  if vn < 0 then
    return { nx = nx, ny = ny, vn = -vn }
  end
end

-- The sub-resolvers apply the physics eagerly (in loop order, so later pairs resolve against
-- updated state) and record each non-terminal contact as a Bump on `bumps`. They reach no
-- presentation global: the scene drains `state.bumps` and calls `bump:present()`.

local function resolve_enemy_enemy(bumps, enemies)
  for i = 1, #enemies do
    local a = enemies[i]
    if a.active then
      for j = i + 1, #enemies do
        local b = enemies[j]
        if b.active and not b.penetrating then
          local hit = resolve_pair(a, b)
          if hit then bumps[#bumps + 1] = Bump.dynamic(a, hit) end
        end
      end
    end
  end
end

local function resolve_player_enemy(bumps, p, enemies)
  if not (p and p.active) then return end
  for _, e in ipairs(enemies) do
    if e.active then
      local hit = resolve_pair(p, e)
      if hit then bumps[#bumps + 1] = Bump.dynamic(p, hit) end
    end
  end
end

local function resolve_enemy_tsuki(bumps, t, enemies)
  if not (t and t.active) then return end

  for _, e in ipairs(enemies) do
    if e.active then
      local hit = resolve_pair(e, t)
      bumps[#bumps + 1] = Bump.static(t, e, hit)
    end
  end
end

local function resolve_player_tsuki(bumps, p, t)
  if not (p and p.active) then return end
  local hit = resolve_pair(p, t)
  bumps[#bumps + 1] = Bump.static(t, p, hit)
end

function Collision.as_pair(a, b, tag)
  if a.static and b[tag] then return a, b end
  if b.static and a[tag] then return b, a end

  return nil
end

function Collision.is_hard(E)
  return E > Collision.IMPACT_THRESHOLD
end

function Collision.resolve(state)
  local bumps = {}
  state.bumps = bumps
  resolve_enemy_enemy(bumps, state.enemies)
  resolve_player_enemy(bumps, state.player, state.enemies)
  resolve_enemy_tsuki(bumps, state.tsuki, state.enemies)
  resolve_player_tsuki(bumps, state.player, state.tsuki)
end

return Collision
