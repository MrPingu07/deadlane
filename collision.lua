local collision = {}

function collision.check(player, enemy)
    return player.x < enemy.x + enemy.width
       and player.x + player.width > enemy.x
       and player.y < enemy.y + enemy.height
       and player.y + player.height > enemy.y
end

function collision.getKnockbackDirection(player, enemy)
    local playerCenterX = player.x + player.width * 0.5
    local playerCenterY = player.y + player.height * 0.5

    local enemyCenterX = enemy.x + enemy.width * 0.5
    local enemyCenterY = enemy.y + enemy.height * 0.5

    local directionX = playerCenterX - enemyCenterX
    local directionY = playerCenterY - enemyCenterY

    local magnitude = math.sqrt(
        directionX * directionX +
        directionY * directionY
    )

    if magnitude == 0 then
        return 0, 0
    end

    directionX = directionX / magnitude
    directionY = directionY / magnitude

    return directionX, directionY
end

function collision.getProjectileImpactPoint(projectile, target)
    local startX = projectile.previousX
    local startY = projectile.previousY

    local endX = projectile.x
    local endY = projectile.y

    local impactX = endX
    local impactY = endY

    if projectile.dx > 0 then
        local distance = target.x - startX
        local movement = endX - startX

        if movement ~= 0 then
            local t = distance / movement

            impactX =
                startX +
                (endX - startX) * t

            impactY =
                startY +
                (endY - startY) * t
        end

    elseif projectile.dx < 0 then
        local distance =
            target.x + target.width - startX

        local movement = endX - startX

        if movement ~= 0 then
            local t = distance / movement

            impactX =
                startX +
                (endX - startX) * t

            impactY =
                startY +
                (endY - startY) * t
        end
    end

    return impactX, impactY
end

return collision
