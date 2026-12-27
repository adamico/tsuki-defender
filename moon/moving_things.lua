-- What Motion draws smoothly between steps: the bodies and the staff. The staff isn't a body, but the
-- beam starts at its crystal, which has to stay on the rat. Where it points is an x and a y too, and
-- has to move along with it, or the crosshair shakes while the rat flies.
return function(leg)
  local things = { leg.staff, leg.staff.dir }
  for _, body in ipairs(leg.bodies) do things[#things + 1] = body end
  return things
end
