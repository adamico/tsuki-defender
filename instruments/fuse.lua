-- A piece goes back into the Moon: a soft press under a warm note that slides up.
return {
  freq = 196,
  volume = 0.3,
  reverb = 0.2,
  parts = {
    {
      model = synth.BASS_DRUM,
      harmonics = 0.2,
      timbre = 0.25,
      morph = 0.35,
      transpose = -19,
      amp = 0.7,
    },
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      amp = 0.8,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 12, hold = 120, decay = 700 },
        { shape = synth.AHD, dest = synth.PITCH, amount = 7, attack = 90, hold = synth.FOREVER, decay = 0 },
        { shape = synth.AHD, dest = synth.TIMBRE, amount = 0.2, attack = 0, hold = 40, decay = 400 },
      },
    },
  },
}
