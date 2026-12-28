local Descriptors = require("sim.descriptors")
local Numbers = require("sim.numbers")
local Face = require("moon.face")
local MovingSky = require("vfx.moving_sky")
local OptionList = require("ui.option_list")

local TEXT_COLOR = Colors.WHITE
local TITLE_COLOR = Colors.YELLOW
local SHADOW_COLOR = Colors.NIGHT

-- A Moon that goes through all its phases, over and over, as in the sky: the light comes in from the
-- right, and leaves to the left. Its sun has the bearing of the legs', so it shows the same holes.
local MOON = { x = CANVAS_W / 2, y = 215, radius = 96 }
local CYCLE_SECONDS = 60
local OPTIONS_X, OPTIONS_Y = 275, 357 -- below it
local PAGE_Y = 325 -- the name of the page, above its options
local VERSION_Y = 88

local moon -- made when the menu first opens
local cycle = 0.09 -- how far through the phases it is: 0 is new, 0.5 is full. It opens on a thin crescent.

local function sun_phase()
  return math.pi * (1.5 - 2 * cycle)
end

local function make_moon()
  local band = Numbers.moon.band * MOON.radius / Numbers.moon.radius
  return Face.new(MOON.radius, { bearing = Descriptors.MOON.tsuki.bearing, band = band })
end

local MainMenu = {}

local OPTION = {
  PLAY = "Play",
  LEADERBOARD = "Leaderboard",
  CREDITS = "Credits",
  PROTOTYPES = "Prototypes",
  BACK = "Back",
  QUIT = "Quit",
}

local options = {
  OPTION.PLAY,
  OPTION.LEADERBOARD,
  OPTION.CREDITS,
}

-- Dev-only scenes live one level down: there will be more of these than there are real
-- menu entries, and they must never crowd the actual game. Add new sketches to dev.lua, not to
-- `options` -- the whole point of the submenu is that the top level stops growing.
local prototype_options = {}
local sketch_scenes = {} -- label -> scene
for _, sketch in ipairs(Dev.sketches) do
  table.insert(prototype_options, sketch.label)
  sketch_scenes[sketch.label] = sketch.scene
end
table.insert(prototype_options, OPTION.BACK)

-- which list is on screen. Kept beside the lists so adding a page is one table + one line.
local function current_options(state)
  return state.page == OPTION.PROTOTYPES and prototype_options or options
end

local draw_title = function()
  local title = "Tsuki Defender"
  local scale = 4
  Scene.center_text(title, scale, 40, 2 * scale / 2, 2 * scale / 2, SHADOW_COLOR, 1)
  Scene.center_text(title, scale, 40, 0, 0, TITLE_COLOR, 1)
end

local draw_instructions = function()
  local btn1 = input.mapping_for(input.BTN1) or "?"
  local up = input.mapping_for(input.UP) or "?"
  local down = input.mapping_for(input.DOWN) or "?"

  local text = ""
  text = text .. "Select: [" .. up .. "]"
  text = text .. "/[" .. down .. "] - "
  text = text .. "Confirm: [" .. btn1 .. "/Left Mouse Button]"
  Scene.center_text(text, 1, neko.GAME_H - UI.padding * 5, 0, 0, TEXT_COLOR, 1)
end

local draw_menu = function(state)
  -- name the page you are on, or a submenu just silently swaps the words under the title
  if state.page then
    gfx.text_ex(state.page, OPTIONS_X, PAGE_Y, 1, 0, Colors.SILVER, 1, 0)
  end
  OptionList.draw(current_options(state), state.current_option, OPTIONS_X, OPTIONS_Y)
end

local draw_version = function()
  Scene.center_text("v" .. Metadata.version, 2, VERSION_Y, 0, 0, Colors.SILVER, 1)
end

if #Dev.sketches > 0 then
  table.insert(options, OPTION.PROTOTYPES)
end

if neko.PLATFORM ~= "web" then
  table.insert(options, OPTION.QUIT)
end

local function go_to_page(state, page)
  state.page = page
  state.current_option = 1
  Sfx.play(Sfx.NAVIGATE)
end

function MainMenu.init(state)
  state.current_option = 1
  state.page = nil -- nil = the top level
  moon = moon or make_moon()
  Music.play(Music.MAIN_MENU)
end

function MainMenu.close(state)
  state.current_option = nil
  state.page = nil
end

function MainMenu.update(dt, state)
  MovingSky.update(dt)
  cycle = (cycle + dt / CYCLE_SECONDS) % 1

  local opts = current_options(state)

  local confirmed
  state.current_option, confirmed = OptionList.update(opts, state.current_option)

  -- BTN2 backs out of a submenu rather than doing nothing at the top level
  if state.page and input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    go_to_page(state, nil)
    return
  end

  if confirmed then
    local opt = opts[state.current_option]
    if opt == OPTION.PLAY then
      Scene.switch_to(state, Scene.MOON_LEGS[math.random(#Scene.MOON_LEGS)])
    elseif opt == OPTION.PROTOTYPES then
      go_to_page(state, OPTION.PROTOTYPES)
    elseif opt == OPTION.BACK then
      go_to_page(state, nil)
    elseif sketch_scenes[opt] then
      Scene.switch_to(state, sketch_scenes[opt])
    elseif opt == OPTION.LEADERBOARD then
      Scene.switch_to(state, Scene.LEADERBOARD)
    elseif opt == OPTION.CREDITS then
      Scene.switch_to(state, Scene.CREDITS)
    elseif opt == OPTION.QUIT then
      neko.quit()
    else
      error("Unrecognized main menu option: " .. opt)
    end
  end
end

function MainMenu.draw(state)
  MovingSky.draw()
  moon:update(sun_phase())
  moon:draw(MOON.x, MOON.y)
  draw_title()
  draw_instructions()
  draw_menu(state)
  draw_version()
end

return MainMenu
