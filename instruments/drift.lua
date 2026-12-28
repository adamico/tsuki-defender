-- The drift, for as long as the soft arc slides: a low hum that swells and climbs, with air over it.
return {
  freq = 98,
  volume = 0.2,
  parts = {
    {
      model = synth.VA_VCF,
      harmonics = 0.3,
      timbre = 0.35,
      morph = 0.3,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 500, hold = 1000, decay = 600 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 7, attack = 2000, hold = synth.FOREVER, decay = 0 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = 0.25, attack = 2000, hold = synth.FOREVER, decay = 0 },
      },
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.2,
      timbre = 0.6,
      morph = 0.2,
      pin = 500,
      amp = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 700, hold = 700, decay = 700 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 12, attack = 2000, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
