-- The mouse's cursor: a place in the arena, and the aim it asks for. The rat pushes it along when it
-- flies up to it, because flying through it would turn the aim round (issue 91). So it isn't always
-- where the engine has the mouse. Makes no engine calls.
local Numbers = require("sim.numbers")
local Physics = require("sim.physics")

local DEAD_CIRCLE = Numbers.staff.dead_circle
local GAP = Numbers.staff.cursor_gap

local function clamp(n, low, high)
  return math.max(low, math.min(high, n))
end

local Cursor = {}
Cursor.__index = Cursor

function Cursor.new(arena)
  return setmetatable({ right = arena.w - 1, bottom = arena.h - 1 }, Cursor) -- the mouse's last px
end

-- Remembers that the mouse, where it is now, stands for the cursor's place.
local function pair(self)
  self.pair_x = { mouse = self.mouse_x, at = self.x }
  self.pair_y = { mouse = self.mouse_y, at = self.y }
end

-- The cursor's place on one axis, for a mouse at `mouse`. It goes as far as the mouse has gone since
-- the two were paired, so a mouse that comes back brings the cursor back. The engine stops the mouse at
-- the sides of the view, so to a side that is further from the cursor it goes faster, to get there too.
local function followed(paired, mouse, last)
  if mouse == paired.mouse then return paired.at end
  local side = mouse > paired.mouse and last or 0
  local gain = math.max(1, (side - paired.at) / (side - paired.mouse))
  local at = paired.at + (mouse - paired.mouse) * gain
  local inside = clamp(at, 0, last)
  if at ~= inside then paired.mouse, paired.at = mouse, inside end -- so it comes straight back
  return inside
end

-- Moves the cursor along with a rat that flew from where it last aimed to x, y, just far enough to
-- keep the gap. A cursor that the mouse put closer than that keeps the distance it had, and one that
-- is on the rat goes where the rat goes.
local function shove(self, x, y)
  local moved_x, moved_y = x - self.from_x, y - self.from_y
  local dx, dy = self.x - x, self.y - y
  local had = Physics.length(self.x - self.from_x, self.y - self.from_y)
  local share = 1 -- of the rat's movement
  if had > DEAD_CIRCLE then
    local short = dx * dx + dy * dy - math.min(GAP, had) ^ 2
    if short >= 0 then return end
    -- What brings it back to that distance. Pushed the way the rat flies, and not straight away from
    -- it, the cursor doesn't slide round the rat.
    local a, b = moved_x ^ 2 + moved_y ^ 2, dx * moved_x + dy * moved_y
    if a == 0 then return end
    share = (math.sqrt(b * b - a * short) - b) / a
  end
  self.x = clamp(self.x + moved_x * share, 0, self.right)
  self.y = clamp(self.y + moved_y * share, 0, self.bottom)
  pair(self)
end

-- Call it once a step: the mouse is at mouse_x, mouse_y, and the rat's heading is measured from x, y.
function Cursor:move(mouse_x, mouse_y, x, y)
  mouse_x, mouse_y = clamp(mouse_x, 0, self.right), clamp(mouse_y, 0, self.bottom) -- it can be over the bars
  if self.x then
    shove(self, x, y)
    self.x = followed(self.pair_x, mouse_x, self.right)
    self.y = followed(self.pair_y, mouse_y, self.bottom)
    self.mouse_x, self.mouse_y = mouse_x, mouse_y
  else
    self.x, self.y, self.mouse_x, self.mouse_y = mouse_x, mouse_y, mouse_x, mouse_y
    pair(self)
  end
  self.from_x, self.from_y = x, y
end

-- The aim of a rat whose heading is measured from x, y. The staff sees no further than the cursor. Too
-- close to where the staff is held, the cursor only shortens that, and names no heading.
function Cursor:aim(x, y)
  local aim = { at = { x = self.x, y = self.y } }
  local dx, dy = self.x - x, self.y - y
  local d = Physics.length(dx, dy)
  if d > DEAD_CIRCLE then aim.dir = { x = dx / d, y = dy / d } end
  return aim
end

return Cursor
