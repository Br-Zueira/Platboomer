local Player = require("modules.player")
local Camera = require("modules.camera")
local Tile = require("modules.tile")

local player = {}
local camera = {}

local tile = {}

function love.load()
    player = Player.new(0, 0)
    camera = Camera.new()
    tile = Tile.new(0, 128)
end

function love.update(dt)
    VW, VH = love.graphics.getDimensions()
    player:update(dt)
    camera:update(player)
end

function love.draw()
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    player:draw(camera)
    tile:draw(camera)
end