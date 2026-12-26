-- An invader bites on to the Moon: a wet clamp, then a rattle.
return {
  freq = 69.3,
  volume = 0.58,
  parts = {
    {
      model = synth.SNARE,
      harmonics = 0.35,
      timbre = 0.3,
      morph = 0.3,
    },
    {
      model = synth.WAVESHAPING,
      harmonics = 0.7,
      timbre = 0.55,
      morph = 0.4,
      transpose = 24,
      amp = 0.35,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 2, hold = 40, decay = 420 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = -0.35, attack = 300, hold = synth.FOREVER, decay = 0 },
        { lfo = synth.LFO_SQUARE, rate = 23, dest = synth.LEVEL, amount = 0.7 },
      },
    },
  },
}
