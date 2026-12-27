-- What each verb looks like. The crystal, the beam and the rings all take their colours from here.
local BREATHS = 1 -- a second

local LOOKS = {
  push = { flow = 1, ramp = { Colors.RED, Colors.ORANGE, Colors.YELLOW, Colors.WHITE } },
  pull = { flow = -1, ramp = { Colors.TEAL, Colors.GREEN, Colors.LIME, Colors.WHITE } },
}

local VerbLook = {}

-- nil when the staff is idle. `flow` is 1 for bands that run away from the rat, -1 for toward it.
function VerbLook.of(verb)
  return LOOKS[verb]
end

-- The ramp's colour for a brightness from 0 to 1.
function VerbLook.shade(look, brightness)
  local ramp = look.ramp
  return ramp[util.clamp(math.floor(brightness * (#ramp - 1)) + 1, 1, #ramp)]
end

-- Goes from 1 to 0 and back, over and over. The beam and the rings share it.
function VerbLook.breath()
  return 2 * math.abs(neko.elapsed * BREATHS % 1 - 0.5)
end

return VerbLook
