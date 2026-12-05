local Player = require("modules.player")
local Camera = require("modules.camera")
local Tile = require("modules.tile")

local player = {}
local camera = {}

local tile = {}

function love.load()
    love.physics.setMeter(32)
    World = love.physics.newWorld(0, 9.81 * 32, true)

    player = Player.new(0, 0)
    camera = Camera.new()
    tile = Tile.new(0, 128)
end

function love.update(dt)
    VW, VH = love.graphics.getDimensions()
    World:update(dt)
    player:update(dt)
    camera:update(player)
end

function love.draw()
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)

    love.graphics.push()
        love.graphics.translate(-camera.x, -camera.y)
        player:draw()
        tile:draw()
    love.graphics.pop()
end