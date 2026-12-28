local MenuItems = require("ui.menu_items")
local Motion = require("physics.motion")
local Descriptors = require("sim.descriptors")
local Numbers = require("sim.numbers")
local Scene = {}

Scene.FIXED_DT = Numbers.STEP -- defined there because the sim can't read the engine's side

Scene.MAIN_MENU = "main_menu"
Scene.WAXING_MOON = "waxing_moon"
Scene.WANING_MOON = "waning_moon"
Scene.MOON_LEGS = { Scene.WAXING_MOON, Scene.WANING_MOON } -- Play starts one of them, at random
Scene.LEADERBOARD = "leaderboard"
Scene.SIGN = "sign"
Scene.CREDITS = "credits"
Scene.GAME_OVER = "game_over"
Scene.VICTORY = "victory"

local play_leg = require("scenes.moon_leg")
local scenes = {
  [Scene.MAIN_MENU] = require("scenes." .. Scene.MAIN_MENU),
  [Scene.WAXING_MOON] = play_leg(Descriptors.WAXING),
  [Scene.WANING_MOON] = play_leg(Descriptors.WANING),
  [Scene.LEADERBOARD] = require("scenes." .. Scene.LEADERBOARD),
  [Scene.SIGN] = require("scenes." .. Scene.SIGN),
  [Scene.CREDITS] = require("scenes." .. Scene.CREDITS),
  [Scene.GAME_OVER] = require("scenes." .. Scene.GAME_OVER),
  [Scene.VICTORY] = require("scenes." .. Scene.VICTORY),
}

for _, sketch in ipairs(Dev.sketches) do
  Scene[string.upper(sketch.scene)] = sketch.scene
  scenes[sketch.scene] = sketch.module
end

local function scene_for(key)
  local scene = scenes[key]
  if scene == nil then
    error("unkown scene: " .. key)
  end
  return scene
end

function Scene.center_text(text, scale, y, offset_x, offset_y, color, alpha)
  local w = neko.measure_text(text)
  local x = neko.GAME_W / 2 - w / 2 * scale + offset_x
  local rotation = 0
  gfx.text_ex(text, x, y + offset_y, scale, rotation, color, alpha, 0)
end

function Scene.switch_to(state, key)
  state.pending_scene = key
  return true
end

function Scene.update(dt, state)
  if state.pending_scene then
    local next_key = state.pending_scene
    if state.current_scene then
      scene_for(state.current_scene).close(state)
    end
    Menu:clear()
    MenuItems.common(state)
    scene_for(next_key).init(state)
    state.current_scene = next_key
    state.pending_scene = nil
    state.accum = 0 -- a switch-frame dt spike must not dump a burst of ticks into the new scene
  end

  local scene = scene_for(state.current_scene)

  -- The engine owns the fixed-timestep clock:
  -- drain accumulated time in fixed steps into scene.fixed_update,
  -- then one idle update per frame.
  if scene.fixed_update then
    state.accum = (state.accum or 0) + dt
    while state.accum >= Scene.FIXED_DT do
      Motion.remember(state)
      scene.fixed_update(Scene.FIXED_DT, state)
      state.accum = state.accum - (Scene.FIXED_DT)
    end
  end

  scene.update(dt, state)
end

function Scene.draw(state)
  local scene = scene_for(state.current_scene)
  if scene.fixed_update then
    Motion.draw_between(state, state.accum / Scene.FIXED_DT, function() scene.draw(state) end)
  else
    scene.draw(state)
  end
  Menu:draw()
end

return Scene
