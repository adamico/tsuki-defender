CANVAS_W, CANVAS_H = 640, 640

local GAME_ID = "com.kc00l.tsuki-defender"

Colors = require("colors")
UI = require("ui.ui")
Menu = require("ui.menu")
Spr = require("spr")
Sfx = require("sfx.sfx")
Music = require("music.music")
ParticleManager = require("vfx.particle_manager")
Starfield = require("vfx.starfield")
Smear = require("vfx.smear")
Metadata = neko.read_json("metadata.json")
Dev = require("dev") -- the old modules in it use the globals above, and the scenes use it
Online = require("online")
Scene = require("scenes.scene")

require("sim.balance").check()
Online.setup(GAME_ID)

function _config()
  -- @type Nekomata.Config
  return {
    name = "Tsuki Defender",
    game_id = GAME_ID,
    network = true, -- for the leaderboard
    sprite_size = 8,
    game_width = CANVAS_W,
    game_height = CANVAS_H,
    max_fps = 240, -- draw on every refresh; the simulation still steps at 60 (scenes/scene.lua)
    -- pixel_perfect = true,
  }
end

function _init()
  print("init: v" .. Metadata.version)
  State = {
    paused = false,
    particles = {},
    screen_shake = false,
  }
  Online.load(State)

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

  Online.update(dt, State)
  Dev.update(State)
end

-- Draws while paused on purpose: pause exists to freeze a prototype and look at it, and
-- skipping the draw leaves an empty window that reads as a hang. Only update pauses.
function _draw(_dt)
  Scene.draw(State)
end
