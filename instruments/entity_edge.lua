-- A body bounces off the Edge: a knock with a metal ring.
return {
  freq = 146.83,
  volume = 0.23,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.2,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 20, decay = 220 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 10, attack = 0, hold = 0, decay = 40 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.336,
      timbre = 0.5,
      morph = 0.5,
      transpose = 31,
      amp = 0.28,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 0, hold = 0, decay = 300 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = 0.25, attack = 0, hold = 0, decay = 120 },
      },
    },
  },
}
