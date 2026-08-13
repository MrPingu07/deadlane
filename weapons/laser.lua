local parameters = require("parameters")
local enemy = require("enemy")

local laser = {
    damage = 5,
    tickRate = 0.05,

    damageTimer = 0,

    active = false,
    endX = 0,
    endY = 0,
    hitEnemy = nil
}

function laser.update(dt, player, enemies, firing)
    laser.active = false
    laser.hitEnemy = nil

    if not firing then
        laser.damageTimer = 0
        return
    end

    local startX = player.x + player.width
    local beamY = player.y + player.height * 0.5

    local closestEnemy = nil
    local closestX = math.huge

    for _, currentEnemy in ipairs(enemies) do
        local hitsY =
            beamY >= currentEnemy.y
            and beamY <= currentEnemy.y + currentEnemy.height

        local isAhead =
            currentEnemy.x + currentEnemy.width >= startX

        if hitsY and isAhead then
            if currentEnemy.x < closestX then
                closestX = currentEnemy.x
                closestEnemy = currentEnemy
            end
        end
    end

    laser.active = true

    if closestEnemy then
        laser.endX = closestEnemy.x
        laser.endY = beamY
        laser.hitEnemy = closestEnemy
    else
        laser.endX = parameters.width
        laser.endY = beamY
    end

    -- Damage timer
    laser.damageTimer = laser.damageTimer + dt

    while laser.damageTimer >= laser.tickRate do
        laser.damageTimer =
            laser.damageTimer - laser.tickRate

        if laser.hitEnemy then
        enemy.takeDamage(
            laser.hitEnemy,
            laser.damage
        )

        if laser.hitEnemy.health <= 0 then
            for i = #enemies, 1, -1 do
                if enemies[i] == laser.hitEnemy then
                    table.remove(enemies, i)
                    break
                end
            end

            laser.hitEnemy = nil
            laser.active = false
        end
    end
    end
end

function laser.fire(player)
    -- El láser se mantiene mediante update().
end

function laser.draw(player)
    if not laser.active then
        return
    end

    local startX = player.x + player.width
    local startY = player.y + player.height * 0.5

    love.graphics.setColor(1, 0, 0)

    love.graphics.rectangle(
        "fill",
        startX,
        startY - 2,
        laser.endX - startX,
        4
    )
end

return laser
