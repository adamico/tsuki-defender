-- A thruster puff: soft, low air.
return {
  freq = 440,
  volume = 0.11,
  parts = {
    {
      model = synth.FILTERED_NOISE,
      harmonics = 0.35,
      timbre = 1,
      morph = 0.15,
      pin = 900,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 40, hold = 120, decay = 520 },
        { shape = synth.AHD, dest = synth.PITCH, amount = -10, attack = 600, hold = synth.FOREVER, decay = 0 },
      },
    },
  },
}
