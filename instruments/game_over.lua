-- The Moon is lost: a low note sinks under a darkening rumble.
return {
  freq = 110,
  volume = 0.29,
  parts = {
    {
      model = synth.VA_VCF,
      harmonics = 0.4,
      timbre = 0.6,
      morph = 0.2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 8, hold = 500, decay = 1700 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -12, attack = 1800, hold = synth.FOREVER, decay = 0 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = -0.3, attack = 1800, hold = synth.FOREVER, decay = 0 },
      },
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.1,
      timbre = 0.9,
      morph = 0.1,
      pin = 700,
      amp = 1.2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 5, hold = 200, decay = 1600 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -18, attack = 1500, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
