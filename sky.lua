local parameters = require("parameters")

local sky = {
    image = nil,

    upFrames = {},
    downFrames = {},

    upCache = {},
    downCache = {},

    upX = 0,
    downX = 0,

    stripSpeed = 300
}

--------------------------------------------------
-- Find frames automatically
--------------------------------------------------

local function loadFrameList(prefix)
    local files =
        love.filesystem.getDirectoryItems(
            "assets/default/sprites"
        )

    local frames = {}

    for _, filename in ipairs(files) do
        local index =
            filename:match(
                "^" .. prefix .. "(%d+)%.png$"
            )

        if index then
            table.insert(frames, {
                index = tonumber(index),
                filename = filename
            })
        end
    end

    table.sort(frames, function(a, b)
        return a.index < b.index
    end)

    return frames
end

--------------------------------------------------
-- Load image
--------------------------------------------------

local function getImage(cache, frames, index)
    if #frames == 0 then
        return nil
    end

    index =
        ((index - 1) % #frames) + 1

    if not cache[index] then
        cache[index] =
            love.graphics.newImage(
                "assets/default/sprites/"
                .. frames[index].filename
            )
    end

    return cache[index]
end

--------------------------------------------------
-- Load
--------------------------------------------------

function sky.load()

    local path =
        "assets/default/sprites/sky.png"

    if love.filesystem.getInfo(path) then
        sky.image =
            love.graphics.newImage(path)
    end

    sky.upFrames =
        loadFrameList("up")

    sky.downFrames =
        loadFrameList("down")

    sky.upCache = {}
    sky.downCache = {}

    sky.upX = 0
    sky.downX = 0
end

--------------------------------------------------
-- Update
--------------------------------------------------

function sky.update(dt)

    sky.upX =
        sky.upX
        - sky.stripSpeed * dt

    sky.downX =
        sky.downX
        - sky.stripSpeed * dt
end

--------------------------------------------------
-- Base sky
--------------------------------------------------

function sky.draw()

    if sky.image then

        love.graphics.setColor(
            1,
            1,
            1
        )

        love.graphics.draw(
            sky.image,
            0,
            0,
            0,
            love.graphics.getWidth()
                / sky.image:getWidth(),

            love.graphics.getHeight()
                / sky.image:getHeight()
        )

    else

        love.graphics.setColor(
            0,
            0.8,
            1
        )

        love.graphics.rectangle(
            "fill",
            0,
            0,
            love.graphics.getWidth(),
            love.graphics.getHeight()
        )
    end
end

--------------------------------------------------
-- Overlay outside 16:9 viewport
--------------------------------------------------

function sky.drawOverlay(
    offsetX,
    offsetY,
    scale,
    viewportWidth,
    viewportHeight
)

    if not sky.image then
        return
    end

    love.graphics.setColor(
        1,
        1,
        1
    )

    local windowWidth =
        love.graphics.getWidth()

    local windowHeight =
        love.graphics.getHeight()

    local imageScaleX =
        windowWidth
        / sky.image:getWidth()

    local imageScaleY =
        windowHeight
        / sky.image:getHeight()

    local function drawSkyArea(
        x,
        y,
        width,
        height
    )

        if width <= 0
            or height <= 0 then
            return
        end

        love.graphics.setScissor(
            x,
            y,
            width,
            height
        )

        love.graphics.draw(
            sky.image,
            0,
            0,
            0,
            imageScaleX,
            imageScaleY
        )

        love.graphics.setScissor()
    end

    local viewportRight =
        offsetX
        + viewportWidth * scale

    local viewportBottom =
        offsetY
        + viewportHeight * scale

    -- Left
    drawSkyArea(
        0,
        0,
        offsetX,
        windowHeight
    )

    -- Right
    drawSkyArea(
        viewportRight,
        0,
        windowWidth - viewportRight,
        windowHeight
    )

    -- Top
    drawSkyArea(
        0,
        0,
        windowWidth,
        offsetY
    )

    -- Bottom
    drawSkyArea(
        0,
        viewportBottom,
        windowWidth,
        windowHeight - viewportBottom
    )
end

--------------------------------------------------
-- Moving strips
--------------------------------------------------

function sky.drawStrips(
    offsetX,
    offsetY,
    scale,
    viewportWidth,
    viewportHeight
)

    local windowWidth =
        love.graphics.getWidth()

    local windowHeight =
        love.graphics.getHeight()

    local roadTop =
        offsetY
        + parameters.stripHeight * scale

    local roadBottom =
        offsetY
        + (
            parameters.height
            - parameters.stripHeight
        ) * scale

    local topHeight =
        roadTop

    local bottomHeight =
        windowHeight
        - roadBottom

    love.graphics.setColor(
        1,
        1,
        1
    )

    --------------------------------------------------
    -- UP
    --------------------------------------------------

    local x = sky.upX

    while x < windowWidth do

        for i = 1, #sky.upFrames do

            local image =
                getImage(
                    sky.upCache,
                    sky.upFrames,
                    i
                )

            if image then

                if x + image:getWidth() > 0 then

                    love.graphics.draw(
                        image,
                        x,
                        0,
                        0,
                        1,
                        topHeight
                            / image:getHeight()
                    )
                end

                x =
                    x + image:getWidth()
            end

            if x >= windowWidth then
                break
            end
        end

        if #sky.upFrames == 0 then
            break
        end
    end

    --------------------------------------------------
    -- DOWN
    --------------------------------------------------

    x = sky.downX

    while x < windowWidth do

        for i = 1, #sky.downFrames do

            local image =
                getImage(
                    sky.downCache,
                    sky.downFrames,
                    i
                )

            if image then

                if x + image:getWidth() > 0 then

                    love.graphics.draw(
                        image,
                        x,
                        roadBottom,
                        0,
                        1,
                        bottomHeight
                            / image:getHeight()
                    )
                end

                x =
                    x + image:getWidth()
            end

            if x >= windowWidth then
                break
            end
        end

        if #sky.downFrames == 0 then
            break
        end
    end
end

return sky
