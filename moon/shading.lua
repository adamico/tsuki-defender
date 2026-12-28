-- Which pixels of a Moon the sun lights, as it goes round it. Each pixel turns lit at one place on that
-- circle and dark at another. Both are worked out once, so moving the sun only visits the pixels it
-- passes: working out the whole Moon again takes several frames.
local STEPS = 3600 -- in the sun's whole circle
local CIRCLE = 2 * math.pi

local BAYER = {
  { 0,  8,  2,  10 },
  { 12, 4,  14, 6 },
  { 3,  11, 1,  9 },
  { 15, 7,  13, 5 },
}

local Shading = {}
Shading.__index = Shading

local function step_at(angle)
  return math.floor(angle / CIRCLE * STEPS + 0.5) % STEPS
end

-- How much light a pixel needs to be lit, from -1 to 1. This is what dithers the shadow's edge.
local function light_needed(px, py)
  return 2 * (BAYER[py % 4 + 1][px % 4 + 1] + 0.5) / 16 - 1
end

local function add(lists, step, pixel)
  lists[step] = lists[step] or {}
  table.insert(lists[step], pixel)
end

-- Starts with the sun at 0. `band` is how wide the shadow's edge is, in pixels.
function Shading.new(radius, band, bearing)
  local self = setmetatable({
    step = 0,
    rising = {},  -- by step of the circle, the pixels that turn lit there
    falling = {}, -- and those that turn dark
    lit = {},     -- by row and column from the centre: true, false, or nil outside the Moon
  }, Shading)

  local sun_x, sun_y = math.cos(bearing) / radius, math.sin(bearing) / radius
  local edge = math.ceil(radius)
  for py = -edge, edge - 1 do
    self.lit[py] = {}
    for px = -edge, edge - 1 do
      local dx, dy = px + 0.5, py + 0.5
      local up = 1 - (dx * dx + dy * dy) / (radius * radius)
      if up >= 0 then
        self.lit[py][px] = self:place(px, py, dx * sun_x + dy * sun_y, math.sqrt(up), band / radius)
      end
    end
  end
  return self
end

-- Notes where the sun lights a pixel, and returns whether it does at 0. `toward` is how far the pixel is
-- toward the sun's bearing, and `up` how far toward the viewer, on a Moon of radius 1.
function Shading:place(px, py, toward, up, band)
  local needed, most = band * light_needed(px, py), math.sqrt(toward * toward + up * up)
  if needed <= -most then return true end -- always lit
  if needed >= most then return false end

  local middle, reach = math.atan(up, toward), math.acos(needed / most)
  local rise, fall = step_at(middle - reach), step_at(middle + reach)
  local pixel = { x = px, y = py }
  add(self.rising, rise, pixel)
  add(self.falling, fall, pixel)
  return fall > 0 and (rise == 0 or rise > fall)
end

function Shading:turn(pixels, lit, paint)
  for _, pixel in ipairs(pixels or {}) do
    self.lit[pixel.y][pixel.x] = lit
    paint(pixel.x, pixel.y)
  end
end

-- Moves the sun to `phase`, the shorter way round: at 0 it is level with the Moon at its bearing, and a
-- quarter of the circle on it is behind the viewer, which makes a full Moon. Calls `paint(x, y)` for each
-- pixel that this changes.
function Shading:move_sun(phase, paint)
  local target = step_at(phase)
  local forward = (target - self.step) % STEPS <= STEPS / 2
  while self.step ~= target do
    if forward then
      self.step = (self.step + 1) % STEPS
      self:turn(self.rising[self.step], true, paint)
      self:turn(self.falling[self.step], false, paint)
    else
      self:turn(self.falling[self.step], true, paint)
      self:turn(self.rising[self.step], false, paint)
      self.step = (self.step - 1) % STEPS
    end
  end
end

return Shading
