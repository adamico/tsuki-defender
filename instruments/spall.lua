-- A piece doesn't take and pops loose: two dead knocks, the second one lower, and nothing rings after.
return {
  freq = 130.81,
  volume = 0.34,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.35,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 30, decay = 60 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 5, attack = 0, hold = 0, decay = 30 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.25,
      morph = 0.5,
      transpose = -5,
      delay = 130,
      amp = 1.1,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 40, decay = 150 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -4, attack = 160, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
