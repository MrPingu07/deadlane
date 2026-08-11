local projectile = require("projectile")

local semiauto = {
    fireRate = 0.2,
    cooldown = 0,
    damage = 34
}

function semiauto.update(dt, player, enemies, firing)
    if semiauto.cooldown > 0 then
        semiauto.cooldown = math.max(
            0,
            semiauto.cooldown - dt
        )
    end
end

function semiauto.fire(player)
    if semiauto.cooldown > 0 then
        return
    end

    local spawnX = player.x + player.width
    local spawnY = player.y + player.height * 0.5

    local newProjectile =
        projectile.spawn(
            spawnX,
            spawnY,
            1,
            0,
            nil,
            nil,
            semiauto.damage
        )

    if newProjectile then
        semiauto.cooldown = semiauto.fireRate
    end
end

function semiauto.draw(player)
end

return semiauto
