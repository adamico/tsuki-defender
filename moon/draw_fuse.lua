-- What a push would do to the piece the staff is aimed at, or is working on: an arc along the rim for
-- how far it reaches, green with a scar in reach and grey without, and a ring inside its hull that is
-- as full as the piece will fit. Only ever on one piece.
local draw_arc = require("moon.draw_arc")
local Fuse = require("sim.fuse")
local Seats = require("sim.seats")
local Staff = require("sim.staff")

local THICKNESS = 3
local EDGE = 1    -- the dark line around the arc, which keeps it readable over the cheese
local GROOVE = 4  -- the dark ring that the green fills
local HULL = 1.5  -- how much of the piece shows around that, or an empty one would look like a smaller piece
local TOP = -math.pi / 2
local FULL_TURN = 2 * math.pi

local function draw_reach(moon, piece, forecast, color)
  local from, turn = Seats.bearing(moon, piece) - forecast.reach, 2 * forecast.reach
  local edge = EDGE / moon.radius
  draw_arc(moon.x, moon.y, moon.radius, from - edge, turn + 2 * edge, THICKNESS + 2 * EDGE, Colors.NIGHT)
  draw_arc(moon.x, moon.y, moon.radius, from, turn, THICKNESS, color)
end

local function draw_fit(piece, forecast, color)
  local r = piece.radius - HULL - GROOVE / 2
  gfx.circ_ex(piece.x, piece.y, r, GROOVE, Colors.NIGHT)
  if forecast.returned > 0 then
    draw_arc(piece.x, piece.y, r, TOP, forecast.returned / forecast.offered * FULL_TURN, THICKNESS, color)
  end
end

return function(leg)
  if leg.ending then return end
  local piece = leg.staff.working or Staff.would_catch(leg)
  if not (piece and piece.latched and piece.kind == "fragment") then return end

  local forecast = Fuse.forecast(leg.moon, piece)
  local color = #forecast.scars > 0 and Colors.GREEN or Colors.SILVER
  draw_reach(leg.moon, piece, forecast, color)
  draw_fit(piece, forecast, color)
end
