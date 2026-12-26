local SpawnEffect = {}

local OPENING_PHASE = 0.5
local HOLD_PHASE = 0.05
local CLOSING_PHASE = 0.2
local DURATION = CLOSING_PHASE + HOLD_PHASE + OPENING_PHASE
local SIZE = 64
local TRI_COLOR = Colors.NIGHT
local RIM_COLOR = Colors.WHITE
local VOID_COLOR = Colors.NIGHT
local VOID_ALPHA = 0.85

function SpawnEffect.start(x, y)
  local effect = {
    x = x,
    y = y,
    timer = 0,
    phase = 0,
    open = false,
    done = false,
  }

  effect.size = SIZE

  return effect
end

function SpawnEffect.update(dt, fx)
  if not fx or fx.done then return end

  fx.timer = fx.timer + (dt)

  if not fx.open and fx.timer >= OPENING_PHASE then
    fx.open = true
  end

  if fx.timer < OPENING_PHASE then
    fx.phase = fx.timer / OPENING_PHASE
  elseif fx.timer < OPENING_PHASE + HOLD_PHASE then
    fx.phase = 1
  elseif fx.timer < DURATION then
    fx.phase = 1 - (fx.timer - OPENING_PHASE - HOLD_PHASE) / CLOSING_PHASE
  else
    fx.phase = 0
    fx.done = true
  end
end

function SpawnEffect.draw(fx)
  if not fx or fx.done then return end

  local phase = fx.phase
  local size = fx.size
  local rc = RIM_COLOR
  local rim_a = phase

  local c = { x = fx.x, y = fx.y }
  local tl = { x = c.x - size / 2, y = c.y - size / 2 }
  local tr = { x = c.x + size / 2, y = c.y - size / 2 }
  local bl = { x = c.x - size / 2, y = c.y + size / 2 }
  local br = { x = c.x + size / 2, y = c.y + size / 2 }

  local ttri = { x1 = tl.x, y1 = tl.y, x2 = tr.x, y2 = tr.y, x3 = c.x, y3 = c.y - phase * size / 2 }
  local ltri = { x1 = tl.x, y1 = tl.y, x2 = tl.x, y2 = bl.y, x3 = c.x - phase * size / 2, y3 = c.y }
  local rtri = { x1 = tr.x, y1 = tr.y, x2 = tr.x, y2 = br.y, x3 = c.x + phase * size / 2, y3 = c.y }
  local btri = { x1 = bl.x, y1 = bl.y, x2 = br.x, y2 = br.y, x3 = c.x, y3 = c.y + phase * size / 2 }

  gfx.line(ttri.x1, ttri.y1, ttri.x3, ttri.y3, rc, rim_a)
  gfx.line(ttri.x2, ttri.y2, ttri.x3, ttri.y3, rc, rim_a)

  gfx.line(ltri.x1, ltri.y1, ltri.x3, ltri.y3, rc, rim_a)
  gfx.line(ltri.x2, ltri.y2, ltri.x3, ltri.y3, rc, rim_a)

  gfx.line(rtri.x1, rtri.y1, rtri.x3, rtri.y3, rc, rim_a)
  gfx.line(rtri.x2, rtri.y2, rtri.x3, rtri.y3, rc, rim_a)

  gfx.line(btri.x1, btri.y1, btri.x3, btri.y3, rc, rim_a)
  gfx.line(btri.x2, btri.y2, btri.x3, btri.y3, rc, rim_a)
end

return SpawnEffect
