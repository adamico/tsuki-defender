local Archetypes         = neko.read_json("enemies/archetypes.json").data
local Collision          = require("physics.collision")
local Enemy              = require("entities.enemy")
local Entity             = require("entities.entity")
local Gun                = require("entities.gun")
local Player             = require("entities.player")
local Tsuki              = require("entities.tsuki")

local P_SIZE             = Player.SIZE
local P_MAX_SPEED        = Player.MAX_SPEED
local P_THRUST           = Player.THRUST
local C_IMPACT_THRESHOLD = Collision.IMPACT_THRESHOLD
local G_FIELD_SPEED      = Gun.FIELD_SPEED
local E_PLUCK_K          = Enemy.PLUCK_K
local E_CRUSH_K          = Enemy.CRUSH_K
local T_INTEGRITY        = Tsuki.MAX_INTEGRITY
local T_GRAV_REACH       = Tsuki.GRAV_REACH
local T_GRAV_CEIL        = Tsuki.GRAV_CEIL
local T_RADIUS           = Tsuki.RADIUS
local PLUCK_CEIL         = (Enemy.BITE_INT_K / Enemy.PLUCK_K) * Entity.REF_AREA

local Balance            = {}

local function mass(a)
  return a.size_P ^ 2 * a.density
end

local function v_burst(a)
  return math.sqrt(2 * C_IMPACT_THRESHOLD / mass(a))
end

local function entry_sup(a)
  return a.entry_k[3] * v_burst(a)
end

local function assert_invariant(ok, tag, name, got, bound)
  assert(ok, string.format("balance violated: %s violated by '%s' (%.2f vs %.2f)",
    tag, name, got, bound))
end

function Balance.check()
  local turn_radius = (P_MAX_SPEED ^ 2) / P_THRUST
  local corridor = math.min(ARENA_W, ARENA_H) / 2 - T_RADIUS
  assert_invariant(corridor >= turn_radius + P_SIZE,
    "inv 6: annulus must fit the player's tightest turn at max speed",
    "arena", corridor, turn_radius + P_SIZE)

  assert_invariant(T_GRAV_REACH > T_RADIUS,
    "inv 7: arena must contain the moon's field", "tsuki",
    T_GRAV_REACH, T_RADIUS)

  assert_invariant(Gun.FLING_SPEED <= G_FIELD_SPEED,
    "inv 2a: beam cannot deliver more than the field speed bound", "gun",
    Gun.FLING_SPEED, G_FIELD_SPEED)

  local pest_vburst = v_burst(Archetypes.pest)
  assert_invariant(pest_vburst > G_FIELD_SPEED,
    "inv 2b: pest is the one non convertible body (vburst > G_FIELD_SPEED)", "pest",
    pest_vburst, G_FIELD_SPEED)

  assert_invariant(E_PLUCK_K < E_CRUSH_K,
    "inv 5: pluck must be cheaper than crush", "-", E_PLUCK_K, E_CRUSH_K)

  for name, a in pairs(Archetypes) do
    local vburst = v_burst(a)

    if a.entry_k[2] < 1 then
      local reached = math.sqrt(entry_sup(a) ^ 2 + T_GRAV_CEIL ^ 2)
      assert_invariant(reached < vburst, "inv1: slow bodies must not self-burst under gravity",
        name, reached, vburst)
    else
      assert_invariant(a.entry_k[1] > 1,
        "inv 8: fast bodies must burst at every roll (entry_k inf > 1)",
        name, a.entry_k[1], 1)
    end

    local sd = (a.size_P * P_SIZE) * a.density
    assert_invariant(sd < PLUCK_CEIL,
      "inv 3: free-pluck ceiling — size(px) * density < PLUCK_CEIL",
      name, sd, PLUCK_CEIL)

    local crush = E_CRUSH_K * mass(a)
    assert_invariant(crush < T_INTEGRITY,
      "inv 4: no single panic-crush is instant loss",
      name, crush, T_INTEGRITY)
  end
end

return Balance
