-- The beam lets go: a short breath of air falling away.
return {
  freq = 293.66,
  volume = 0.11,
  parts = {
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.5,
      timbre = 1,
      morph = 0.35,
      pin = 1800,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 4, hold = 30, decay = 300 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -19, attack = 320, hold = synth.FOREVER, decay = 0 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.12,
      morph = 0.5,
      amp = 0.6,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 20, decay = 200 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -12, attack = 220, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
