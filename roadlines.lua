local parameters = require("parameters")

local roadLines = {
    speed = 300,
    width = 60,
    height = 15,
    spacing = 100,
    lines = {}
}

function roadLines.load()
    local screenWidth = parameters.width

    for x = -roadLines.width,
    screenWidth + roadLines.width + roadLines.spacing,
    roadLines.width + roadLines.spacing do
        table.insert(roadLines.lines, {
            x = x,
            y = parameters.height * 0.5
        })
    end
end

function roadLines.update(dt)
    for _, line in ipairs(roadLines.lines) do
        line.x = line.x - roadLines.speed * dt

        if line.x + roadLines.width < 0 then
            line.x =
                parameters.width +
                roadLines.spacing
        end
    end
end

function roadLines.draw()
    love.graphics.setColor(1, 1, 0)

    for _, line in ipairs(roadLines.lines) do
        love.graphics.rectangle(
            "fill",
            line.x,
            line.y,
            roadLines.width,
            roadLines.height
        )
    end
end

return roadLines
