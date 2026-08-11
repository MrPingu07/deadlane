local sky = {}

function sky.draw()
    love.graphics.setColor(0, 0.8, 1)

    love.graphics.rectangle(
        "fill",
        0,
        0,
        love.graphics.getWidth(),
        love.graphics.getHeight()
    )
end

return sky
