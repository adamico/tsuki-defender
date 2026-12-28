local Sfx = {}

Sfx.CANCEL = "cancel"
Sfx.NAVIGATE = "navigate"

-- Wave
Sfx.WAVE_START = "confirm"
Sfx.DRIFT = "drift"

-- Game Over/Victory
Sfx.GAME_OVER = "game_over"
Sfx.VICTORY = "victory"

-- Entity
Sfx.ENTITY_BUMP = "entity_bump"
Sfx.ENTITY_EDGE = "entity_edge"

-- Player
Sfx.PLAYER_SPAWN = "player_spawn"
Sfx.PLAYER_HIT = "player_hit"
Sfx.PLAYER_THRUSTER = "player_thruster"
Sfx.GUN_RELEASE = "gun_release"
Sfx.GUN_PULL = "gun_pull"
Sfx.GUN_PUSH = "gun_push"
Sfx.GUN_CAPTURE = "gun_capture"

Sfx.ACTION_START = {
  pull    = Sfx.GUN_PULL,
  push    = Sfx.GUN_PUSH,
  capture = Sfx.GUN_CAPTURE,
  -- idle -> release handled separately
}

-- Beam work on a latched body
Sfx.FUSE = "fuse"
Sfx.SPALL = "spall"
Sfx.CRUSH = "crush"

-- Theft
Sfx.ROBBED = "robbed"
Sfx.THIEF_CAUGHT = "thief_caught"

-- Enemy

Sfx.ENEMY_BURST = "enemy_burst"
Sfx.ENEMY_CAPTURED = "enemy_captured"
Sfx.ENEMY_LATCHED = "enemy_latched"
Sfx.ENEMY_BITE = "enemy_bite"
Sfx.PEST_TELEGRAPH = { name = "pest_leech_telegraph", pitch = 1.0 }
Sfx.LEECH_TELEGRAPH = { name = "pest_leech_telegraph", pitch = 0.5 }
Sfx.DART_TELEGRAPH = { name = "dart_bolide_telegraph", pitch = 1.0 }
Sfx.BOLIDE_TELEGRAPH = { name = "dart_bolide_telegraph", pitch = 0.5 }

-- Impact cooldowns. A crowded field has many bodies contacting in the same frame;
-- the per-entity latches (e.tsuki_bumped, e.at_edge) stop one body re-triggering its
-- own sound but cannot see across bodies, so the aggregate rate needs its own cap.
-- Edge bounces cluster differently from body-to-body contacts — tune these apart.
Sfx.BUMP_SFX_DELAY = 0.09
Sfx.EDGE_SFX_DELAY = 0.09

-- The one place that talks to the synth. A sound's name is its instrument file's.
-- `volume` scales the instrument's own, and `pitch` is a ratio (2 is an octave up).
function Sfx.play(name, volume, pitch)
  local instrument = require("instruments." .. name)
  synth.sfx(setmetatable({
    volume = instrument.volume * (volume or 1),
    freq = instrument.freq * (pitch or 1),
  }, { __index = instrument }))
end

local clock = 0
local last_played = {}

function Sfx.tick(dt)
  clock = clock + dt
end

-- Plays only if this sound has been quiet for `delay`. Keyed by instrument name, so
-- the pitch variants that share one (pest/leech, dart/bolide) share one gate — it is
-- the repeated sound that machine-guns, not the pitch.
function Sfx.play_gated(sound, delay)
  local name = type(sound) == "table" and sound.name or sound
  if clock - (last_played[name] or -math.huge) < delay then return end
  last_played[name] = clock

  if type(sound) == "table" then
    Sfx.play(sound.name, 1.0, sound.pitch)
  else
    Sfx.play(sound)
  end
end

-- Test seam: spec/sfx_gate_spec.lua needs a clean clock between cases.
function Sfx.reset_gates()
  clock = 0
  last_played = {}
end

function Sfx.play_rand_pitch(name, vol)
  vol = vol or 1.0
  Sfx.play(name, vol, 0.8 + math.random(0, 20) / 100)
end

return Sfx
