-- The staff's verbs, and what the beam catches and lets go.
local Beam = { on = {} }

function Beam.on.verb(event)
  Sfx.play(Sfx.ACTION_START[event.verb] or Sfx.GUN_RELEASE)
end

function Beam.on.captured()
  Sfx.play(Sfx.ENEMY_CAPTURED)
end

function Beam.on.locked()
  Sfx.play(Sfx.GUN_CAPTURE)
end

-- The verb's own end is heard already.
function Beam.on.released(_, leg)
  if leg.staff:thrusting() then Sfx.play(Sfx.GUN_RELEASE) end
end

return Beam
