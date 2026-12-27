-- The beam, and the rings around the body it is on. Free, it runs as far as the staff sees, in
-- bands that show which way it works. On a body, it ends there and a pulse runs along it. A held
-- body has rings that breathe, and a latched one a single ring that closes in as the job goes on.
local Beam = require("sim.beam")
local VerbLook = require("moon.verb_look")

local DOT = 2
local COLUMNS = 5 -- 1 px apart: the dots overlap, or a slanted beam would have holes
local BAND_FREQUENCY = 0.056
local BAND_SPEED = 16
local PULSE_WIDTH = 42

local RINGS = 5
local RING_GAP = 2
local RING_MOTION = 3 -- how much the gap grows with a breath

local WORK_SPREAD = 22 -- from the hull to the ring of a job just begun
local WORK_THICKNESS = 3
local WORK_BRIGHTNESS = 0.7

local function whole(n)
  return math.floor(n + 0.5)
end

local function draw_rings(body, look, breath)
  local focus = breath * (RINGS - 1)
  local gap = RING_GAP + RING_MOTION * breath
  for i = 0, RINGS - 1 do
    local brightness = util.clamp(1 - math.abs(i - focus), 0, 1)
    gfx.circ(body.x, body.y, body.radius + RING_GAP + i * gap, VerbLook.shade(look, brightness))
  end
end

-- Outside the hull, for the ring inside it shows what the body has eaten. The dark edges keep it
-- readable over the Moon.
local function draw_work(body, look)
  local r = body.radius + WORK_THICKNESS + WORK_SPREAD * (1 - body.work)
  gfx.circ_ex(body.x, body.y, r, WORK_THICKNESS + 2, Colors.NIGHT)
  gfx.circ_ex(body.x, body.y, r, WORK_THICKNESS, VerbLook.shade(look, WORK_BRIGHTNESS))
end

-- Each column stops at the Moon by itself, so the beam's end follows the curve.
local function draw_columns(leg, look, dir, length, brightness_at)
  local staff = leg.staff
  for column = 1, COLUMNS do
    local aside = column - (COLUMNS + 1) / 2
    local x, y = staff.x - dir.y * aside, staff.y + dir.x * aside
    local moon = leg.moon and Beam.moon_distance(x, y, dir, leg.moon) or math.huge
    for along = 2 * DOT, math.min(length, moon), DOT do
      gfx.rect_fill(whole(x + dir.x * along) - DOT / 2, whole(y + dir.y * along) - DOT / 2,
        DOT, DOT, VerbLook.shade(look, brightness_at(along)))
    end
  end
end

return function(leg)
  local staff = leg.staff
  local look = VerbLook.of(staff.verb)
  if not look or leg.pilot.health <= 0 then return end

  local body = staff:grip()
  local dir, length = Beam.line(leg)
  if not body then
    local shift = neko.elapsed * BAND_SPEED * look.flow
    draw_columns(leg, look, dir, length, function(along)
      return (math.sin(along * BAND_FREQUENCY - shift) + 1) / 2
    end)
    return
  end

  local breath = VerbLook.breath()
  local pulse = (1 - breath) * length
  draw_columns(leg, look, dir, length, function(along)
    return util.clamp(1 - math.abs(along - pulse) / PULSE_WIDTH, 0, 1)
  end)
  if staff.held then draw_rings(body, look, breath) else draw_work(body, look) end
end
