-- The Moon of a leg, with its scars bitten out of it. The shadow is only a look (ADR 0021): it is that of
-- a real ball, so it always runs from the top to the bottom, while the soft arc's ends lie further round.
local Bites = require("moon.bites")
local Face = require("moon.face")

-- For a soft arc this wide, in degrees, the Moon looks half lit, and for each degree more the sun moves
-- this much toward the viewer. The widest arc then looks nearly full, and still has a dark side.
local HALF_LIT_AT = 168
local PHASE_PER_DEGREE = 0.95

local function phase_of(moon)
  if moon.soft then return math.rad((moon.soft - HALF_LIT_AT) * PHASE_PER_DEGREE) end
  return moon.sun and moon.sun.phase
end

local face, drawn_moon

return function(moon)
  if drawn_moon ~= moon then
    drawn_moon, face = moon, Face.new(moon.radius, moon.sun, Bites.new(moon))
  end
  face:update(phase_of(moon))
  face:draw(moon.x, moon.y)
end
