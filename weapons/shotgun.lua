local projectile = require("projectile")

local shotgun = {
    pelletCount = 8,
    spread = math.rad(40),
    pelletSpeed = 450,
    pelletLifetime = 1,
    cooldown = 0,
    fireRate = 0.8,
    damage = 20
}

function shotgun.update(dt, player, enemies, firing)
    if shotgun.cooldown > 0 then
        shotgun.cooldown = math.max(
            0,
            shotgun.cooldown - dt
        )
    end
end

function shotgun.fire(player)
    if shotgun.cooldown > 0 then
        return
    end

    local spawnX = player.x + player.width
    local spawnY = player.y + player.height * 0.5

    local centerAngle = 0

    local startAngle =
        centerAngle - shotgun.spread * 0.5

    local angleStep =
        shotgun.spread / (shotgun.pelletCount - 1)

    local pelletsSpawned = 0

    for i = 0, shotgun.pelletCount - 1 do
        local angle =
            startAngle + angleStep * i

        local directionX = math.cos(angle)
        local directionY = math.sin(angle)

        local newProjectile = projectile.spawn(
            spawnX,
            spawnY,
            directionX,
            directionY,
            shotgun.pelletSpeed,
            shotgun.pelletLifetime,
            shotgun.damage
        )

        if newProjectile then
            pelletsSpawned = pelletsSpawned + 1
        end
    end

    if pelletsSpawned > 0 then
        shotgun.cooldown = shotgun.fireRate
    end
end

function shotgun.draw(player)
end

return shotgun
