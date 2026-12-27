-- The simulation advances in whole 1/60 s steps, but the display refreshes on its own beat: a
-- frame can hold no step, or two. Bodies are drawn between their places in the last two
-- steps, so they move evenly at any refresh rate, up to one step late.
local Motion = {}

local FIELDS = { "x", "y", "cx", "cy", "range" }

-- The gun follows the ship but isn't an entity.
local function each_body(state, fn)
  for _, e in ipairs(state.entities or {}) do
    fn(e)
    if e.gun then fn(e.gun) end
  end
end

local function remember(body)
  local last = body.last or {}
  for _, f in ipairs(FIELDS) do last[f] = body[f] end
  body.last = last
end

-- Call before each fixed step.
function Motion.remember(state)
  each_body(state, remember)
end

-- Runs `draw` with every body moved to where it is `progress` (0 to 1) of the way through its
-- last step, then puts each one back. A body that has not had a step yet stays where it is.
function Motion.draw_between(state, progress, draw)
  local moved = {}
  each_body(state, function(body)
    local last = body.last
    if not last then return end

    local real = {}
    for _, f in ipairs(FIELDS) do
      real[f] = body[f]
      -- the gun has no centre until its first update
      if last[f] then body[f] = last[f] + (body[f] - last[f]) * progress end
    end
    moved[#moved + 1] = { body = body, real = real }
  end)

  draw()

  for _, m in ipairs(moved) do
    for _, f in ipairs(FIELDS) do m.body[f] = m.real[f] end
  end
end

return Motion
