-- An invader is crushed into the Moon: a dry crunch, then what is left is spat out.
return {
  freq = 82.41,
  volume = 0.3,
  parts = {
    {
      model = synth.SNARE,
      harmonics = 0.75,
      timbre = 0.4,
      morph = 0.25,
      amp = 1.8,
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.6,
      timbre = 0.9,
      morph = 0.3,
      pin = 700,
      delay = 60,
      amp = 1.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 3, hold = 30, decay = 260 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 26, attack = 180, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
