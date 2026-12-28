-- The bites that scars take out of the Moon's edge, as pixels. `depths` in the sim is what was lost,
-- and this is how it looks.
local SCALE = 60   -- pixels for each point of integrity lost in one segment, about a pixel of rim
local DEEPEST = 36 -- never reached: the deeper a bite is, the less a further loss adds to it

local Bites = {}
Bites.__index = Bites

-- How many pixels deep a scar of this depth is cut.
function Bites.cut_of(depth)
  return math.floor(DEEPEST * (1 - math.exp(-depth * SCALE / DEEPEST)) + 0.5)
end

-- The pixels a bite can reach, as { x, y, depth } from the Moon's centre, by segment of its ring.
local function find_pixels(moon)
  local radius, edge = moon.radius, math.ceil(moon.radius)
  local pixels = {}
  for i = 1, #moon.ring do pixels[i] = {} end
  for y = -edge, edge - 1 do
    for x = -edge, edge - 1 do
      local dx, dy = x + 0.5, y + 0.5
      local depth = radius - math.sqrt(dx * dx + dy * dy)
      if depth >= 0 and depth < DEEPEST then
        local reached = pixels[moon:segment_toward(dx, dy)]
        reached[#reached + 1] = { x = x, y = y, depth = depth }
      end
    end
  end
  return pixels
end

function Bites.new(moon)
  local edge = math.ceil(moon.radius)
  local bitten, cuts = {}, {}
  for y = -edge, edge - 1 do bitten[y] = {} end
  for i = 1, #moon.ring do cuts[i] = 0 end
  return setmetatable({
    moon = moon,
    pixels = find_pixels(moon),
    bitten = bitten, -- by row and column
    cuts = cuts,     -- how many pixels deep each segment is cut
    integrity = moon.max_integrity, -- when last looked at
  }, Bites)
end

function Bites:has(x, y)
  local row = self.bitten[y]
  return row ~= nil and row[x] == true
end

-- Follows the Moon's scars, and returns the pixels that this bites out or fills in again.
function Bites:update()
  local moon, changed = self.moon, {}
  if moon.integrity == self.integrity then return changed end -- so no scar has changed either
  self.integrity = moon.integrity

  for segment, depth in ipairs(moon.scars.depths) do
    local before, cut = self.cuts[segment], Bites.cut_of(depth)
    if cut ~= before then
      self.cuts[segment] = cut
      for _, pixel in ipairs(self.pixels[segment]) do
        local is_cut = pixel.depth < cut
        if is_cut ~= (pixel.depth < before) then
          self.bitten[pixel.y][pixel.x] = is_cut
          changed[#changed + 1] = pixel
        end
      end
    end
  end
  return changed
end

return Bites
