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

return collision
