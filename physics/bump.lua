-- A bump is the elastic rebound of two peers with no terminal outcome.
local Bump = {}

local REARM_MARGIN = 2

---@alias Manifold { nx: number, ny: number, vn: number }
---@alias Bump table

---@param a table collider
---@param hit Manifold
---@return Bump
function Bump.dynamic(a, hit)
  -- Snapshot the contact face: later pairs in the same pass move the body before drain.
  return {
    static = false,
    cx = a.cx,
    cy = a.cy,
    w = a.w,
    h = a.h,
    nx = hit.nx,
    ny = hit.ny,
    vn = hit.vn,
  }
end

---@param t table static peer (the Tsuki)
---@param e table moving body
---@param hit Manifold? nil on a non-rebound frame
---@return Bump
function Bump.static(t, e, hit)
  -- Recorded every frame, hit or not, so the once-per-rest rearm can see the body drift clear.
  return { static = true, t = t, e = e, hit = hit }
end

local function present(bump)
  if bump.static then
    local t, e, hit = bump.t, bump.e, bump.hit
    local d = math.sqrt((e.cx - t.cx) ^ 2 + (e.cy - t.cy) ^ 2)
    if d > t.w / 2 + e.w / 2 + REARM_MARGIN then e.tsuki_bumped = false end

    if hit and not e.tsuki_bumped and not e.captured then
      Sfx.play_gated(Sfx.ENTITY_BUMP, Sfx.BUMP_SFX_DELAY)
      if State.screen_shake and e.shake then effect.screen_shake(0.2, hit.vn / 100) end
      ParticleManager.bounce(e.cx + hit.nx * e.w / 2, e.cy + hit.ny * e.h / 2)
      e.tsuki_bumped = true
    end
    return
  end

  Sfx.play_gated(Sfx.ENTITY_BUMP, Sfx.BUMP_SFX_DELAY)
  ParticleManager.bounce(bump.cx + bump.nx * bump.w / 2, bump.cy + bump.ny * bump.h / 2)
end

---@param bumps Bump[]
function Bump.drain(bumps)
  for _, bump in ipairs(bumps) do present(bump) end
end

return Bump
