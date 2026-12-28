-- The rat's jetpack.
local Physics = require("sim.physics")

local Flight = { on = {} }

local FULL_PLUME = 5 -- particles a step, for a move asked for at full length
local SPREAD = 10    -- degrees, either way

-- Exhaust leaves the hull opposite the move asked for, not from the drawn pack: the rat can fly
-- east while facing north, and facing down it has no pack. Its colours are cold, or it would look
-- like the trail of a hot body.
function Flight.each_step(leg)
  local pilot = leg.pilot
  local asked = pilot.asked_move
  local strength = Physics.length(asked.x, asked.y)
  if strength == 0 then return end

  local x = pilot.x - asked.x / strength * pilot.radius
  local y = pilot.y - asked.y / strength * pilot.radius
  local away = math.deg(math.atan(-asked.y, -asked.x))
  -- One by one, so that however few there are, they lean to neither side.
  for _ = 1, math.floor(FULL_PLUME * strength + math.random()) do
    ParticleManager.spawn(x, y, {
      num = 1,
      colors = { Colors.WHITE, Colors.CYAN, Colors.SILVER },
      speed_range = { 90, 170 },
      angle_range = { away + (2 * math.random() - 1) * SPREAD },
      lifetime_range = { 0.15, 0.5 },
      radius_range = { 2, 4 },
    })
  end
end

function Flight.on.thrust()
  Sfx.play(Sfx.PLAYER_THRUSTER)
end

return Flight
