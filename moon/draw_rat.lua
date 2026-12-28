-- The rat, its helmet and its staff, facing where the staff points. Drawn 1:1, on whole pixels.
-- tools/recolour_rat.py makes the images.
local blinked_out = require("moon.blink")
local Sitting = require("moon.sitting")
local VerbLook = require("moon.verb_look")
local Numbers = require("sim.numbers")

local ROWS = { up = 0, left = 1, down = 2, right = 3 } -- also the columns of the other sheets

local CELL = 64
local CELL_Y = Numbers.staff.pose.drawing_y -- the cell's centre, from the hull's
local IDLE_FRAMES, IDLE_SECONDS = 2, 0.5
local THRUST_COLUMN = 2
local SIT_COLUMN = 3 -- the first of the sitting frames

local HELMET_W, HELMET_H = 26, 30
-- The helmet's centre, from the cell's. The head isn't in the same place in the two poses.
local HEADS = {
  idle = { up = { 0, -5 }, left = { -1, -3 }, down = { 0, -3 }, right = { 1, -3 } },
  thrust = { up = { 2, -4 }, left = { -3, -3 }, down = { 0, -2 }, right = { 3, -3 } },
}
-- The same for each sitting frame.
local SIT_HEADS = {
  { up = { 0, 4 }, left = { -1, 5 }, down = { 0, -1 }, right = { 1, 6 } },
  { up = { -1, 3 }, left = { -1, 5 }, down = { 0, 4 }, right = { 1, 6 } },
  { up = { 0, -6 }, left = { -4, -3 }, down = { 0, -5 }, right = { 4, -3 } },
}

local STAFF_W, STAFF_H = 11, 35
local NOTCH_DOWN = 5 -- the notch, from the image's centre
local LEANS = { up = 0, left = math.rad(-5), down = 0, right = math.rad(5) } -- while idle
local BEHIND = { idle = { up = true, left = true }, thrust = { up = true } }

local function whole(n)
  return math.floor(n + 0.5)
end

-- x, y is the hull's centre.
local function draw_body(x, y, facing, column)
  gfx.img_sspr("rat", column * CELL, ROWS[facing] * CELL, CELL, CELL,
    x - CELL / 2, y + CELL_Y - CELL / 2)
end

-- `head` is where it goes, from the cell's centre.
local function draw_helmet(x, y, facing, head)
  gfx.img_sspr("rat_helmet", ROWS[facing] * HELMET_W, 0, HELMET_W, HELMET_H,
    x + head[1] - HELMET_W / 2, y + CELL_Y + head[2] - HELMET_H / 2)
end

-- Upright while idle, and along the aim while thrusting. The engine turns an image about its
-- centre, so the centre is placed to leave the notch where the staff is held.
local function draw_staff(staff, x, y)
  local rotation = LEANS[staff.facing]
  if staff:thrusting() then rotation = math.atan(staff.dir.y, staff.dir.x) + math.pi / 2 end

  local notch_x, notch_y = staff:notch(x, y)
  local left = notch_x + math.sin(rotation) * NOTCH_DOWN - STAFF_W / 2
  local top = notch_y - math.cos(rotation) * NOTCH_DOWN - STAFF_H / 2
  local function draw(image, tint)
    gfx.img_sspr_ex(image, ROWS[staff.facing] * STAFF_W, 0, STAFF_W, STAFF_H,
      left, top, STAFF_W, STAFF_H, false, false, rotation, tint, 1)
  end

  local look = VerbLook.of(staff.verb)
  draw("rat_staff", gfx.COLOR_TRUE_WHITE)
  draw("rat_crystal", look and look.ramp[2] or gfx.COLOR_TRUE_WHITE) -- lit by the verb in use
end

return function(leg)
  if blinked_out(leg.pilot) then return end

  local staff = leg.staff
  local x, y = whole(leg.pilot.x), whole(leg.pilot.y)
  local pose = staff:thrusting() and "thrust" or "idle"
  local facing = staff.facing
  local behind = BEHIND[pose][facing]
  local sitting, lift = Sitting.frame(leg.pilot, facing)

  if behind then draw_staff(staff, x, y) end
  if sitting and (leg.pilot.perch or pose == "idle") then
    draw_body(x, y - lift, facing, SIT_COLUMN + sitting)
    draw_helmet(x, y - lift, facing, SIT_HEADS[sitting + 1][facing])
  elseif pose == "thrust" then
    draw_body(x, y, facing, THRUST_COLUMN)
    draw_helmet(x, y, facing, HEADS.thrust[facing])
  else
    local frame = math.floor(neko.elapsed / IDLE_SECONDS) % IDLE_FRAMES
    draw_body(x, y, facing, frame)
    draw_helmet(x, y - frame, facing, HEADS.idle[facing]) -- the second frame has its head 1 px up
  end
  if not behind then draw_staff(staff, x, y) end
end
