local Config = neko.read_json("waves.json")
local Archetypes = neko.read_json("enemies/archetypes.json")
local Glyphs = require("entities.glyphs")

local RUNNING = "running"
local BREATHER = "breather"
local WON = "won"

local ANNOUNCE_TIME = 2
local SOLVE_MARGIN = 0.95

local Waves = {}

local function probe(cfg, b, speed)
  local mass = cfg.size_P ^ 2 * cfg.density
  local size = cfg.size_P * Player.SIZE
  local cx, cy = ARENA_W / 2, ARENA_H / 2
  local contact = Tsuki.RADIUS + size / 2
  local x, y = cx - Tsuki.GRAV_REACH, cy + b
  local vx, vy = speed, 0

  for _ = 1, 4000 do
    local rx, ry = cx - x, cy - y
    local d = math.sqrt((rx * rx) + (ry * ry))
    if d <= contact then
      local vn = ((vx * rx) + (vy * ry)) / d

      return true, 0.5 * mass * vn * vn > Collision.IMPACT_THRESHOLD
    end
  end

  return false, false
end

local function solve_b_max(cfg)
  local mass = cfg.size_P ^ 2 * cfg.density
  local vburst = math.sqrt(2 * Collision.IMPACT_THRESHOLD / mass)
  local fast = cfg.entry_k[2] > 1
  local speed = (fast and cfg.entry_k[2] or cfg.entry_k[3]) * vburst
  local ok = function(b)
    local hit, bursts = probe(cfg, b, speed)
    return hit
  end

  if ok(Tsuki.RADIUS) then return Tsuki.RADIUS * SOLVE_MARGIN end

  local lo, hi = 0, Tsuki.RADIUS
  for _ = 1, 24 do
    local mid = (lo + hi) / 2
    if ok(mid) then lo = mid else hi = mid end
  end

  return lo * SOLVE_MARGIN
end

Waves.B_MAX = {}
for name, cfg in pairs(Archetypes.data) do
  Waves.B_MAX[name] = solve_b_max(cfg)
end

local function roll(b)
  return b[1] + math.random() * (b[3] - b[1])
end

local function build_queue(roster)
  local queue = {}
  for type, count in pairs(roster) do
    for i = 1, count do
      table.insert(queue, type)
    end
  end

  for i = #queue, 2, -1 do
    local j = math.random(i)
    queue[i], queue[j] = queue[j], queue[i]
  end

  return queue
end

local function pick_aim_point(t, lit_bias)
  local sun_ang = math.atan(Tsuki.SUN_DIR.y, Tsuki.SUN_DIR.x)
  local lit = math.random() < lit_bias
  local half = lit and 0 or math.pi -- lit arc vs dark arc
  local ang = sun_ang + half + (math.random() - 0.5) * math.pi
  local R = t.w / 2
  return { x = t.cx + math.cos(ang) * R, y = t.cy + math.sin(ang) * R },
      ang -- ang = surface normal angle
end

local function knob(wave_index, property)
  local wave = Config.waves[wave_index]
  return wave and wave[property] or Config.defaults[property]
end

local function calc_entry_distance(dirx, diry, x, y, size)
  local tx = dirx > 0 and x / dirx
      or dirx < 0 and (ARENA_W - size - x) / -dirx
      or math.huge
  local ty = diry > 0 and y / diry
      or diry < 0 and (ARENA_H - size - y) / -diry
      or math.huge
  return math.min(tx, ty)
end

local function push_telegraph(wave, tsuki)
  local name = table.remove(wave.queue)
  local cfg = Archetypes.data[name]
  local size = cfg.size_P * Player.SIZE

  local _, aim_ang = pick_aim_point(tsuki, knob(wave.idx, "lit_bias"))
  local approach_ang = aim_ang + math.pi
  local aim_dir = { x = math.cos(approach_ang), y = math.sin(approach_ang) }

  local b = math.random() * Waves.B_MAX[name]
  if math.random() < 0.5 then b = -b end

  local perp = { x = -aim_dir.y, y = aim_dir.x }

  local tx = tsuki.cx + perp.x * b
  local ty = tsuki.cy + perp.y * b
  local entry_dist = calc_entry_distance(aim_dir.x, aim_dir.y, tx, ty, size)
  local entry_pos = {
    x = tx - aim_dir.x * entry_dist,
    y = ty - aim_dir.y * entry_dist,
  }

  local telegraph_lead_time = knob(wave.idx, "telegraph_lead_time")
  table.insert(wave.telegraphs, {
    cfg = cfg,
    entry_pos = entry_pos,
    aim_dir = aim_dir,
    time = telegraph_lead_time,
    blink = false,
  })
