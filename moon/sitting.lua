-- How the rat sits down when it perches, and stands up again: which sitting frame to draw, and how
-- much higher than in flight. The sheet has the rat on its seat, half down, and upright.
local SEATED, HALF_DOWN, UPRIGHT = 0, 1, 2
local FRAME_SECONDS = 0.12
-- Where sitting down ends. From the front, the second frame is the one that looks seated.
local LAST = { up = SEATED, left = SEATED, down = HALF_DOWN, right = SEATED }

local LIFT = 7 -- puts its seat on the rim. In flight its feet are lower than its hull
-- On a slope it sits lower, in front of the Moon, or the side downhill would hang in the air.
local SEAT_HALF_WIDTH = 12
local MAX_SINK = 10

local Sitting = {}

local pilot_seen, was_perched, changed_at -- the rat last drawn, and when it last sat down or got up

local function lift_of(frame, perch)
  if frame == UPRIGHT then return 0 end
  local sink = perch and math.min(MAX_SINK, SEAT_HALF_WIDTH * math.tan(math.abs(perch.slope))) or 0
  return math.floor(LIFT - sink + 0.5)
end

-- The sitting frame of this rat now and its lift, or nil while it flies.
function Sitting.frame(pilot, facing)
  local perched = pilot.perch ~= nil
  if pilot ~= pilot_seen then
    pilot_seen, was_perched, changed_at = pilot, false, -math.huge
  end
  if perched ~= was_perched then
    was_perched, changed_at = perched, neko.elapsed
  end

  local passed = (neko.elapsed - changed_at) // FRAME_SECONDS -- frames since then
  local frame
  if perched then
    frame = math.max(LAST[facing], UPRIGHT - passed)
  else
    frame = HALF_DOWN + passed
    if frame > UPRIGHT then return nil end
  end
  frame = math.tointeger(frame)
  return frame, lift_of(frame, pilot.perch)
end

return Sitting
