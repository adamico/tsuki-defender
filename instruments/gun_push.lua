-- The beam starts pushing: a pulsing hum that bends up, behind a thump of air.
return {
  freq = 110,
  volume = 0.26,
  parts = {
    {
      model = synth.VA_VCF,
      harmonics = 0.42,
      timbre = 0.62,
      morph = 0.3,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 3, hold = 180, decay = 560 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 12, attack = 450, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_RAMP_UP, rate = 14, dest = synth.LEVEL, amount = 0.6 },
      },
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.2,
      timbre = 1,
      morph = 0.1,
      pin = 900,
      amp = 1.2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 0, hold = 20, decay = 160 },
      },
    },
  },
}
