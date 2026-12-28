-- The sky behind the menu and the credits: layers of twinkling stars that slide past at their own speed,
-- and now and then a shooting star. There is one, so it goes on where it was from one screen to the next.
local WIDTH, HEIGHT = CANVAS_W, CANVAS_H
local BACKGROUND_COLOR = Colors.NIGHT

-- From far to near. `speed` is in pixels a second, `alpha` a range.
local LAYERS = {
  { stars = 360, speed = 3, size = 1, alpha = { 0.25, 0.5 } },
  { stars = 180, speed = 8, size = 1, alpha = { 0.5, 0.9 } },
  { stars = 60, speed = 16, size = 2, alpha = { 0.7, 1 } },
}
local STAR_COLORS = { [Colors.CYAN] = 0.12, [Colors.YELLOW] = 0.07 } -- the share of each: the rest are silver
local TWINKLE = { depth = 0.8, speed = { 0.6, 2.6 } } -- the share of its light a star loses, in radians a second

local SHOOTING = {
  first = 2.5, every = { 6, 14 }, -- seconds between them
  lasts = 0.8,
  speed = 420, slope = 0.45,
  dots = 15, gap = 4, size = 2, -- of the tail
}

local function between(range)
  return range[1] + math.random() * (range[2] - range[1])
end

local function star_color()
  local roll = math.random()
  for color, share in pairs(STAR_COLORS) do
    if roll < share then return color end
    roll = roll - share
  end
  return Colors.SILVER
end

local stars = {}
for _, layer in ipairs(LAYERS) do
  for _ = 1, layer.stars do
    stars[#stars + 1] = {
      x = math.random() * WIDTH, y = math.random(0, HEIGHT - 1),
      layer = layer,
      color = star_color(), alpha = between(layer.alpha),
      twinkle_speed = between(TWINKLE.speed), twinkle_from = math.random() * 2 * math.pi,
    }
  end
end

local clock = 0
local shooting -- { x, y, way, age } while there is one
local next_in = SHOOTING.first

local MovingSky = {}

function MovingSky.update(dt)
  clock = clock + dt
  for _, star in ipairs(stars) do star.x = (star.x - star.layer.speed * dt) % WIDTH end

  if shooting then
    shooting.age = shooting.age + dt
    if shooting.age >= SHOOTING.lasts then shooting = nil end
  end
  next_in = next_in - dt
  if next_in <= 0 then
    next_in = between(SHOOTING.every)
    shooting = {
      x = math.random(WIDTH // 8, WIDTH * 7 // 8), y = math.random(20, HEIGHT // 3),
      way = math.random() < 0.5 and -1 or 1, age = 0,
    }
  end
end

local function draw_shooting_star()
  local head, faded = shooting.age * SHOOTING.speed, shooting.age / SHOOTING.lasts
  for i = 0, SHOOTING.dots - 1 do
    local along = head - i * SHOOTING.gap
    if along < 0 then return end
    gfx.rect_fill((shooting.x + shooting.way * along) // 1, (shooting.y + along * SHOOTING.slope) // 1,
      SHOOTING.size, SHOOTING.size, Colors.WHITE, (1 - i / SHOOTING.dots) * (1 - faded))
  end
end

function MovingSky.draw()
  gfx.clear(BACKGROUND_COLOR)
  for _, star in ipairs(stars) do
    local dimmed = TWINKLE.depth * (0.5 + 0.5 * math.sin(clock * star.twinkle_speed + star.twinkle_from))
    gfx.rect_fill(star.x // 1, star.y, star.layer.size, star.layer.size, star.color, star.alpha * (1 - dimmed))
  end
  if shooting then draw_shooting_star() end
end

return MovingSky
