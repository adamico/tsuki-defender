local Glyphs = {
  player = {
    tiles = {
      { spr = Spr.PLAYER_TOP, dx = -4, dy = -4, flip_h = false, flip_v = false, tint = true },
      { spr = Spr.PLAYER_TOP, dx = 4,  dy = -4, flip_h = true,  flip_v = false, tint = true },
      { spr = Spr.PLAYER_BOT, dx = -4, dy = 4,  flip_h = false, flip_v = false },
      { spr = Spr.PLAYER_BOT, dx = 4,  dy = 4,  flip_h = true,  flip_v = false },
    },
  },
  pest = {
    tiles = {
      { spr = Spr.PEST, dx = 0, dy = -1, flip_h = false, flip_v = false }
    },
  },
  dart = {
    tiles = {
      { spr = Spr.DART, dx = 0, dy = 0, flip_h = false, flip_v = false },
    },
  },
  bolide = {
    tiles = {
      { spr = Spr.BOLIDE, dx = 0, dy = 0, flip_h = false, flip_v = false }
    },
    scale = 2,
  },
  leech = {
    tiles = {
      { spr = Spr.LEECH, dx = 0, dy = 0, flip_h = false, flip_v = false }
    },
    scale = 2,
  },
}

return Glyphs
