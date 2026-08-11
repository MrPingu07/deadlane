local game = require("game")

function love.load()
    love.window.setMode(800, 600)
    love.window.setTitle("Retro Car Game")

    game.load()
end

function love.keypressed(key)
    game.keypressed(key)
end

function love.update(dt)
    game.update(dt)
end

function love.draw()
    game.draw()
end
