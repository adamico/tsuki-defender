local Descriptors = require("sim.descriptors")
local Moon = require("sim.moon")
local draw_moon = require("moon.draw_moon")

local BACKGROUND_COLOR = Colors.NAVY
local TEXT_COLOR = Colors.WHITE
local TITLE_COLOR = Colors.YELLOW
local SHADOW_COLOR = Colors.NIGHT

-- The leg's Moon, with the sun on the other side: the options stand on its left, and can't be
-- read on the lit one.
local sun = Descriptors.MOON.tsuki
local tsuki = { radius = sun.radius, integrity = sun.integrity, band = sun.band, phase = sun.phase, bearing = 0 }
local backdrop = Moon.new(tsuki, Descriptors.MOON.arena)

local MainMenu = {}

local OPTION = {
  PLAY = "Play",
  CREDITS = "Credits",
  PROTOTYPES = "Prototypes",
  BACK = "Back",
  QUIT = "Quit",
}

local options = {
  OPTION.PLAY,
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
  gfx.text_ex(text,
    neko.GAME_W / 4, neko.GAME_H - UI.padding * 5,
    1, 0, TEXT_COLOR, 1, 0)
end

local draw_menu = function(state)
  local scale = 2
  local start_x = neko.GAME_W / 4
  local start_y = neko.GAME_H / 4
  local pad = 16

  -- name the page you are on, or a submenu just silently swaps the words under the title
  if state.page then
    gfx.text_ex(state.page, start_x, start_y, 1, 0, Colors.SILVER, 1, 0)
  end

  for i, opt in ipairs(current_options(state)) do
    local y = start_y + i * pad * scale
    local text_color = Colors.SILVER
    if i == state.current_option then
      text_color = TITLE_COLOR
      gfx.circ_fill(
        start_x - pad + math.cos(neko.elapsed * 8),
        y + pad - 3, 3 * scale,
        text_color)
      gfx.text_ex(opt, start_x + 2, y + 2, scale, 0, Colors.NIGHT, 1, 0)
    end
    gfx.text_ex(opt, start_x, y, scale, 0, text_color, 1, 0)
  end
end

local draw_version = function()
  local ver = Metadata.version
  local ver_w, ver_h = neko.measure_text(ver)
  gfx.text(ver, neko.GAME_W - ver_w - UI.padding,
    neko.GAME_H - ver_h - UI.padding, TEXT_COLOR)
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
  Music.play(Music.MAIN_MENU)
end

function MainMenu.close(state)
  state.current_option = nil
  state.page = nil
end

function MainMenu.update(_dt, state)
  local opts = current_options(state)

  if input.pressed(input.UP) then
    state.current_option = state.current_option - (1)
    if state.current_option < 1 then
      state.current_option = #opts
    end
    Sfx.play(Sfx.NAVIGATE)
  end
  if input.pressed(input.DOWN) then
    state.current_option = state.current_option + (1)
    if state.current_option > #opts then
      state.current_option = 1
    end
    Sfx.play(Sfx.NAVIGATE)
  end

  -- BTN2 backs out of a submenu rather than doing nothing at the top level
  if state.page and input.pressed(input.BTN2) then
    Sfx.play(Sfx.CANCEL)
    go_to_page(state, nil)
    return
  end

  if input.mouse_pressed(input.MOUSE_LEFT) or input.pressed(input.BTN1) then
    local opt = opts[state.current_option]
    if opt == OPTION.PLAY then
      Scene.switch_to(state, Scene.MOON_LEG)
    elseif opt == OPTION.PROTOTYPES then
      go_to_page(state, OPTION.PROTOTYPES)
    elseif opt == OPTION.BACK then
      go_to_page(state, nil)
    elseif sketch_scenes[opt] then
      Scene.switch_to(state, sketch_scenes[opt])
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
  gfx.clear(BACKGROUND_COLOR)
  draw_moon(backdrop)
  draw_title()
  draw_instructions()
  draw_menu(state)
  draw_version()
end

return MainMenu
