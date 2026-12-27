-- Latching and eating.
local CHEWING_DELAY = 0.12 -- so that a crowd of eaters doesn't rattle

local Seats = { on = {} }

-- Crumbs of cheese thrown up on both sides of where it bit on.
function Seats.on.latched(event)
  Sfx.play(Sfx.ENEMY_LATCHED)
  local clear = math.floor(3 * event.body.radius) -- fast enough to come out from behind it
  local outward = math.deg(math.atan(event.ny, event.nx))
  ParticleManager.spawn(event.x, event.y, {
    num = 12,
    colors = { Colors.YELLOW, Colors.ORANGE, Colors.WHITE },
    speed_range = { 60 + clear, 110 + clear },
    angle_range = { outward + 85, outward - 85 },
    lifetime_range = { 0.3, 0.6 },
    radius_range = { 2, 4 },
  })
end

function Seats.on.bite(event)
  Sfx.play_gated(Sfx.ENEMY_BITE, CHEWING_DELAY)
  ParticleManager.bite(event.x, event.y)
end

return Seats
