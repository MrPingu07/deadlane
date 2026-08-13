local parameters = require("parameters")

local projectile = {
    poolSize = 100,

    width = 8,
    height = 4,
    speed = 500,

    projectiles = {}
}

function projectile.load()
    for i = 1, projectile.poolSize do
        projectile.projectiles[i] = {
            x = 0,
            y = 0,
            width = projectile.width,
            height = projectile.height,

            dx = 0,
            dy = 0,
            speed = projectile.speed,
            lifetime = 0,
            offscreenTime = 0,
            damage = 0,

            active = false
        }
    end
end

function projectile.spawn(
    x,
    y,
    directionX,
    directionY,
    speed,
    lifetime,
    damage,
    width,
    height,
    type
)

    for _, currentProjectile in ipairs(projectile.projectiles) do
        if not currentProjectile.active then
            currentProjectile.x = x
            currentProjectile.y = y

            currentProjectile.previousX = x
            currentProjectile.previousY = y

            currentProjectile.dx = directionX
            currentProjectile.dy = directionY

            currentProjectile.speed = speed or projectile.speed
            currentProjectile.lifetime = lifetime or 0
            currentProjectile.offscreenTime = 0
            currentProjectile.damage = damage or 0

            currentProjectile.width =
                width or projectile.width

            currentProjectile.height =
                height or projectile.height

            currentProjectile.type = type

            currentProjectile.active = true

            return currentProjectile
        end
    end

    return nil
end

function projectile.update(dt)
    local screenWidth = parameters.width
    local screenHeight = parameters.height

    for _, currentProjectile in ipairs(projectile.projectiles) do
        if currentProjectile.active then

            -- Movement
            currentProjectile.x =
                currentProjectile.x
                + currentProjectile.dx
                * currentProjectile.speed
                * dt

            currentProjectile.y =
                currentProjectile.y
                + currentProjectile.dy
                * currentProjectile.speed
                * dt

            currentProjectile.previousX = currentProjectile.x
            currentProjectile.previousY = currentProjectile.y

            -- Lifetime
            if currentProjectile.lifetime > 0 then
                currentProjectile.lifetime =
                    currentProjectile.lifetime - dt

                if currentProjectile.lifetime <= 0 then
                    currentProjectile.active = false
                end
            end

            if currentProjectile.active then

                -- Viewport check
                local outsideViewport =
                    currentProjectile.x + currentProjectile.width < 0
                    or currentProjectile.x > screenWidth
                    or currentProjectile.y + currentProjectile.height < 0
                    or currentProjectile.y > screenHeight

                if outsideViewport then
                    currentProjectile.offscreenTime =
                        currentProjectile.offscreenTime + dt

                    if currentProjectile.offscreenTime >= 0.2 then
                        currentProjectile.active = false
                    end
                else
                    currentProjectile.offscreenTime = 0
                end
            end
        end
    end
end

function projectile.draw()
    love.graphics.setColor(1, 1, 0)

    for _, currentProjectile in ipairs(projectile.projectiles) do
        if currentProjectile.active then
            love.graphics.rectangle(
                "fill",
                currentProjectile.x,
                currentProjectile.y,
                currentProjectile.width,
                currentProjectile.height
            )
        end
    end
end

return projectile
