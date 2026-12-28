-- Where the Moon was hurt, and how badly: for each segment of its ring, the integrity lost there.
-- A ledger and not terrain, so nothing that decides what a contact does reads it (ADR 0017).
local LIT = "lit"
local FULL_TURN = 2 * math.pi

local TRACE = 1e-9 -- a depth this small is what rounding left of nothing

local Scars = {}
Scars.__index = Scars

-- `ring` is the Moon's surface, and `radius` its size.
function Scars.new(ring, radius)
  local depths = {}
  for i = 1, #ring do depths[i] = 0 end
  return setmetatable({ ring = ring, radius = radius, depths = depths }, Scars)
end

-- How many segments to go from `place`, forwards or (below 0) backwards round the ring, to the first
-- one that `accept(segment)` takes. nil if there is none.
function Scars:offset_to(place, accept)
  local count = #self.depths
  for away = 0, count // 2 do
    if accept(math.floor(place - away) % count + 1) then return -away end
    if accept(math.floor(place + away) % count + 1) then return away end
  end
end

function Scars:place_of(bearing)
  return bearing / FULL_TURN * #self.depths
end

-- How an amount is spread over a scar as wide as a body of this radius: a list of segments, each
-- with its share. The deepest is in the middle, and only lit surface gets any. A body can touch the
-- lit side and slide off it as it sinks: its scar is then at the end of the lit side.
function Scars:spread(bearing, body_radius)
  local count = #self.ring
  local place = self:place_of(bearing)
  local middle = place + self:offset_to(place, function(segment) return self.ring[segment] == LIT end)
  local half = body_radius / self.radius / FULL_TURN * count
  local spread, sum = {}, 0
  for i = math.ceil(middle - half - 0.5), math.floor(middle + half - 0.5) do
    local segment = i % count + 1
    local off = (i + 0.5 - middle) / half
    local share = math.sqrt(math.max(0, 1 - off * off))
    if self.ring[segment] == LIT and share > 0 then
      spread[#spread + 1] = { segment = segment, share = share }
      sum = sum + share
    end
  end
  for _, part in ipairs(spread) do part.share = part.share / sum end
  return spread
end

-- Records integrity lost at this bearing to a body of this radius.
function Scars:cut(bearing, body_radius, amount)
  for _, part in ipairs(self:spread(bearing, body_radius)) do
    self.depths[part.segment] = self.depths[part.segment] + amount * part.share
  end
end

function Scars:lower(segment, amount)
  local depth = self.depths[segment] - amount
  self.depths[segment] = depth > TRACE and depth or 0
end

-- Every scar that can be closed, as { segments, depth }: an unbroken run of lit segments that lost
-- something, and all that they lost. A scar the soft arc has moved off can't be.
function Scars:all()
  local depths, count = self.depths, #self.depths
  local scars = {}
  local function is_open(segment) return depths[segment] > 0 and self.ring[segment] == LIT end
  local function follow(first)
    local scar = { segments = {}, depth = 0 }
    for i = first, first + count - 1 do
      local segment = (i - 1) % count + 1
      if not is_open(segment) then break end
      scar.segments[#scar.segments + 1] = segment
      scar.depth = scar.depth + depths[segment]
    end
    scars[#scars + 1] = scar
  end

  for i = 1, count do
    if is_open(i) and not is_open((i - 2) % count + 1) then follow(i) end
  end
  if #scars == 0 and is_open(1) then follow(1) end -- all the way round
  return scars
end

-- The scars whose nearest edge is at most `reach` radians round the ring from this bearing, either
-- way. The nearest comes first. Each is as in `all`, with `away` too: how far that edge is, in
-- radians, and 0 if the bearing is on the scar.
function Scars:near(bearing, reach)
  local count = #self.depths
  local place = self:place_of(bearing)
  local found = {}
  for _, scar in ipairs(self:all()) do
    local width = #scar.segments
    local past = (place - (scar.segments[1] - 1)) % count -- from where the scar starts
    scar.away = past <= width and 0 or math.min(past - width, count - past) / count * FULL_TURN
    if scar.away <= reach then found[#found + 1] = scar end
  end
  table.sort(found, function(a, b)
    if a.away ~= b.away then return a.away < b.away end
    return a.segments[1] < b.segments[1]
  end)
  return found
end

-- Closes these scars by this much, one after the other. Each gets shallower as a whole, and doesn't
-- close from one side. Returns what they had no room for.
function Scars:fill(scars, amount)
  for _, scar in ipairs(scars) do
    if amount <= TRACE then return 0 end
    local filled = math.min(scar.depth, amount)
    for _, segment in ipairs(scar.segments) do
      self:lower(segment, filled / scar.depth * self.depths[segment])
    end
    amount = amount - filled
  end
  return amount > TRACE and amount or 0
end

-- Undoes a cut of the same bearing, body and amount. What is no longer there to close, because
-- something else has filled it, goes to the nearest scars, however far. Returns how much was closed.
function Scars:uncut(bearing, body_radius, amount)
  local left = amount
  for _, part in ipairs(self:spread(bearing, body_radius)) do
    local closed = math.min(self.depths[part.segment], amount * part.share)
    self:lower(part.segment, closed)
    left = left - closed
  end
  if left <= TRACE then return amount end
  return amount - self:fill(self:near(bearing, math.huge), left)
end

return Scars
