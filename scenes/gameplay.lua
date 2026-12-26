local SpawnEffect      = require("vfx.spawn_effect")
local MenuItems        = require("ui.menu_items")
local Waves            = require("waves")

local Gameplay         = {}

local BACKGROUND_COLOR = Colors.NIGHT
local PERIOD           = 2.5
local ALPHA_MIN        = 0.4
local ALPHA_MAX        = 0.9

local function is_lost(state)
  return state.player.dead or state.tsuki.dead
end

local function draw_palette()
  local x = neko.GAME_W - 15
  local y = 5
  local size = 8
  local pad = 2
  for name, i in pairs(Colors) do
    local new_y = y + i * (size + pad)
    local color = Colors[name]
    if name == "NIGHT" then
      gfx.rect_fill(x - 41, new_y - 1, 50, 10, Colors.WHITE, 0.3)
    end
    gfx.text(name, x - 40, new_y - size / 4, color)
    gfx.rect_fill(x, new_y, size, size, color)
  end
end

local function draw_debug(state)
  if not state.show_debug then return end
  gfx.text("DEBUG", 8, 8, DEBUG_COLOR)

  local lines = {
    "hp:" .. state.player.health,
    "tsuki:" .. state.tsuki.integrity,
  }

  for _, line in ipairs(Waves.debug_lines(state)) do
    table.insert(lines, line)
  end

  for i, line in ipairs(lines) do
    gfx.text(line, 8, 8 + i * 16, DEBUG_COLOR)
  end

  draw_palette()
end

local function draw_tsuki_integrity(tsuki)
  if not tsuki then return end

  local hp = tsuki.integrity
  local max_hp = tsuki.max_integrity
  local ratio = hp / max_hp
  local width = 160
  local height = 10
  local x = (ARENA_W - 160) / 2
  local y = ARENA_H - 20

  gfx.rect_fill(x, y, width * ratio, height, Colors.WHITE)
  gfx.rect(x - 2, y - 2, width + 4, height + 4, Colors.WHITE, 1)
end

local function draw_score(score)
  local x = 16
  local y = neko.GAME_H - 32
  gfx.text_ex("Score: " .. score, x, y, 2, 0, Colors.WHITE, 1, 0)
end

local function draw_elapsed_time(elapsed)
  local text = string.format("Time: %.0f", elapsed)
  local x = neko.GAME_W - 16 - 120
  local y = neko.GAME_H - 32
  gfx.text_ex(text, x, y, 2, 0, Colors.WHITE, 1, 0)
end

local function draw_ui(state)
  draw_tsuki_integrity(state.tsuki)
  draw_score(state.score)
  draw_elapsed_time(state.play_time)
end

local function draw_arena_edges()
  local phase      = (neko.elapsed % PERIOD) / PERIOD
  local wave       = 0.5 - 0.5 * math.cos(phase * 2 * math.pi)
  local base_alpha = ALPHA_MIN + (ALPHA_MAX - ALPHA_MIN) * wave
  local cyan_alpha = (wave ^ 4) * 0.9

  local v_margin   = 3
  local h_margin   = 3
  local function edge(x1, y1, x2, y2)
    gfx.line(x1, y1, x2, y2, Colors.BLUE, base_alpha)
    if cyan_alpha > 0 then
      gfx.line(x1, y1, x2, y2, Colors.CYAN, cyan_alpha)
    end
  end

  edge(h_margin, v_margin, neko.GAME_W - h_margin, v_margin)                                   -- top
  edge(h_margin - 1, neko.GAME_H - v_margin, neko.GAME_W - h_margin, neko.GAME_H - v_margin) -- bottom
  edge(h_margin, v_margin, h_margin, neko.GAME_H - v_margin)                                   -- left
  edge(neko.GAME_W - h_margin, v_margin, neko.GAME_W - h_margin, neko.GAME_H - v_margin)     -- right
end

function Gameplay.init(state)
  MenuItems.back_to_main_menu(state)
  state.stars = Starfield.init()
  state.particles = {}
  state.entities = {}
  state.enemies = {}
  state.smears = {}
  state.tsuki = Tsuki.spawn()

  local px = 64
  local py = neko.GAME_H / 2
  local p = Player.spawn(px - Player.SIZE / 2, py - Player.SIZE / 2)
  state.player = p
  p.spawn_fx = SpawnEffect.start(px, py)

  table.insert(state.entities, p)

  Music.play(Music.GAMEPLAY)
  state.score = 0
  state.play_time = 0
end

function Gameplay.close(state)
  state.player = nil
  state.tsuki = nil
  state.entities = {}
  state.enemies = {}
  state.particles = {}
  state.wave = nil
  state.survival_time = state.play_time
  state.smears = {}
end

function Gameplay.fixed_update(FIXED_DT, state)
  local ents = state.entities
  local enms = state.enemies
  Entity.reset_force(ents)
  Tsuki.update(state.tsuki, ents)
  Smear.update(FIXED_DT, state.smears)
  Player.update(FIXED_DT, state.player, enms, state.tsuki)
  Entity.integrate(FIXED_DT, ents)
  Enemy.update(FIXED_DT, enms)
  Tsuki.settle_penetrators(state.tsuki, ents, state.smears)
  Collision.resolve(state)
  Bump.drain(state.bumps)
end

function Gameplay.update(dt, state)
  state.play_time = state.play_time + (dt)
  Waves.update(dt, state)
  local ents = state.entities
  local enms = state.enemies
  local fx = state.player.spawn_fx
  SpawnEffect.update(dt, fx)
  if fx then
    if fx.open and not state.player.spawned then
      Player.materialize(state.player)
    end
    if fx.done then
      Waves.init(state)
      state.player.spawn_fx = nil
    end
  end
  ParticleManager.update(dt)
  Entity.reap(ents)
  Entity.reap(enms)

  if is_lost(state) then
    Scene.switch_to(state, Scene.GAME_OVER)
    return
  end

  if Dev.debug_keys then
    if input.key_pressed(input.KEY_F2) then
      Scene.switch_to(state, Scene.GAMEPLAY)
    end
    if input.key_pressed(input.KEY_F1) then
      state.show_debug = not state.show_debug
    end
  end
end

function Gameplay.draw(state)
  gfx.clear(BACKGROUND_COLOR)
  draw_arena_edges()
  Starfield.draw(state.stars)
  ParticleManager.draw()
  Tsuki.draw(state.tsuki)
  Smear.draw(state.smears)
  SpawnEffect.draw(state.player.spawn_fx)
  if state.player.spawned then Player.draw(state.player, state.tsuki) end
  Enemy.draw(state.enemies)
  Waves.draw(state.wave)
  draw_ui(state)
  draw_debug(state)
end

return Gameplay
