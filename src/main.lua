local Player = require("modules.player")
local Camera = require("modules.camera")
local Bullet = require("modules.bullet")
local levelLoader = require("modules.levelLoader")
local registry = require("modules.registry")
local fireball = require("modules.fireball")

local player = {}
local camera = {}

local renderDebugUi = false

-- Pauses game (duh)
local paused = false

-- Manages the "freezing" after passing level
local timertonext = 1

function love.load(args)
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

            if aProp.type == "Player" and bProp.isLethal then
                aProp.dead = true
            elseif aProp.isLethal and bProp.type == "Player" then
                bProp.dead = true
            end
        end
    )

    player = Player.new(0, 0)
    camera = Camera.new()

    registry.player = player

    levelLoader.init(Bullet.clearAll)

    -- Lets start in a specific level with the argument "level=X", if ommited default level is 1
    local levelToLoad = 1
    for _, arg in ipairs(args) do
        local level = string.match(arg, "level=(%d+)")
        local levelId = tonumber(level)
        if levelId then
            levelToLoad = levelId
        end
    end

    levelLoader.loadLevel(levelToLoad)
end

function love.update(dt)
    -- Window dimensions
    VW, VH = love.graphics.getDimensions()

    if paused then return end

    if not levelLoader.gotonext then
        World:update(dt)
        player:update(dt)

        for i = #Bullet.bulletList, 1, -1 do
            local b = Bullet.bulletList[i]
            b:update(dt)
            if b.dead then b:destroy() end
        end

        if player.dead then player:kill() end

        levelLoader.update(dt)

        camera:update(player)
    end

    fireball.updateAll(dt)

    -- Passes to next level after a few time
    if levelLoader.gotonext then
        timertonext = math.max(0, timertonext - dt)
        if timertonext == 0 then
            levelLoader.gotonext = false
            levelLoader.nextLevel()
            timertonext = 1
        end
    end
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
    elseif (key == "u" or key == "r") and not levelLoader.gotonext then
        -- Quick "reset" button 
        -- U from seppuku, not using S because its glued on A and D, 
        -- And R because its intuitive, "Reset"
        -- Also not letting player reset while changing levels
        paused = false -- Unpauses
        player:kill()
    elseif key == "f1" then
        renderDebugUi = not renderDebugUi
    end
end

function love.draw()
    -- Font data
    local font = love.graphics.getFont()
    local fontHeight = font:getHeight()

    -- Renders the world (deslocated by camera so player is always centralized)
    love.graphics.push()
        -- Make sure the player is centralizes
        love.graphics.translate(-camera.x, -camera.y)

        -- Draws player
        player:draw()

        -- Draws all tiles and props
        levelLoader.draw()

        -- Draws all bullets
        for _, b in ipairs(Bullet.bulletList) do
            b:draw()
        end

        -- Draw all fireballs (duh)
        fireball.drawAll()

        -- Cooldown feedback
        local indicatorRadius = 8
        local margin = 16
        local startAngle = 270

        -- How much filled is the arc
        local t = player.cooldown > 0 and 1 - (player.timer / player.cooldown) or 1

        local x = player.x
        local y = player.y - player.height/2 - indicatorRadius - margin

        love.graphics.setColor(0.25, 0.25, 0.25, 0.8)
        love.graphics.circle("fill", x, y, indicatorRadius)

        -- Arc that indicates how charged is the next shot
        love.graphics.setColor(1.0, 0.0, 0.0, 1.0)
        love.graphics.arc(
            "fill", x, y, indicatorRadius,
            math.rad(startAngle), math.rad(t * 360 + startAngle)
        )
    love.graphics.pop()

    -- Passing level feedback
    if levelLoader.gotonext then
        love.graphics.setColor(1.0, 0.0, 0.0, 0.25)
        love.graphics.rectangle("fill", 0, 0, VW, VH)
    end

    -- Pause screen
    if paused then
        -- Overlay to show its paused
        love.graphics.setColor(0.1, 0.1, 0.1, 0.5)
        love.graphics.rectangle("fill", 0, 0, VW, VH)

        -- "Paused" text
        local text  = "Paused"
        local textWidth = font:getWidth(text)
        love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
        love.graphics.print(text, VW/2 - textWidth/2, VH/2 - fontHeight/2)
    end

    -- Death counter
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.print("Deaths: " .. player.deaths, 10, 10)

    -- Coordinate printer (helps debugging)
    if renderDebugUi then
        local margin = 10

        love.graphics.print(
            "Player: X: " .. math.floor(player.x) ..
            " Y: " .. math.floor(player.y),
            10, margin + fontHeight
        )

        local mouseX, mouseY = love.mouse.getPosition()
        mouseX = mouseX + camera.x
        mouseY = mouseY + camera.y

        love.graphics.print(
            "Mouse: X: " .. math.floor(mouseX) ..
            " Y: " .. math.floor(mouseY),
            10, margin + fontHeight * 2
        )
    end
end