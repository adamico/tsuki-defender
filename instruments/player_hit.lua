-- The ship is hit: a heavy thud and a burst of static.
return {
  freq = 82.41,
  volume = 0.16,
  parts = {
    {
      model = synth.BASS_DRUM,
      harmonics = 0.75,
      timbre = 0.5,
      morph = 0.55,
      amp = 0.6,
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.35,
      timbre = 0.7,
      morph = 0.2,
      pin = 2400,
      amp = 3,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 0, hold = 40, decay = 320 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -24, attack = 320, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
