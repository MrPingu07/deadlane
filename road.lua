local parameters = require("parameters")

local road = {}

function road.draw()
    local screenWidth = parameters.width

    local roadHeight =
        parameters.height
        - parameters.stripHeight * 2

    love.graphics.setColor(
        0.15,
        0.15,
        0.15
    )

    love.graphics.rectangle(
        "fill",
        0,
        parameters.stripHeight,
        screenWidth,
        roadHeight
    )
end

return road
