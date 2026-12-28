-- The Moon leg (ADR 0016), as the descriptor it is given has it: Waxing Moon or Waning Moon. This file
-- only wires things together: the rules are in sim/, what they look and sound like in moon/.
local MenuItems = require("ui.menu_items")
local Journey = require("sim.journey")
local Controls = require("moon.controls")
local Feedback = require("moon.feedback")

local draw_beam = require("moon.draw_beam")
local draw_drift = require("moon.draw_drift")
local draw_edge = require("moon.draw_edge")
local draw_ending = require("moon.draw_ending")
local draw_fragments = require("moon.draw_fragments")
local draw_fuse = require("moon.draw_fuse")
local draw_health = require("moon.draw_health")
local draw_hud = require("moon.draw_hud")
local draw_invaders = require("moon.draw_invaders")
local draw_moon = require("moon.draw_moon")
local draw_rat = require("moon.draw_rat")
local draw_reticle = require("moon.draw_reticle")
local draw_seats = require("moon.draw_seats")
local draw_thieves = require("moon.draw_thieves")
local draw_waves = require("moon.draw_waves")
local moving_things = require("moon.moving_things")

local LINGER = 2 -- seconds the end of the run stays on screen before its end screen

local MoonLeg = {}

local function start(state, descriptor)
  MenuItems.back_to_main_menu(state)
  state.particles = {}
  state.smears = {}
  state.journey = Journey.new({ rng = math.random, leg = descriptor })
  state.linger = LINGER
  local leg = state.journey.leg
  state.stars = leg.descriptor.starfield and Starfield.init(leg.arena.w, leg.arena.h) or {}
  state.entities = moving_things(leg)
  -- Aiming goes on past the window's sides, where a click would leave the game. The reticle shows the aim.
  input.set_mouse_grabbed(true)
  Music.play(Music.GAMEPLAY)
end

function MoonLeg.close(state)
  input.set_mouse_grabbed(false)
  state.journey = nil
  state.spawn_effect = nil
  state.entities = {}
  state.particles = {}
  state.smears = {}
end

local function leave(dt, state)
  state.linger = state.linger - dt
  if state.linger > 0 then return end
  state.run_result = state.journey.result
  state.run_result.retry_scene = state.current_scene
  Online.post(state, state.run_result)
  Scene.switch_to(state, state.run_result.outcome == "won" and Scene.VICTORY or Scene.GAME_OVER)
end

function MoonLeg.fixed_update(dt, state)
  local journey = state.journey
  journey:step(Controls.intent(journey.leg))
  Feedback.play(journey)
  if journey.over then leave(dt, state) end
  state.entities = moving_things(journey.leg)
end

function MoonLeg.update(dt, state)
  ParticleManager.update(dt)
  Smear.update(dt, state.smears)
end

function MoonLeg.draw(state)
  local leg = state.journey.leg
  gfx.clear(Colors.NIGHT)
  Starfield.draw(state.stars)
  draw_edge(leg)
  ParticleManager.draw()
  if leg.moon then draw_moon(leg.moon) end
  Smear.draw(state.smears)
  draw_beam(leg)
  draw_fragments(leg)
  draw_thieves(leg)
  draw_invaders(leg)
  draw_seats(leg)
  draw_drift(leg)
  draw_fuse(leg)
  if leg.pilot_in_play then
    draw_rat(leg)
    draw_health(leg)
  end
  draw_hud(state.journey)
  draw_waves(leg) -- over the HUD, which would hide a telegraph at the bottom
  if leg.pilot_in_play and not leg.ending then draw_reticle(leg) end
  draw_ending(state.journey)
  Dev.draw_over(state)
end

-- The scene that plays this descriptor.
return function(descriptor)
  return setmetatable({ init = function(state) start(state, descriptor) end }, { __index = MoonLeg })
end
