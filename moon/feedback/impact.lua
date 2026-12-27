-- Bodies destroyed, what they do to the Moon, and the trail of one fast enough to do it.
local Physics = require("sim.physics")

local Impact = { on = {} }

function Impact.each_step(leg)
  for _, body in ipairs(leg.bodies) do
    if Physics.is_hot(body) then
      local behind = math.deg(math.atan(body.vel.y, body.vel.x)) - 180
      ParticleManager.hot_trail(body.x, body.y, behind)
    end
  end
end

-- The debris flies on the way the body was going, or back off the Moon. A crush looks and sounds
-- like itself.
function Impact.on.burst(event)
  if event.on == "crush" then return end
  local dx, dy = event.vx, event.vy
  if event.on == "moon" then dx, dy = event.nx, event.ny end
  Sfx.play(Sfx.ENEMY_BURST)
  ParticleManager.explosion(event.x, event.y, 12, {
    angle = math.deg(math.atan(dy, dx)),
    spread = 90,
  })
end

function Impact.on.crater(event)
  ParticleManager.disintegrate(event.x, event.y, event.nx, event.ny)
  Smear.spawn(State.smears, event.x, event.y, -event.ny, event.nx, event.radius)
end

return Impact
