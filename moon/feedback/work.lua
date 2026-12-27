-- What the beam does to a latched body when a job is done.
local Work = { on = {} }

local function outward(event)
  return math.deg(math.atan(event.ny, event.nx))
end

-- Throws a burst to both sides along the rim, each `turn` degrees from the way out and `spread` wide
-- either way.
local function burst_along_rim(event, turn, spread, burst)
  for _, side in ipairs({ -1, 1 }) do
    local along = outward(event) + side * turn
    burst.angle_range = { along - spread, along + spread }
    ParticleManager.spawn(event.x + event.nx * 4, event.y + event.ny * 4, burst)
  end
end

-- What it had eaten goes back into the hole it leaves.
function Work.on.plucked(event)
  ParticleManager.spawn(event.x, event.y, {
    num = 16,
    colors = { Colors.LIME, Colors.YELLOW, Colors.WHITE },
    speed_range = { 60, 140 },
    angle_range = { outward(event) - 70, outward(event) + 70 },
    lifetime_range = { 0.3, 0.6 },
    radius_range = { 2, 4 },
  })
end

-- The piece melts away to both sides along the rim.
function Work.on.fused(event)
  Sfx.play(Sfx.FUSE)
  burst_along_rim(event, 75, 15, {
    num = 12,
    colors = { Colors.YELLOW, Colors.WHITE, Colors.LIME },
    speed_range = { 50, 130 },
    lifetime_range = { 0.4, 0.8 },
    radius_range = { 2, 5 },
  })
end

-- Grey dust, and none of the cheese: the piece didn't take.
function Work.on.spalled(event)
  Sfx.play(Sfx.SPALL)
  burst_along_rim(event, 60, 25, {
    num = 14,
    colors = { Colors.SILVER, Colors.SILVER, Colors.GRAY },
    speed_range = { 50, 120 },
    lifetime_range = { 0.3, 0.8 },
    radius_range = { 3, 6 },
  })
end

-- A jet of what is left, the way the piece is spat.
function Work.on.crushed(event)
  Sfx.play(Sfx.CRUSH)
  local body = event.body
  ParticleManager.spawn(body.x, body.y, {
    num = 28,
    colors = { Colors.WHITE, Colors.RED, Colors.PURPLE, Colors.ORANGE },
    speed_range = { 140, 300 },
    angle_range = { outward(event) - 80, outward(event) + 80 },
    lifetime_range = { 0.25, 0.6 },
    radius_range = { 3, 7 },
  })
end

return Work
