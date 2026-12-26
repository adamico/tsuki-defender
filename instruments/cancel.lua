-- Menu back: two quick blips, the second a fourth down.
return {
  freq = 880,
  volume = 0.08,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.25,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 25, decay = 60 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.25,
      morph = 0.5,
      transpose = -5,
      delay = 60,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 25, decay = 90 },
      },
    },
  },
}
