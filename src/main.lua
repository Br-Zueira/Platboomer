local Player = require("modules.player")
local Camera = require("modules.camera")

local player = {}
local camera = {}

function love.load()
    player = Player.new(0, 0)
    camera = Camera.new()
end

function love.update(dt)
    VW, VH = love.graphics.getDimensions()
    player:update(dt)
    camera:update(player)
end

function love.draw()
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    Player:draw(camera)
end