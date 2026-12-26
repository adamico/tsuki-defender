local ParticleManager = {}

function ParticleManager.explosion(x, y, num, opts)
  num = num or 12
  opts = opts or {}
  local angle_range = { 0, 360 }
  if opts.angle then
    local spread = opts.spread or 45
    angle_range = { opts.angle + spread, opts.angle - spread }
  end
  ParticleManager.spawn(x, y, {
    num = num,
    colors = opts.colors or { Colors.WHITE, Colors.YELLOW, Colors.RED, Colors.ORANGE, Colors.PEACH },
    speed_range = opts.speed_range or { 60, 90 },
    angle_range = angle_range,
    lifetime_range = opts.lifetime_range or { 0.2, 0.8 },
    radius_range = opts.radius_range or { 6, 12 },
  })
end

function ParticleManager.disintegrate(x, y, nx, ny, num)
  num = num or 14
  local angle = math.deg(math.atan(ny, nx)) -- outward normal (tsuki->enemy)
  ParticleManager.spawn(x, y, {
    num = num,
    colors = { Colors.RED, Colors.ORANGE, Colors.PEACH },
    speed_range = { 70, 120 },
    angle_range = { angle + 70, angle - 70 }, -- wide fan hugging the surface
    lifetime_range = { 0.15, 0.4 },           -- short, snappy
    radius_range = { 1, 3 },
  })
end

function ParticleManager.exhaust(x, y, angle, num)
  num = num or 3
  ParticleManager.spawn(x, y, {
    num = num,
    colors = { Colors.WHITE, Colors.SILVER, Colors.GRAY, Colors.SHADOW },
    speed_range = { 90, 150 },
    angle_range = { angle + 10, angle - 10 },
    lifetime_range = { 0.2, 0.8 },
    radius_range = { 1, 2 },
  })
end

function ParticleManager.hot_trail(x, y, angle, num)
  num = num or 4

  ParticleManager.spawn(x, y, {
    num = num,
    colors = { Colors.RED, Colors.ORANGE, Colors.PEACH },
    speed_range = { 90, 150 },
    angle_range = { angle + 2, angle - 2 },
    lifetime_range = { 0.2, 0.8 },
    radius_range = { 1, 1 },
  })
end

function ParticleManager.bounce(x, y, num)
  num = num or 6
  ParticleManager.spawn(x, y, {
    num = num,
    colors = { Colors.WHITE, Colors.SILVER, Colors.GRAY, Colors.CYAN },
    speed_range = { 60, 90 },
    angle_range = { 0, 360 },
    lifetime_range = { 0.2, 0.8 },
    radius_range = { 2, 4 },
  })
end

function ParticleManager.bite(x, y, num)
  num = num or 4
  ParticleManager.spawn(x, y, {
    num = num,
    colors = { Colors.RED, Colors.ORANGE, Colors.PEACH },
    speed_range = { 60, 90 },
    angle_range = { 0, 360 },
    lifetime_range = { 0.2, 0.8 },
    radius_range = { 2, 4 },
  })
end

function ParticleManager.spawn(x, y, opts)
  for i = 1, opts.num do
    local angle_start = opts.angle_range[1]
    local angle_end = opts.angle_range[2] or angle_start
    local angle_rand = 0
    if angle_start ~= angle_end then
      angle_rand = math.random() / 2
      if math.random() < 0.5 then
        angle_rand = angle_rand * (-1)
      end
    end
    local lifetime = math.random() * (opts.lifetime_range[2] - opts.lifetime_range[1]) + opts.lifetime_range[1]

    table.insert(State.particles, {
      angle = angle_rand + math.rad(angle_start + (i * ((angle_end - angle_start) / opts.num))),
      color = opts.colors[math.random(1, #opts.colors)],
      speed = math.random(opts.speed_range[1], opts.speed_range[2]),
      r = math.random(opts.radius_range[1], opts.radius_range[2]),
      lifetime = lifetime,
      life = lifetime,
      x = x,
      y = y,
    })
  end
end

function ParticleManager.update(dt)
  for i = #State.particles, 1, -1 do
    local particle = State.particles[i]
    particle.life = particle.life - (dt)

    if particle.life > 0 then
      particle.x = particle.x + (math.cos(particle.angle) * particle.speed * dt)
      particle.y = particle.y + (math.sin(particle.angle) * particle.speed * dt)
    else
      table.remove(State.particles, i)
    end
  end
end

function ParticleManager.draw()
  for _, particle in ipairs(State.particles) do
    local r = particle.r * (particle.life / particle.lifetime)
    if r >= 0.5 then
      gfx.circ_fill(particle.x, particle.y, r, particle.color)
    end
  end
end

return ParticleManager
