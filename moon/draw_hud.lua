-- What the player reads off the screen, inside the arena: score, integrity and time.
local WIDTH, HEIGHT = 160, 10
local BOTTOM = 20

local MARGIN = 16
local TEXT_TOP = 36 -- from the bottom of the arena
local TEXT_SCALE = 2

local function draw_integrity(moon, arena)
  local x, y = (arena.w - WIDTH) / 2, arena.h - BOTTOM
  gfx.rect_fill(x, y, WIDTH * moon.integrity / moon.max_integrity, HEIGHT, Colors.WHITE)
  gfx.rect(x - 2, y - 2, WIDTH + 4, HEIGHT + 4, Colors.WHITE, 1)
end

return function(journey)
  local arena, moon = journey.leg.arena, journey.leg.moon
  if moon then draw_integrity(moon, arena) end

  local y = arena.h - TEXT_TOP
  gfx.text_ex("Score: " .. journey.score, MARGIN, y, TEXT_SCALE, 0, Colors.WHITE, 1, 0)
  local time = "Time: " .. math.floor(journey.seconds)
  local x = arena.w - MARGIN - neko.measure_text(time, TEXT_SCALE)
  gfx.text_ex(time, x, y, TEXT_SCALE, 0, Colors.WHITE, 1, 0)
end
