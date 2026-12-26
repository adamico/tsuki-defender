-- The Moon is saved: a major chord that swells in and rings.
return {
  freq = 261.63,
  volume = 0.26,
  reverb = 0.35,
  parts = {
    {
      model = synth.STRING_MACHINE,
      harmonics = 0.93,
      timbre = 0.45,
      morph = 0.3,
      transpose = -12,
      amp = 2,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 60, hold = 1400, decay = 3200 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.35,
      morph = 0.5,
      transpose = 19,
      delay = 350,
      amp = 0.35,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 3, hold = 80, decay = 2600 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = 0.25, attack = 0, hold = 0, decay = 500 },
      },
    },
  },
}