end

local function load_wave(idx)
  local first_wave = idx == 1
  Sfx.play(Sfx.WAVE_START)
  return {
    idx = idx,
    phase = RUNNING,
    queue = build_queue(Config.waves[idx].roster),
    telegraphs = {},
    spawn_timer = first_wave and Config.defaults.initial_delay or roll(knob(idx, "spawn_interval")),
    breather_timer = 0,
    announce_timer = ANNOUNCE_TIME,
  }
end

local function field_empty(enemies)
  for _, e in ipairs(enemies) do
    if e.active then return false end
  end

  return true
end

local function play_telegraph_sfx(name)
  local key = Sfx[string.upper(name) .. "_TELEGRAPH"].name
  local pitch = Sfx[string.upper(name) .. "_TELEGRAPH"].pitch

  Sfx.play(key, 1.0, pitch)
end

local function tick_telegraphs(dt, w, state)
  for i = #w.telegraphs, 1, -1 do
    local tg = w.telegraphs[i]
    local name = tg.cfg.name
    tg.time = tg.time - dt
    if tg.time <= 0 then
      Enemy.spawn(tg.entry_pos.x, tg.entry_pos.y, tg.cfg, tg.aim_dir, state)
      play_telegraph_sfx(name)
      table.remove(w.telegraphs, i)
    end
  end
end

local function update_running(dt, w, state)
  if #w.queue > 0 then
    w.spawn_timer = w.spawn_timer - dt
  end

  if w.spawn_timer <= 0 then
    push_telegraph(w, state.tsuki)
    w.spawn_timer = roll(knob(w.idx, "spawn_interval"))
  end

  tick_telegraphs(dt, w, state)

  if #w.queue == 0
      and #w.telegraphs == 0
      and field_empty(state.enemies) then
    if w.idx == #Config.waves then
      w.phase = WON
      Scene.switch_to(state, Scene.VICTORY)
    else
      w.phase = BREATHER
      w.breather_timer = 0
    end
  end
end

local function update_breather(dt, w, state)
  w.breather_timer = w.breather_timer + dt

  if w.breather_timer >= knob(w.idx, "breather_time") then
    state.wave = load_wave(w.idx + 1)
  end
end

local function draw_announce(w)
  local alpha = w.announce_timer / ANNOUNCE_TIME
  local final_wave = w.idx == #Config.waves
  local text = final_wave and "Final Wave" or "Wave " .. w.idx .. "/" .. #Config.waves
  Scene.center_text(text, 2, 20, 0, 0, Colors.WHITE, alpha)
end

local function marker_pos(pos, radius)
  local x = util.clamp(pos.x, radius, ARENA_W - radius)
  local y = util.clamp(pos.y, radius, ARENA_H - radius)

  return x, y
end

local function draw_telegraphs(w)
  for _, tg in ipairs(w.telegraphs) do
    local cfg = tg.cfg
    if tg.time > 0 then
      tg.blink = util.flash(tg.time, 10)
    end

    if tg.blink then
      local radius = cfg.size_P * 8
      local x, y = marker_pos(tg.entry_pos, radius)
      Enemy.draw_one(x, y, radius,
        Glyphs[cfg.glyph], 0, Colors.WHITE, Colors.NIGHT)
    end
  end
end

function Waves.init(state)
  state.wave = load_wave(1)
end

function Waves.update(dt, state)
  if not state.wave then return end

  local w = state.wave
  w.announce_timer = w.announce_timer - dt

  if w.phase == RUNNING then
    update_running(dt, w, state)
  elseif w.phase == BREATHER then
    update_breather(dt, w, state)
  end
end

function Waves.draw(w)
  if not w then return end

  draw_announce(w)
  draw_telegraphs(w)
end

function Waves.debug_lines(state)
  local w = state.wave
  return {
    "Wave Idx: " .. w.idx,
    "Wave Phase: " .. w.phase,
    "Queue left: " .. #w.queue,
    "Telegraphs: " .. #w.telegraphs,
  }
end

return Waves
