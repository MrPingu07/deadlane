local parameters = require("parameters")
local game = require("game")
local sky = require("sky")

local scale = 1
local offsetX = 0
local offsetY = 0

local function updateViewport()
local windowWidth = love.graphics.getWidth()
local windowHeight = love.graphics.getHeight()

scale = math.min(
    windowWidth / parameters.width,
    windowHeight / parameters.height
)

offsetX =
(windowWidth - parameters.width * scale) * 0.5

offsetY =
(windowHeight - parameters.height * scale) * 0.5
end

function love.load()
love.window.setMode(
    parameters.width,
    parameters.height,
    {
        resizable = true
    }
)

love.window.setTitle("Retro Car Game")

updateViewport()
game.load()
end

function love.resize()
updateViewport()
end

function love.keypressed(key)
game.keypressed(key)
end

function love.update(dt)
sky.update(dt)
game.update(dt)
end

function love.draw()
    love.graphics.clear(0, 0, 0)

    -- Sky de fondo
    sky.draw()

    -- Mundo 16:9
    love.graphics.push()

    love.graphics.translate(
        offsetX,
        offsetY
    )

    love.graphics.scale(
        scale,
        scale
    )

    game.draw()

    love.graphics.pop()

    sky.drawOverlay(
        offsetX,
        offsetY,
        scale,
        parameters.width,
        parameters.height
    )

    sky.drawStrips(
        offsetX,
        offsetY,
        scale,
        parameters.width,
        parameters.height
    )
end
