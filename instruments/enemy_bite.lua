-- A bite of cheese: two crisp crunches.
return {
  freq = 440,
  volume = 0.25,
  parts = {
    {
      model = synth.PARTICLE,
      harmonics = 0.5,
      timbre = 0.95,
      morph = 0.5,
      pin = 2300,
      amp = 2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 25, decay = 45 },
      },
    },
    {
      model = synth.PARTICLE,
      harmonics = 0.5,
      timbre = 0.95,
      morph = 0.5,
      pin = 1500,
      delay = 75,
      amp = 2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 20, decay = 50 },
      },
    },
  },
}
