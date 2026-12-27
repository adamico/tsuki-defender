-- A piece is torn off the Moon: a crack, and an alarm that falls away with the thief.
return {
  freq = 587.33,
  volume = 0.22,
  parts = {
    {
      model = synth.SNARE,
      harmonics = 0.6,
      timbre = 0.5,
      morph = 0.2,
      transpose = -24,
      amp = 1.2,
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.45,
      morph = 0.5,
      delay = 40,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 3, hold = 160, decay = 380 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -14, attack = 420, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_SQUARE, rate = 12, dest = synth.PITCH, amount = 2 },
      },
    },
  },
}
