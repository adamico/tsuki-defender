-- A body locks into the beam: the hum tightens to one steady low note.
return {
  freq = 110,
  volume = 0.21,
  parts = {
    {
      model = synth.VA_VCF,
      harmonics = 0.35,
      timbre = 0.52,
      morph = 0.45,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 30, hold = 300, decay = 480 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 7, attack = 0, hold = 0, decay = 140 },
        { lfo = synth.LFO_SINE, rate = 26, dest = synth.TIMBRE, amount = 0.08 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.235,
      timbre = 0.12,
      morph = 0.5,
      amp = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 20, hold = 300, decay = 480 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 7, attack = 0, hold = 0, decay = 140 },
      },
    },
  },
}
