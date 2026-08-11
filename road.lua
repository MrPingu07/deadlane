local road = {}

function road.draw()
    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()

    local margin = screenHeight * 0.1
    local roadHeight = screenHeight * 0.8

    love.graphics.setColor(0.15, 0.15, 0.15)

    love.graphics.rectangle(
        "fill",
        0,
        margin,
        screenWidth,
        roadHeight
    )
end

return road
