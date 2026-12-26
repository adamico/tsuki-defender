-- A wave starts: two bright notes, a fifth up.
return {
  freq = 783.99,
  volume = 0.10,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 60, decay = 140 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      transpose = 7,
      delay = 90,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 60, decay = 240 },
      },
    },
  },
}
