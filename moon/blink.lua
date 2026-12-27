-- Whether the rat is out of sight just now: lost, or blinking because nothing can hurt it.
local Numbers = require("sim.numbers")

local TOGGLES_PER_SECOND = 10

return function(pilot)
  if pilot.health <= 0 then return true end
  if pilot.invuln <= 0 then return false end
  return util.flash(Numbers.rat.invulnerable_seconds - pilot.invuln, TOGGLES_PER_SECOND)
end
