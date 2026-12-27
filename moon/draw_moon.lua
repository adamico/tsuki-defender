-- The Moon: a rim that shows what a body meets there, around a dithered face that is only a look,
-- with its scars bitten out of it. Each row is one dark run with the other colours over it, which
-- halves the calls the dither needs.
local Bites = require("moon.bites")
local Runs = require("moon.runs")

local RIM = 12
local OUTLINE = 2 -- how thick the line along a bite is
local COLORS = { lit = Colors.YELLOW, dark = Colors.SHADOW, neutral = Colors.GRAY }
local CUT_COLOR = Colors.ORANGE

-- From a pixel to those whose being bitten out puts it on that line. The same the other way round.
local AROUND = {}
for i = 1, OUTLINE do
  for _, way in ipairs({ { -i, 0 }, { i, 0 }, { 0, -i }, { 0, i } }) do AROUND[#AROUND + 1] = way end
end

local BAYER = {
  { 0,  8,  2,  10 },
  { 12, 4,  14, 6 },
  { 3,  11, 1,  9 },
  { 15, 7,  13, 5 },
}

-- How the sun lights the face, as a function of a place on it: the terminator is dithered, and as
-- wide as the band. No sun, no light.
local function face_light(sun)
  if not sun then return function() return 0 end end

  local x = math.cos(sun.bearing) * math.cos(sun.phase)
  local y = math.sin(sun.bearing) * math.cos(sun.phase)
  local z = math.sin(sun.phase)
  return function(dx, dy, dz)
    return (dx * x + dy * y + dz * z + sun.band) / (2 * sun.band)
  end
end

-- The colours of a whole Moon, by row and column from its centre.
local function color_whole(moon)
  local light = face_light(moon.sun)
  local radius, edge = moon.radius, math.ceil(moon.radius)

  local function color_at(px, py)
    local dx, dy = px + 0.5, py + 0.5
    local d = math.sqrt(dx * dx + dy * dy)
    if d > radius then return nil end
    if d >= radius - RIM then return COLORS[moon:surface_toward(dx, dy)] end
    local threshold = (BAYER[py % 4 + 1][px % 4 + 1] + 0.5) / 16
    local lit = light(dx, dy, math.sqrt(radius * radius - d * d)) > threshold
    return lit and COLORS.lit or COLORS.dark
  end

  local rows = {}
  for py = -edge, edge - 1 do
    rows[py] = {}
    for px = -edge, edge - 1 do rows[py][px] = color_at(px, py) end
  end
  return rows
end

local Drawing = {}
Drawing.__index = Drawing

function Drawing.new(moon)
  local whole = color_whole(moon)
  local self = setmetatable({
    moon = moon,
    edge = math.ceil(moon.radius),
    whole = whole,
    colors = {}, -- what shows now, bites included
    bites = Bites.new(moon),
    runs = {}, -- by row
  }, Drawing)
  for py, row in pairs(whole) do
    self.colors[py] = {}
    for px, color in pairs(row) do self.colors[py][px] = color end
    self:build_row(py)
  end
  return self
end

function Drawing:build_row(py)
  local runs, edge, colors = {}, self.edge, self.colors[py]
  Runs.add_row(runs, py, -edge, edge - 1, function(px) return colors[px] and COLORS.dark end)
  Runs.add_row(runs, py, -edge, edge - 1, function(px)
    return colors[px] ~= COLORS.dark and colors[px]
  end)
  self.runs[py] = runs
end

function Drawing:color_at(px, py)
  local bites = self.bites
  if bites:has(px, py) then return nil end
  for _, way in ipairs(AROUND) do
    if bites:has(px + way[1], py + way[2]) then return CUT_COLOR end
  end
  return self.whole[py][px]
end

-- Draws anew what the bites have changed, and the line along them.
function Drawing:update()
  local stale_rows = {}
  local function repaint(px, py)
    if self.whole[py] and self.whole[py][px] then
      self.colors[py][px] = self:color_at(px, py)
      stale_rows[py] = true
    end
  end
  for _, pixel in ipairs(self.bites:update()) do
    repaint(pixel.x, pixel.y)
    for _, way in ipairs(AROUND) do repaint(pixel.x + way[1], pixel.y + way[2]) end
  end
  for py in pairs(stale_rows) do self:build_row(py) end
end

local drawing

return function(moon)
  if not drawing or drawing.moon ~= moon then drawing = Drawing.new(moon) end
  drawing:update()
  for _, runs in pairs(drawing.runs) do
    for _, run in ipairs(runs) do
      gfx.rect_fill(moon.x + run.x, moon.y + run.y, run.length, 1, run.look)
    end
  end
end
