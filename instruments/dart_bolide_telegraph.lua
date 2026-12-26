-- A dart or bolide is coming: a falling whistle over air. Played an octave down for the bolide.
return {
  freq = 1760,
  volume = 0.06,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.08,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 200, hold = 900, decay = 1100 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -14, attack = 2100, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_SINE, rate = 7, dest = synth.PITCH, amount = 0.3 },
      },
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.5,
      timbre = 1,
      morph = 0.6,
      transpose = 12,
      amp = 0.8,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 300, hold = 900, decay = 1000 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -14, attack = 2100, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
