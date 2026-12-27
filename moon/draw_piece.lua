-- One piece of the Moon: cheese, in the Moon's own colour. The dark edge keeps it apart from
-- whatever is behind it.
local HOLES = { { -0.35, -0.3, 0.24 }, { 0.4, 0.05, 0.18 }, { -0.1, 0.45, 0.2 } } -- x, y, r of the hull

return function(x, y, radius)
  gfx.circ_fill(x, y, radius + 1, Colors.NIGHT)
  gfx.circ_fill(x, y, radius, Colors.YELLOW)
  for _, hole in ipairs(HOLES) do
    gfx.circ_fill(x + hole[1] * radius, y + hole[2] * radius, hole[3] * radius, Colors.ORANGE)
  end
end
