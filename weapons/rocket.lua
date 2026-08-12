local projectile = require("projectile")

local rocket = {}

rocket.fireRate = 1
rocket.cooldown = 0

function rocket.update(dt)
    if rocket.cooldown > 0 then
        rocket.cooldown = math.max(
            0,
            rocket.cooldown - dt
        )
    end
end

function rocket.fire(player)
    if rocket.cooldown > 0 then
        return
    end

    local spawnX = player.x + player.width
    local spawnY = player.y + player.height * 0.5

    local newProjectile = projectile.spawn(
        spawnX,
        spawnY,
        1,
        0,
        nil,
        nil,
        nil,
        nil,
        nil,
        "rocket"
    )

    if newProjectile then
        rocket.cooldown = rocket.fireRate
    end
end

function rocket.draw()
end

return rocket
