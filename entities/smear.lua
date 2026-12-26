local LIFETIME = 0.4
local SPREAD = 1.6

local Smear = {}

function Smear.spawn(smears, x, y, tx, ty, r)
  local s = {
    x = x,
    y = y,
    tx = tx,
    ty = ty,
    r = r,
    life = LIFETIME,
    life_time = LIFETIME,
  }

  table.insert(smears, s)
end

function Smear.update(dt, smears)
  for i = #smears, 1, -1 do
    local s = smears[i]
    s.life = s.life - (dt)
    if s.life <= 0 then
      table.remove(smears, i)
    end
  end
end

function Smear.draw(smears)
  for _, s in ipairs(smears) do
    local p = 1 - s.life / s.life_time -- 0 -> 1 spread progress
    local a = s.life / s.life_time     -- 1 -> 0 alpha fade
    local spread = p * SPREAD * s.r

    local N = 5
    for i = -N, N do
      local f   = i / N
      local px  = s.x + s.tx * spread * f
      local py  = s.y + s.ty * spread * f
      local r   = s.r * (1 - 0.5 * math.abs(f))                  -- lens: fat center, thin tips
      local col = (math.abs(f) < 0.4) and Colors.PEACH or Colors.ORANGE
      gfx.circ_fill(px, py, r, col, a * (1 - 0.4 * math.abs(f))) -- fade + softer tips
    end
  end
end

return Smear
