-- The beam starts pulling: a pulsing hum that bends down.
return {
  freq = 440,
  volume = 0.39,
  parts = {
    {
      model = synth.VA_VCF,
      harmonics = 0.42,
      timbre = 0.5,
      morph = 0.25,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 8, hold = 180, decay = 520 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -12, attack = 450, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_RAMP_DOWN, rate = 14, dest = synth.LEVEL, amount = 0.6 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.1,
      morph = 0.5,
      transpose = -12,
      amp = 0.4,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 8, hold = 200, decay = 500 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -12, attack = 450, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
