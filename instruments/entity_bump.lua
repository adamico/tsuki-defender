-- Two bodies meet: a dull knock.
return {
  freq = 98,
  volume = 0.32,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.12,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 20, decay = 260 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 14, attack = 0, hold = 0, decay = 45 },
      },
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.3,
      timbre = 1,
      morph = 0.1,
      pin = 1100,
      amp = 1.6,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 0, hold = 8, decay = 90 },
      },
    },
  },
}
