-- Turns the player's devices into the intent the journey is stepped with.
--
-- Reads what is held, never what was just pressed: a frame can hold no step, or several.
local Numbers = require("sim.numbers")

local Controls = {}

local DEAD_CIRCLE = Numbers.staff.dead_circle
local STICK_TURN_RATE = Numbers.staff.stick_turn_rate

local ACTIONS = {
  input.LEFT, input.RIGHT, input.UP, input.DOWN,
  input.BTN1, input.BTN2, input.BTN3, input.BTN4,
  input.L1, input.L2, input.R1, input.R2, input.SELECT,
}
local MOUSE_BUTTONS = { input.MOUSE_LEFT, input.MOUSE_RIGHT, input.MOUSE_MIDDLE }
local MOUSE_NUDGE = 2 -- px the mouse can be knocked without taking over from the pad

local on_pad = false
local on_stick = true      -- on the pad, whether the stick moved the ship last, or the d-pad
local source             -- the engine's last source, when last read
local mouse_x, mouse_y   -- where the mouse was when the pad was last in use

local function any(list, held)
  for _, item in ipairs(list) do
    if held(item) then return true end
  end
  return false
end

-- The engine only counts the right stick as use of the pad when asked for that player's own.
local function right_stick()
  for player = 1, 4 do
    if input.last_source(player) == input.SOURCE_GAMEPAD then
      local x, y = input.stick(2, player)
      if x ~= 0 or y ~= 0 then return x, y end
    end
  end
  return 0, 0
end

-- The engine's last source never notices the mouse, so which device was used last is kept here.
local function follow_device()
  local last = input.last_source()
  local held = any(ACTIONS, input.held)
  local x, y = input.mouse()
  local stick_x, stick_y = right_stick()
  if last ~= source then
    on_pad = last == input.SOURCE_GAMEPAD
    source, mouse_x, mouse_y = last, x, y
  end

  if held and last == input.SOURCE_KEYBOARD then
    on_pad = false
  elseif held or stick_x ~= 0 or stick_y ~= 0 then
    on_pad = true
    mouse_x, mouse_y = x, y
  elseif any(MOUSE_BUTTONS, input.mouse_held)
    or math.max(math.abs(x - mouse_x), math.abs(y - mouse_y)) > MOUSE_NUDGE then
    on_pad = false
  end
end

-- Keys and the d-pad: a push, always at full strength.
local function push()
  local x, y = 0, 0
  if input.held(input.LEFT) then x = x - 1 end
  if input.held(input.RIGHT) then x = x + 1 end
  if input.held(input.UP) then y = y - 1 end
  if input.held(input.DOWN) then y = y + 1 end
  return util.vec_normalize({ x = x, y = y })
end

-- The stick names a course, and its length is the speed asked for, so it is passed on as it is.
-- Centred, it asks the ship to stop, but not after the d-pad was used: that leaves the ship drifting,
-- as the keys do. The stick fires the direction actions too, so it has to be read first.
local function pad_move()
  local x, y = 0, 0
  -- After a key was used last, the engine reads the keys as the stick.
  if source == input.SOURCE_GAMEPAD then x, y = input.stick(1) end
  if x ~= 0 or y ~= 0 then
    on_stick = true
    return { x = x, y = y, course = true }
  end

  local pushed = push()
  if pushed.x ~= 0 or pushed.y ~= 0 then on_stick = false end
  return on_stick and { x = 0, y = 0, course = true } or pushed
end

-- Tilted, the stick names a heading the staff turns to. At rest it asks for nothing.
local function stick_aim()
  local x, y = right_stick()
  if x == 0 and y == 0 then return nil end
  return { dir = util.vec_normalize({ x = x, y = y }), turn_rate = STICK_TURN_RATE }
end

-- The cursor is a place, so the staff sees no further than that. Too close to where the staff is
-- held, it only shortens how far the staff sees, and names no heading.
local function mouse_aim(leg)
  local staff = leg.staff
  local x, y = input.mouse()
  x, y = util.clamp(x, 0, leg.arena.w), util.clamp(y, 0, leg.arena.h) -- it can be over the bars
  local origin_x, origin_y = staff.aim_origin(leg.pilot)

  local aim = { at = { x = x, y = y } }
  local dx, dy = x - origin_x, y - origin_y
  if dx * dx + dy * dy > DEAD_CIRCLE ^ 2 then aim.dir = util.vec_normalize({ x = dx, y = dy }) end
  return aim
end

-- Read from the device in use only: on the keyboard, L2 and R2 are number keys.
local function verb()
  local push, pull
  if on_pad then
    push, pull = input.held(input.R2), input.held(input.L2)
  else
    push, pull = input.mouse_held(input.MOUSE_RIGHT), input.mouse_held(input.MOUSE_LEFT)
  end
  return push and "push" or pull and "pull" or "idle"
end

function Controls.intent(leg)
  follow_device()
  if on_pad then return { move = pad_move(), aim = stick_aim(), verb = verb() } end
  return { move = push(), aim = mouse_aim(leg), verb = verb() }
end

return Controls
