-- One invader: its archetype's tile on a white disc as wide as its hull. Scales are whole numbers,
-- so the pixels stay square.
local TILE = 8
local LOOKS = {
  pest = { sprite = Spr.PEST, scale = 2, lift = 2 }, -- its art sits low in the tile
  dart = { sprite = Spr.DART, scale = 3 },
  bolide = { sprite = Spr.BOLIDE, scale = 4 },
  leech = { sprite = Spr.LEECH, scale = 5 },
}

return function(name, x, y, radius)
  local look = LOOKS[name]
  local size = TILE * look.scale
  local left = math.floor(x - size / 2 + 0.5)
  local top = math.floor(y - size / 2 + 0.5) - (look.lift or 0)
  gfx.circ_fill(x, y, radius, Colors.WHITE)
  gfx.sspr_ex((look.sprite - 1) * TILE, 0, TILE, TILE, left, top, size, size,
    false, false, 0, Colors.NIGHT, 1)
end
