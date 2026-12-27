-- A thief is caught and drops its piece: two bright notes going up.
return {
  freq = 659.26,
  volume = 0.2,
  reverb = 0.15,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 50, decay = 140 },
      },
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.35,
      morph = 0.5,
      transpose = 7,
      delay = 110,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 70, decay = 420 },
      },
    },
  },
}
