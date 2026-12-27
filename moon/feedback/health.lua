-- The rat getting hurt, and what is lost at the end.
local Health = { on = {} }

function Health.on.pilot_hit()
  Sfx.play(Sfx.PLAYER_HIT)
end

function Health.on.leg_lost(event, leg)
  Sfx.play(Sfx.GAME_OVER, 0.7, 1.5) -- the end screen plays it in full
  if event.cause == "pilot" then
    ParticleManager.explosion(leg.pilot.x, leg.pilot.y, 12, { angle = 0, spread = 360 })
    return
  end
  local moon = leg.moon
  for angle = 0, 330, 30 do
    local nx, ny = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    ParticleManager.explosion(moon.x + nx * moon.radius, moon.y + ny * moon.radius, 6,
      { angle = angle, spread = 60 })
  end
end

return Health
