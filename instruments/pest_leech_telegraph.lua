-- A pest or leech is coming: a chittering warble. Played an octave down for the leech.
return {
  freq = 1567.98,
  volume = 0.09,
  parts = {
    {
      model = synth.FM2,
      harmonics = 0.477,
      timbre = 0.3,
      morph = 0.5,
      mods = {
        { shape = synth.AHD, dest = synth.LEVEL, amount = 1, attack = 250, hold = 600, decay = 1100 },
        { lfo = synth.LFO_SQUARE, rate = 9, dest = synth.PITCH, amount = 2 },
        { lfo = synth.LFO_RAMP_DOWN, rate = 18, dest = synth.LEVEL, amount = 0.8 },
      },
    },
  },
}
