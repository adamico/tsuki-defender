-- What the Moon is made of: lit has holes and a white line just inside the edge, dark has cracks. Both
-- are only a look.
local Numbers = require("sim.numbers")
local Texture = require("moon.texture")

local LINE = { from = 2, to = 4 } -- how deep inside the edge, in pixels
local LIT, LIT_LINE, DARK = Colors.YELLOW, Colors.WHITE, Colors.SHADOW
-- What the kinds in the texture are painted with.
local HOLES = { Colors.ORANGE, Colors.WHITE } -- a hole, and its lip
local CRACKS = { Colors.NIGHT }

local TEXTURE_RADIUS = Numbers.moon.radius -- the size it was made for

-- The runs of a texture as colours by row and column.
local function unpack_runs(rows, colors)
  local pixels = {}
  for y, runs in pairs(rows) do
    pixels[y] = {}
    for i = 1, #runs, 3 do
      local x, length, kind = runs[i], runs[i + 1], runs[i + 2]
      for px = x, x + length - 1 do pixels[y][px] = colors[kind] end
    end
  end
  return pixels
end

local holes = unpack_runs(Texture.holes, HOLES)
local cracks = unpack_runs(Texture.cracks, CRACKS)

local Materials = {}

-- The colour of a pixel of a Moon this large, named by its place from the centre. The holes are drawn
-- for a sun on the left: `is_mirrored` turns the whole pattern round for one on the right.
function Materials.color_at(radius, is_lit, px, py, is_mirrored)
  local dx, dy = px + 0.5, py + 0.5
  local depth = radius - math.sqrt(dx * dx + dy * dy)
  if is_lit and depth >= LINE.from and depth < LINE.to then return LIT_LINE end

  local scale = TEXTURE_RADIUS / radius
  local row = (is_lit and holes or cracks)[math.floor(dy * scale)]
  local column = math.floor((is_mirrored and -dx or dx) * scale)
  return row and row[column] or (is_lit and LIT or DARK)
end

return Materials
