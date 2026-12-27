-- The Moon leg's five waves. Each of the first four adds an invader to the mix, and the last has them
-- all. A wave's invaders are a list, not a table by name, so that the same dice always give the same
-- waves. Times are in seconds; a pair is a range to roll in.
return {
  -- What a wave goes by unless it says otherwise.
  defaults = {
    spawn_interval = { 1.4, 2.6 }, -- between one telegraph and the next
    lit_bias = 0.8,                -- the chance that an invader aims at the lit side
    breather_time = 4,             -- after this wave
    telegraph_lead_time = 1.5,
    initial_delay = 3,             -- before the first telegraph of the first wave played
    announce_time = 2,
  },

  list = {
    { invaders = { { "dart", 3 } } },
    { invaders = { { "dart", 3 }, { "pest", 3 } } },
    { invaders = { { "dart", 3 }, { "pest", 2 }, { "bolide", 1 } }, spawn_interval = { 1.5, 2.8 } },
    { invaders = { { "dart", 2 }, { "pest", 2 }, { "leech", 1 } },
      spawn_interval = { 1.6, 3.0 }, breather_time = 5 },
    { invaders = { { "dart", 3 }, { "pest", 2 }, { "bolide", 2 }, { "leech", 1 } },
      spawn_interval = { 1.1, 2.0 } },
  },
}
