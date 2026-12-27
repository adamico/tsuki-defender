-- A piece bitten off the Moon and run away with, and the player getting it back.
local CHEESE = { Colors.YELLOW, Colors.ORANGE, Colors.WHITE }

local Theft = { on = {} }

-- Crumbs fly from the hole, the way the thief runs.
function Theft.on.robbed(event)
  Sfx.play(Sfx.ROBBED)
  local outward = math.deg(math.atan(event.ny, event.nx))
  ParticleManager.spawn(event.x, event.y, {
    num = 18,
    colors = CHEESE,
    speed_range = { 80, 190 },
    angle_range = { outward - 75, outward + 75 },
    lifetime_range = { 0.3, 0.7 },
    radius_range = { 2, 5 },
  })
end

-- A dead thief is heard bursting already.
function Theft.on.piece_freed(event)
  if event.caught then Sfx.play(Sfx.THIEF_CAUGHT) end
  ParticleManager.spawn(event.x, event.y, {
    num = 14,
    colors = CHEESE,
    speed_range = { 60, 130 },
    angle_range = { 0, 360 },
    lifetime_range = { 0.3, 0.6 },
    radius_range = { 2, 4 },
  })
end

return Theft
