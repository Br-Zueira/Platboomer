local Player = require("modules.player")
local Camera = require("modules.camera")
local Bullet = require("modules.bullet")
local levelLoader = require("modules.levelLoader")
local registry = require("modules.registry")
local fireball = require("modules.fireball")

local player = {}
local camera = {}

local paused = false

function love.load()
    love.physics.setMeter(32)
    World = love.physics.newWorld(0, 9.81 * 32, true)

    World:setCallbacks(
        nil, nil, nil,
        function(a, b) -- Postsolve
            local aProp = a:getUserData()
            local bProp = b:getUserData()

            if aProp.type == "Bullet" then
                aProp:explode()
            elseif bProp.type == "Bullet" then
                bProp:explode()
            end
        end
    )

    player = Player.new(0, 0)
    camera = Camera.new()

    registry.player = player

    levelLoader.init(Bullet.clearAll)

    levelLoader.loadLevel(1)
end

function love.update(dt)
    -- Window dimensions
    VW, VH = love.graphics.getDimensions()

    if paused then return end

    World:update(dt)
    player:update(dt)

    for i = #Bullet.bulletList, 1, -1 do
        local b = Bullet.bulletList[i]
        b:update(dt)
        if b.dead then b:destroy() end
    end

    if player.dead then player:kill() end

    levelLoader.update(dt)

    fireball.updateAll(dt)

    camera:update(player)
end

function love.mousepressed(x, y, button)
    -- Shoot
    if button == 1 then
        -- Dont shoot when paused (duh) or if player cooldown hasnt zeroed yet
        if paused or player.timer > 0 then return end

        -- Resets cooldown
        player.timer = player.cooldown

        -- Find out directcotationion (in rads) to shoot
        local mouseX = camera.x + x
        local mouseY = camera.y + y
        local dx = mouseX - player.x
        local dy = mouseY - player.y
        local angle = math.atan2(dy, dx)

        -- FIRE IN THE HOLE!
        Bullet.new(player.x, player.y, angle)
    end
end

function love.keypressed(key)
    -- Pauses and unpauses game
    if key == "escape" or key == "p" then
        paused = not paused
    end
end

function love.draw()
    local font = love.graphics.getFont()
    local fontHeight = font:getHeight()

    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)

    love.graphics.push()
        love.graphics.translate(-camera.x, -camera.y)
        player:draw()
        levelLoader.draw()
        for _, b in ipairs(Bullet.bulletList) do
            b:draw()
        end

        fireball.drawAll()
    love.graphics.pop()

    if paused then
        love.graphics.setColor(0.1, 0.1, 0.1, 0.5)
        love.graphics.rectangle("fill", 0, 0, VW, VH)

        love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
        local text  = "Paused"
        local textWidth = font:getWidth(text)
        love.graphics.print("Paused", VW/2 - textWidth/2, VH/2 - fontHeight/2)
    end

    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.print("Deaths: " .. player.deaths, 10, 10)

    if love.keyboard.isDown("f1") then
        love.graphics.print(
            "X: " .. math.floor(player.x) ..
            " Y: " .. math.floor(player.y),
            10, 10 + fontHeight
        )
    end
end