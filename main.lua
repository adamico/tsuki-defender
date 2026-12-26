local dim = 480
ARENA_W, ARENA_H = dim, dim

Dev = require("dev")
Colors = require("colors")
UI = require("ui.ui")
Menu = require("ui.menu")
Spr = require("spr")
Sfx = require("sfx.sfx")
Music = require("music.music")
Entity = require("entities.entity")
Enemy = require("entities.enemy")
Collision = require("physics.collision")
Bump = require("physics.bump")
Player = require("entities.player")
Tsuki = require("entities.tsuki")
Scene = require("scenes.scene")
Metadata = neko.read_json("metadata.json")
ParticleManager = require("vfx.particle_manager")
Starfield = require("vfx.starfield")
Smear = require("entities.smear")
Balance = require("balance")

Balance.check()

DEBUG_COLOR = Colors.RED

function _config()
  -- @type Nekomata.Config
  return {
    name = "Tsuki Defender",
    game_id = "com.kc00l.tsuki-defender",
    sprite_size = 8,
    game_width = ARENA_W,
    game_height = ARENA_H,
    max_fps = 240, -- draw on every refresh; the simulation still steps at 60 (scenes/scene.lua)
    -- pixel_perfect = true,
  }
end

function _init()
  print("init: v" .. Metadata.version)
  State = {
    show_debug = false,
    paused = false,
    particles = {},
    screen_shake = false,
  }

  Scene.switch_to(State, Scene.MAIN_MENU)
end

function _update(dt)
  if input.key_pressed(input.KEY_SPACE) then
    State.paused = not State.paused
  end

  if not State.paused then
    -- Inside the pause guard on purpose: the cooldown clock tracks game time, not wall
    -- time, so a long pause cannot silently re-arm every impact gate. Do not hoist.
    Sfx.tick(dt)
    Scene.update(dt, State)
  end

  for _, sketch in ipairs(Dev.sketches) do
    if input.key_pressed(sketch.key) then
      Scene.switch_to(State, sketch.scene)
    end
  end
end

-- Draws while paused on purpose: pause exists to freeze a prototype and look at it, and
-- skipping the draw leaves an empty window that reads as a hang. Only update pauses.
function _draw(_dt)
  Scene.draw(State)
end
