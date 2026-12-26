-- The ship arrives: a tone that climbs two octaves with a sparkle on top.
return {
  freq = 220,
  volume = 0.15,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 60, hold = 260, decay = 220 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 24, attack = 420, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_SINE, rate = 22, dest = synth.PITCH, amount = 0.8 },
      },
    },
    {
      model = synth.PARTICLE,
      harmonics = 0.6,
      timbre = 0.85,
      morph = 0.85,
      transpose = 36,
      amp = 0.7,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 150, hold = 200, decay = 250 },
      },
    },
  },
}
