-- The pilot's arrival, the waves, the drift between them, and the sound of each invader coming in.
-- A telegraph itself is silent: its sound plays when the invader enters.
local SpawnEffect = require("vfx.spawn_effect")
local Numbers = require("sim.numbers")

local Waves = { on = {} }

function Waves.each_step()
  SpawnEffect.update(Numbers.STEP, State.spawn_effect)
end

function Waves.on.pilot_spawning(event)
  State.spawn_effect = SpawnEffect.start(event.x, event.y)
end

function Waves.on.pilot_spawned()
  Sfx.play(Sfx.PLAYER_SPAWN)
  if State.screen_shake then effect.screen_shake(0.3, 2) end
end

function Waves.on.wave_started()
  Sfx.play(Sfx.WAVE_START)
end

function Waves.on.drifting()
  Sfx.play(Sfx.DRIFT)
end

function Waves.on.spawned(event)
  local sound = Sfx[string.upper(event.archetype) .. "_TELEGRAPH"]
  Sfx.play(sound.name, 1, sound.pitch)
end

return Waves
