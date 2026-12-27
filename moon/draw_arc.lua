-- Part of a ring, `turn` radians on from the bearing `from`, as lines about 3 px long.
return function(x, y, r, from, turn, thickness, color)
  local steps = math.max(1, math.ceil(math.abs(turn) * r / 3))
  local step = turn / steps
  for i = 0, steps - 1 do
    local a, b = from + i * step, from + (i + 1) * step
    gfx.line_ex(x + math.cos(a) * r, y + math.sin(a) * r,
      x + math.cos(b) * r, y + math.sin(b) * r, thickness, color, 1)
  end
end
