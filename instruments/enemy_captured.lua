-- An invader is caught: a small warble that settles.
return {
  freq = 392,
  volume = 0.05,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.25,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 8, hold = 220, decay = 560 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 9, attack = 0, hold = 0, decay = 220 },
        { lfo = synth.LFO_TRIANGLE, rate = 11, dest = synth.PITCH, amount = 1.2 },
      },
    },
    {
      model = synth.PARTICLE,
      harmonics = 0.4,
      timbre = 0.6,
      morph = 0.7,
      pin = 900,
      amp = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 20, hold = 150, decay = 450 },
      },
    },
  },
}
