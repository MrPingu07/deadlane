local parameters = require("parameters")

local player = {
    x = 100,
    y = 300,
    width = 50,
    height = 25,
    speed = 200,
    knockbackX = 0,
    knockbackY = 0,
    knockbackForce = 500,
    knockbackDecay = 8,
    collisionCooldown = 0
}

function player.update(dt)

--- Collision Cooldown
    player.collisionCooldown = math.max(
    0,
    player.collisionCooldown - dt
)
---

    local moveX = 0
local moveY = 0

if love.keyboard.isDown("d") then
    moveX = moveX + 1
end

if love.keyboard.isDown("a") then
    moveX = moveX - 1
end

if love.keyboard.isDown("s") then
    moveY = moveY + 1
end

if love.keyboard.isDown("w") then
    moveY = moveY - 1
end

local magnitude = math.sqrt(moveX * moveX + moveY * moveY)

if magnitude > 0 then
    moveX = moveX / magnitude
    moveY = moveY / magnitude

    player.x = player.x + moveX * player.speed * dt
    player.y = player.y + moveY * player.speed * dt
end

    --Knockback
    player.x = player.x + player.knockbackX * dt
    player.y = player.y + player.knockbackY * dt
    player.knockbackX = player.knockbackX * math.exp(-player.knockbackDecay * dt)
    player.knockbackY = player.knockbackY * math.exp(-player.knockbackDecay * dt)

    -- X boundaries
    if player.x < 0 then
        player.x = 0
    elseif player.x > parameters.width - player.width then
        player.x = parameters.width - player.width
    end

    -- Y boundaries
    local margin = parameters.height * 0.1

    if player.y < margin then
        player.y = margin
    elseif player.y >
        parameters.height - margin - player.height then

        player.y =
            parameters.height -
            margin -
            player.height
    end
end

function player.draw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle(
        "fill",
        player.x,
        player.y,
        player.width,
        player.height
    )
end

return player
