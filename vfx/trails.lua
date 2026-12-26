-- The particles that moving bodies leave behind. Emitted once per fixed step, so a trail is as
-- thick on a 144 Hz display as on a 60 Hz one.
local Trails = {}

local function exhaust(p)
  if p.input.x == 0 and p.input.y == 0 then return end

  ParticleManager.exhaust(
    p.cx, p.cy,
    math.deg(math.atan(p.input.y, p.input.x) - math.pi)
  )
end

local function hot(e)
  if not Entity.is_hot(e) then return end

  local nv = util.vec_normalize(e.vel)
  ParticleManager.hot_trail(e.cx, e.cy, math.deg(math.atan(nv.y, nv.x)) - 180)
end

function Trails.emit(state)
  for _, e in ipairs(state.entities) do
    if e.player then
      if e.spawned and not e.dead then
        exhaust(e)
        hot(e)
      end
    elseif e.active then
      hot(e)
    end
  end
end

return Trails
