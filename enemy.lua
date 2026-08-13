local parameters = require("parameters")

local enemy = {
    width = 50,
    height = 25,

    minSpeed = 150,
    maxSpeed = 350,

    spawnTimer = 0,
    spawnInterval = 1,

    enemies = {}
}

local function isValidSpawnY(y)
    local minDistanceY = 50

    for _, currentEnemy in ipairs(enemy.enemies) do
        if math.abs(y - currentEnemy.y) < minDistanceY then
            return false
        end
    end

    return true
end

local function getSpawnY()
    local screenHeight = parameters.height
    local margin = screenHeight * 0.1

    local minY = margin
    local maxY = screenHeight - margin - enemy.height

    -- Original random position
    local candidateY = math.random(
        math.floor(minY),
        math.floor(maxY)
    )

    -- The original position is valid
    if isValidSpawnY(candidateY) then
        return candidateY
    end

    -- Search for the closest valid position
    local maxDistance = math.max(
        candidateY - minY,
        maxY - candidateY
    )

    for distance = 1, math.ceil(maxDistance) do

        -- Search downward
        local lowerY = candidateY - distance

        if lowerY >= minY and isValidSpawnY(lowerY) then
            return lowerY
        end

        -- Search upward
        local upperY = candidateY + distance

        if upperY <= maxY and isValidSpawnY(upperY) then
            return upperY
        end
    end

    -- No valid position available
    return nil
end

function enemy.spawn()
    local screenWidth = parameters.width

    local spawnY = getSpawnY()

    if not spawnY then
        return
    end

    local newEnemy = {
        x = screenWidth + math.random(50, 300),
        y = spawnY,

        width = enemy.width,
        height = enemy.height,

        speed = math.random(
            enemy.minSpeed,
            enemy.maxSpeed
        ),

        health = 100
    }

    table.insert(enemy.enemies, newEnemy)
end

function enemy.update(dt)
    enemy.spawnTimer = enemy.spawnTimer + dt

    if enemy.spawnTimer >= enemy.spawnInterval then
        enemy.spawnTimer = 0
        enemy.spawn()
    end

    for i = #enemy.enemies, 1, -1 do
        local currentEnemy = enemy.enemies[i]

        -- Move left
        currentEnemy.x = currentEnemy.x - currentEnemy.speed * dt

        -- Remove when completely outside the screen
        if currentEnemy.x + currentEnemy.width < 0 then
            table.remove(enemy.enemies, i)
        end
    end
end

function enemy.takeDamage(currentEnemy, damage)
    currentEnemy.health = math.max(
        0,
        currentEnemy.health - damage
    )
end

function enemy.draw()
    love.graphics.setColor(1, 0, 0)

    for _, currentEnemy in ipairs(enemy.enemies) do
        love.graphics.rectangle(
            "fill",
            currentEnemy.x,
            currentEnemy.y,
            currentEnemy.width,
            currentEnemy.height
        )

        love.graphics.setColor(1, 1, 1)

        love.graphics.print(
            currentEnemy.health,
            currentEnemy.x,
            currentEnemy.y - 20
        )

        love.graphics.setColor(1, 0, 0)
    end
end

return enemy
