-- What every body has. x, y is its centre.
local Body = {}

function Body.new(fields)
  return {
    kind = fields.kind,
    x = fields.x,
    y = fields.y,
    vel = { x = fields.vx or 0, y = fields.vy or 0 },
    force = { x = 0, y = 0 },
    mass = fields.mass,
    radius = fields.radius,
    static = false, -- whether contact can't move it
    latched = false,
    latch_cd = 0, -- seconds before it can latch
    work = 0, -- while latched, the share done of the job the beam last did on it
    fling_cd = 0, -- seconds before the staff can catch it
    touched = false, -- whether the beam has ever landed on it
    slip_cd = 0, -- seconds in which it passes through other bodies
    integrity = 0, -- what it is made of, if it is a piece of the Moon
    eaten = 0, -- the integrity it has taken from the Moon
    carrying = 0, -- the integrity of the piece it has stolen
    fleeing = nil, -- while it runs with that piece, the direction it runs in
    score_value = 0,
  }
end

return Body
