local game = {}

local player = require("player")
local road = require("road")
local roadLines = require("roadlines")
local sky = require("sky")
local enemy = require("enemy")
local collision = require("collision")
local projectile = require("projectile")
local inventory = require("inventory")
local explosion = require("explosion")

function game.load()
    roadLines.load()
    projectile.load()
    inventory.load()
    explosion.load()
end

function game.keypressed(key)
    if key == "q" then
        inventory.next()
    end
end

local attackWasDown = false

function game.update(dt)
    player.update(dt)
    roadLines.update(dt)
    enemy.update(dt)
    projectile.update(dt)
    explosion.update(dt)

    -- Current weapon
    local attackDown = love.keyboard.isDown("space")
    local attackPressed = attackDown and not attackWasDown

    local currentWeapon = inventory.getCurrentWeapon()

    currentWeapon.update(
        dt,
        player,
        enemy.enemies,
        attackDown,
        attackPressed
    )

    if attackPressed then
        currentWeapon.fire(player)
        end

        attackWasDown = attackDown

-- Projectile vs enemy collisions
for _, currentProjectile in ipairs(projectile.projectiles) do
    if currentProjectile.active then

        for i = #enemy.enemies, 1, -1 do
            local currentEnemy = enemy.enemies[i]

            if collision.check(
                currentProjectile,
                currentEnemy
            ) then

            if currentProjectile.type == "rocket" then

                local impactX, impactY =
                    collision.getProjectileImpactPoint(
                        currentProjectile,
                        currentEnemy
                    )

                explosion.spawn( impactX, impactY, -currentEnemy.speed )
                else

                    enemy.takeDamage(
                        currentEnemy,
                        currentProjectile.damage
                    )

                    if currentEnemy.health <= 0 then
                        table.remove(
                            enemy.enemies,
                            i
                        )
                    end

                end

                currentProjectile.active = false

                break
            end
        end
    end
end


    -- Player vs enemy collisions
    for i = #enemy.enemies, 1, -1 do
        local currentEnemy = enemy.enemies[i]

        if player.collisionCooldown <= 0
            and collision.check(player, currentEnemy) then

            local directionX, directionY =
                collision.getKnockbackDirection(
                    player,
                    currentEnemy
                )

            player.knockbackX =
                directionX * player.knockbackForce

            player.knockbackY =
                directionY * player.knockbackForce

            player.collisionCooldown = 1

            table.remove(enemy.enemies, i)
        end
    end
end

function game.draw()
    sky.draw()
    road.draw()
    roadLines.draw()
    enemy.draw()
    player.draw()
    explosion.draw()

    local currentWeapon = inventory.getCurrentWeapon()

    currentWeapon.draw(player)

    projectile.draw()

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("WASD: move", 20, 20)
end

return game
