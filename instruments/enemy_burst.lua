-- An invader bursts: a boom under falling debris.
return {
  freq = 61.74,
  volume = 0.15,
  parts = {
    {
      model = synth.BASS_DRUM,
      harmonics = 0.85,
      timbre = 0.35,
      morph = 0.6,
      amp = 0.6,
    },
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.15,
      timbre = 0.75,
      morph = 0.1,
      pin = 3200,
      amp = 3,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 0, hold = 50, decay = 620 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -30, attack = 600, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
