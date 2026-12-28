-- What a Moon looks like: lit by a sun that can go all the way round it, with bites out of its edge.
-- It is drawn as runs of one colour, because a call per pixel ate the frame. Each row is one dark run with
-- the others over it, which halves the calls the dither needs.
local Materials = require("moon.materials")
local Shading = require("moon.shading")

local OUTLINE = 2 -- how thick the line along a bite is
local CUT_COLOR = Colors.ORANGE
local UNDERLAY = Colors.SHADOW -- the colour of the run that lies under each row

-- From a pixel to those whose being bitten out puts it on that line. The same the other way round.
local AROUND = {}
for i = 1, OUTLINE do
  for _, way in ipairs({ { -i, 0 }, { i, 0 }, { 0, -i }, { 0, i } }) do AROUND[#AROUND + 1] = way end
end

local Face = {}
Face.__index = Face

-- `sun` has a bearing and a band, and none of it is lit without one. `bites` (moon/bites.lua) is only
-- for a Moon that can be eaten.
function Face.new(radius, sun, bites)
  return setmetatable({
    radius = radius,
    edge = math.ceil(radius),
    is_mirrored = sun ~= nil and math.cos(sun.bearing) > 0,
    has_sun = sun ~= nil,
    shading = Shading.new(radius, sun and sun.band or 1, sun and sun.bearing or 0),
    bites = bites,
    colors = nil, -- what shows now, bites included, by row and column from the centre
    runs = {},   -- by row
    stale_rows = {},
  }, Face)
end

function Face:color_at(px, py)
  local bites = self.bites
  if bites then
    if bites:has(px, py) then return nil end
    for _, way in ipairs(AROUND) do
      if bites:has(px + way[1], py + way[2]) then return CUT_COLOR end
    end
  end
  local is_lit = self.has_sun and self.shading.lit[py][px]
  return Materials.color_at(self.radius, is_lit, px, py, self.is_mirrored)
end

function Face:repaint(px, py)
  local row = self.shading.lit[py]
  if not row or row[px] == nil then return end
  self.colors[py][px] = self:color_at(px, py)
  self.stale_rows[py] = true
end

-- Adds a run to `runs`, unless it is of no colour.
local function add_run(runs, first, after, look)
  if look then runs[#runs + 1] = { x = first, length = after - first, look = look } end
end

function Face:build_row(py)
  local colors, edge = self.colors[py], self.edge
  local dark, others = {}, {}
  local dark_from, from, look = nil, -edge, nil
  for px = -edge, edge do -- one past the end, where there is no colour, so that the last runs end
    local color = colors[px]
    if color and not dark_from then
      dark_from = px
    elseif not color and dark_from then
      add_run(dark, dark_from, px, UNDERLAY)
      dark_from = nil
    end
    if color == UNDERLAY then color = nil end
    if color ~= look then
      add_run(others, from, px, look)
      from, look = px, color
    end
  end
  self.runs[py] = { dark, others }
end

function Face:paint_all()
  self.colors = {}
  for py, row in pairs(self.shading.lit) do
    self.colors[py] = {}
    for px in pairs(row) do self:repaint(px, py) end
  end
end

-- Paints anew only what the sun and the bites have changed. `phase` is where the sun is on its circle
-- (Shading:move_sun).
function Face:update(phase)
  local is_new = not self.colors
  if self.has_sun then
    self.shading:move_sun(phase, function(px, py)
      if not is_new then self:repaint(px, py) end
    end)
  end
  local bitten = self.bites and self.bites:update() or {}
  if is_new then self:paint_all() end
  for _, pixel in ipairs(bitten) do
    self:repaint(pixel.x, pixel.y)
    for _, way in ipairs(AROUND) do self:repaint(pixel.x + way[1], pixel.y + way[2]) end
  end
  for py in pairs(self.stale_rows) do self:build_row(py) end
  self.stale_rows = {}
end

function Face:draw(x, y)
  for py, layers in pairs(self.runs) do
    for _, runs in ipairs(layers) do
      for _, run in ipairs(runs) do gfx.rect_fill(x + run.x, y + py, run.length, 1, run.look) end
    end
  end
end

return Face
