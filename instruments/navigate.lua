-- Menu cursor: a short high blip.
return {
  freq = 1318.5,
  volume = 0.09,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.18,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 1, hold = 12, decay = 55 },
      },
    },
  },
}
