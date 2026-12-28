-- The Moon leg's tuning numbers, written as DragonRuby has them, for a board 720 px wide. This
-- board is 640, so whatever is measured in pixels is converted here and nowhere else:
--
--   length(n)  lengths, speeds, accelerations, and a force on a unit mass
--   energy(n)  energies
--   bare       masses, times, ratios, angles, and rates such as the servo's gains
--
-- A wrong conversion shows only when bodies touch (ADR 0007). Speeds are px/s.
local Freeze = require("sim.freeze")

local function length(n) return n * 640 / 720 end
local function energy(n) return n * 640 * 640 / (720 * 720) end

local ARENA_SIDE = 720
local MOON_RADIUS = 176 -- tools/make_moon_texture.py has it too: run `just moon-texture` after a change
local RAT_HULL = 18
local RAT_REFERENCE_HULL = 32 -- a rat this wide would weigh 1
local RAT_SPEED = 300
local RAT_TURN = 90 -- the radius a rat that weighs 1 turns in at full speed
local RAT_THRUST = RAT_SPEED ^ 2 / RAT_TURN

return Freeze.deep({
  STEP = 1 / 60,

  journey = {
    integrity_bonus = 50, -- score for each point of integrity left on a win
  },

  arena = { side = length(ARENA_SIDE) },

  moon = {
    radius = length(MOON_RADIUS),
    band = length(20),
    grav_ceil = length(0.29 * RAT_SPEED),
    start_integrity = 100,
    eat_seconds = 30, -- how long one latched invader takes to eat a whole Moon
  },

  drift = { -- in the pause between two waves
    warning_seconds = 1, -- before the soft arc starts to move
    slide_seconds = 2,
  },

  rat = {
    radius = length(RAT_HULL) / 2,
    mass = (RAT_HULL / RAT_REFERENCE_HULL) ^ 2,
    max_speed = length(RAT_SPEED),
    thrust = length(RAT_THRUST),
    spawn_x = length(32),
    lean_gain = 0.15, -- share of the gap to a course's speed closed in one step, speeding up
    ease_gain = 0.10, -- and slowing down
    start_health = 100,
    max_damage = 40,
    invulnerable_seconds = 1,
    -- Seconds until it is in play, and until the waves start: when its spawn effect
    -- (vfx/spawn_effect.lua) is fully open, and when it is over.
    spawn_in = { pilot = 0.5, waves = 0.75 },
  },

  perch = { -- the rat at rest on top of the Moon
    gentle_speed = length(78.75), -- 70 px/s here. A fall with the motor off lands at 66 at most
    half_width = math.rad(45), -- of the top, to each side
    into_moon = math.rad(60), -- how far off straight in a move still counts as into the Moon
    cooldown = 0.4, -- before it can perch again
  },

  contact = {
    elastic = 1, -- off the Moon
    lossy = 0.6, -- between two bodies
    hot_energy = energy(88000),
    burst_energy = energy(6000), -- per unit of the target's mass
    excess_cost = 13.2, -- integrity or health lost for each hot_energy above the first
  },

  staff = {
    reach = length(2 * MOON_RADIUS),
    least_range = length(3 * RAT_HULL),
    dead_circle = length(10),
    cursor_gap = length(3 * RAT_HULL), -- how near the rat can fly to the mouse's cursor before it pushes it
    stick_turn_rate = 3 * math.pi,
    beam_width = length(RAT_HULL / 2),
    push_speed = length(400),
    pull_speed = length(200),
    parking_gap = length(RAT_HULL),
    fling_cooldown = 0.4,
    grip_force = length(1.5 * RAT_THRUST),
    servo_stiffness = 80, -- 1/s2, not a length
    servo_damping = 20,   -- 1/s, not a length

    -- Where the rat's drawing puts the crystal, and so where the beam starts. In pixels of that
    -- drawing, which is never scaled, so they aren't converted.
    pose = {
      drawing_y = -13,              -- the drawing's centre, from the hull's
      notch = { x = 6, y = 12.5 },  -- where the staff is held, from the drawing's centre
      crystal_arm = 17.5,           -- from the notch to the crystal
      -- How far the notch moves for each way the rat faces. Thrusting has one place for all of
      -- them, or a lit beam would jump as the rat turned.
      idle_steps = {
        up = { x = 6, y = 0 },
        left = { x = -13, y = 3 },
        down = { x = -18, y = 2 },
        right = { x = -13, y = 3 },
      },
      thrust_step = { x = -8, y = 0 },
    },

    -- How far past a diagonal the aim has to go before the rat turns, as the gap between the two
    -- parts of a heading. A shaking hand on the diagonal would flip it every step.
    turn_margin = 0.06,
  },

  invader = {
    hull = length(48), -- of size 1
    latch_cooldown = 0.5,
    full_bite = 8,
    flee_speed = length(90),
    flee_hot_share = 0.8, -- and never above this share of its hot speed
    flee_gravities = 1.5,
  },

  work = {
    pluck_seconds = 0.8,
    crush_seconds = 0.75,
    fuse_seconds = 1.5,
    lift_seconds = 0.5,
    pluck_drift = length(60),
    fuse_return = 0.75,
    fuse_reach = 2, -- along the rim, each way, in radii of the piece
    spall_speed = length(40), -- how fast a piece pops off, well below hot
  },

  fragment = {
    density = 6,
    shed_size = 1.3, -- of the striker's hull
    min_radius = length(7.5),
    max_radius = length(19.5),
    shed_speed = length(90),
    crush_hot_share = 1.05, -- how fast a crush spits a piece out, of its hot speed
    stolen_radius = length(1.5), -- per point of integrity carried
    freed_speed = 0.3,           -- of the thief's
  },
})
