local roadLines = require("roadlines")
local enemy = require("enemy")

local explosion = {}

explosion.explosions = {}
explosion.maxExplosions = 50

explosion.duration = 0.5
explosion.maxRadius = 60

explosion.damage = 10
explosion.damageInterval = 0.05

function explosion.load()
    explosion.explosions = {}

    for i = 1, explosion.maxExplosions do
        explosion.explosions[i] = {
            active = false,
            x = 0,
            y = 0,
            radius = 0,
            timer = 0,
            damageTimer = 0,
            velocityX = 0
        }
    end
end

function explosion.spawn(x, y, velocityX)
    for _, currentExplosion in ipairs(explosion.explosions) do
        if not currentExplosion.active then
            currentExplosion.x = x
            currentExplosion.y = y
            currentExplosion.radius = 0
            currentExplosion.timer = 0
            currentExplosion.damageTimer = 0
            currentExplosion.velocityX = 0
            currentExplosion.velocityX = velocityX or 0
            currentExplosion.active = true

            return currentExplosion
        end
    end

    return nil
end

function explosion.update(dt)
    for _, currentExplosion in ipairs(explosion.explosions) do
        if currentExplosion.active then

            currentExplosion.x = currentExplosion.x + currentExplosion.velocityX * dt

            currentExplosion.timer =
                currentExplosion.timer + dt

            local progress =
                currentExplosion.timer / explosion.duration

            currentExplosion.radius =
                explosion.maxRadius * progress

            currentExplosion.damageTimer =
                currentExplosion.damageTimer + dt

            if currentExplosion.damageTimer >= explosion.damageInterval then

                currentExplosion.damageTimer =
                    currentExplosion.damageTimer -
                    explosion.damageInterval

                for i = #enemy.enemies, 1, -1 do
                    local currentEnemy = enemy.enemies[i]

                    local enemyCenterX =
                        currentEnemy.x +
                        currentEnemy.width * 0.5

                    local enemyCenterY =
                        currentEnemy.y +
                        currentEnemy.height * 0.5

                    local dx =
                        enemyCenterX -
                        currentExplosion.x

                    local dy =
                        enemyCenterY -
                        currentExplosion.y

                    local distance =
                        math.sqrt(
                            dx * dx +
                            dy * dy
                        )

                    if distance <= currentExplosion.radius then
                        enemy.takeDamage(
                            currentEnemy,
                            explosion.damage
                        )

                        if currentEnemy.health <= 0 then
                            table.remove(
                                enemy.enemies,
                                i
                            )
                        end
                    end
                end
            end

            if currentExplosion.timer >= explosion.duration then
                currentExplosion.active = false
            end
        end
    end
end

function explosion.draw()
    for _, currentExplosion in ipairs(explosion.explosions) do
        if currentExplosion.active then
            love.graphics.setColor(1, 0.2, 0.05)
            love.graphics.circle(
                "fill",
                currentExplosion.x,
                currentExplosion.y,
                currentExplosion.radius
            )

            love.graphics.line(
                currentExplosion.x - 50,
                currentExplosion.y,
                currentExplosion.x + 50,
                currentExplosion.y
            )

            love.graphics.line(
                currentExplosion.x,
                currentExplosion.y - 50,
                currentExplosion.x,
                currentExplosion.y + 50
            )


        end
    end

    love.graphics.setColor(1, 1, 1)
end

return explosion
