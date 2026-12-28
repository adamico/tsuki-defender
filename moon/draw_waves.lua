-- The pilot's spawn effect, the telegraphs, and the announcement of a wave. The first one
-- also names the leg.
local draw_invader = require("moon.draw_invader")
local SpawnEffect = require("vfx.spawn_effect")
local Archetypes = require("sim.archetypes")

local BLINKS = 10 -- a second
local ANNOUNCE_Y, NAME_Y = 20, 48

local function draw_announcement(wave, leg_name)
  if wave.announce <= 0 then return end
  local text = wave.index == wave.count and "Final Wave" or "Wave " .. wave.index .. "/" .. wave.count
  local alpha = wave.announce / wave.descriptor.defaults.announce_time
  Scene.center_text(text, 2, ANNOUNCE_Y, 0, 0, Colors.WHITE, alpha)
  if wave.index == 1 then Scene.center_text(leg_name, 3, NAME_Y, 0, 0, Colors.YELLOW, alpha) end
end

return function(leg)
  SpawnEffect.draw(State.spawn_effect)
  local wave = leg.wave
  if not wave then return end

  for _, shown in ipairs(wave.telegraphs) do
    if util.flash(shown.time, BLINKS) then
      draw_invader(shown.archetype, shown.x, shown.y, Archetypes.radius(shown.archetype))
    end
  end
  draw_announcement(wave, leg.descriptor.name)
end
