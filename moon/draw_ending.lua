-- Said over the stopped leg when it ends: what was lost, or that the Moon was saved.
local TOP, HEIGHT = 230, 80
local TITLES = {
  moon = "The Moon is lost",
  pilot = "The rat is lost",
  won = "The Moon is saved",
}

return function(journey)
  local leg = journey.leg
  if not leg.ending then return end

  local won = leg.ending == "won"
  gfx.rect_fill(0, 0, leg.arena.w, leg.arena.h, Colors.NIGHT, 0.5)
  gfx.rect_fill(0, TOP, leg.arena.w, HEIGHT, Colors.NIGHT, 0.85)
  Scene.center_text(TITLES[leg.ending], 4, TOP + 16, 0, 0, won and Colors.YELLOW or Colors.ORANGE, 1)
end
