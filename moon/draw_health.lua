-- The rat's health: a bar at its feet, from the first hit on.
local WIDTH, HEIGHT = 24, 4
local BELOW = 22 -- clear of the rat's art, which is taller than its hull
local LOW = 0.4  -- a share one more hit can take

return function(leg)
  local pilot = leg.pilot
  if pilot.health <= 0 or pilot.health >= pilot.max_health then return end

  local share = pilot.health / pilot.max_health
  local x = util.clamp(pilot.x - WIDTH / 2, 1, leg.arena.w - WIDTH - 1)
  local y = math.min(pilot.y + BELOW, leg.arena.h - HEIGHT - 1)
  gfx.rect_fill(x - 1, y - 1, WIDTH + 2, HEIGHT + 2, Colors.NIGHT)
  gfx.rect_fill(x, y, WIDTH, HEIGHT, Colors.SHADOW)
  gfx.rect_fill(x, y, WIDTH * share, HEIGHT, share > LOW and Colors.GREEN or Colors.RED)
end
