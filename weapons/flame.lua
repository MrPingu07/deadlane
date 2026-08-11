local projectile = require("projectile")

local flame = {
    particleCount = 4,

    minSpeed = 300,
    maxSpeed = 500,

    minSpread = -125,
    maxSpread = 125,

    minSize = 5,
    maxSize = 10,

    particleLifetime = 0.5,

    damage = 5,

    fireRate = 0.05,
    cooldown = 0
}

function flame.update(dt, player, enemies, firing)
    if flame.cooldown > 0 then
        flame.cooldown = math.max(
            0,
            flame.cooldown - dt
        )
    end

    if firing then
        flame.fire(player)
    end
end

function flame.fire(player)

    if flame.cooldown > 0 then
        return
    end

    local spawnX =
        player.x + player.width

    local spawnY =
        player.y + player.height * 0.5

    for i = 1, flame.particleCount do

        local speed = math.random(
            flame.minSpeed,
            flame.maxSpeed
        )

        local spread = math.random(
            flame.minSpread,
            flame.maxSpread
        )

        local directionX = 1
        local directionY =
            spread / speed

        local magnitude = math.sqrt(
            directionX * directionX +
            directionY * directionY
        )

        directionX =
            directionX / magnitude

        directionY =
            directionY / magnitude

        local size = math.random(
            flame.minSize,
            flame.maxSize
        )

        projectile.spawn(
            spawnX,
            spawnY,
            directionX,
            directionY,
            speed,
            flame.particleLifetime,
            flame.damage,
            size,
            size
        )
    end

    flame.cooldown =
        flame.fireRate
end

function flame.draw(player)
end

return flame
