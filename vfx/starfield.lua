local Starfield = {}

local NUM_STARS = 1000
local COLOR = Colors.SILVER

function Starfield.init()
  local stars = {}

  for i = 1, NUM_STARS do
    local roll = math.random()
    local size, alpha
    if roll < 0.7 then                           -- most stars are small and dim
      size, alpha = 1, math.random() * 0.3 + 0.2 -- 0.2 to 0.5
    elseif roll < 0.95 then                      -- some are medium
      size, alpha = 1, math.random() * 0.4 + 0.5 -- 0.5 to 0.9
    else                                         -- some are large and bright
      size, alpha = 2, math.random() * 0.3 + 0.7 -- 0.7 to 1.0
    end

    table.insert(stars, {
      x = math.random(0, neko.GAME_W),
      y = math.random(0, neko.GAME_H),
      size = size,
      alpha = alpha,
    })
  end

  return stars
end

function Starfield.draw(stars)
  for _, s in ipairs(stars) do
    if s.size == 1 then
      gfx.px(s.x, s.y, COLOR, s.alpha)
    else
      gfx.circ_fill(s.x, s.y, s.size, COLOR, s.alpha)
    end
  end
end

return Starfield
