local Player = require("modules.player")
local Camera = require("modules.camera")
local Bullet = require("modules.bullet")
local levelLoader = require("modules.levelLoader")
local registry = require("modules.registry")
local fireball = require("modules.fireball")
local ui = require("modules.ui")
local sfx = require("modules.sfx")

local player = {}
local camera = {}

local meter = 32

local renderDebugUi = false

local cheatsEnabled = false

-- Pauses game (duh)
local paused = false

-- Manages the "freezing" after passing level
local timertonext = 1

-- Shader data
local crtCanvas = {}
local crtShader = {}
local crtShaderMode = 3
local accumulatedTime = 0
local isDescaled = false

-- Related to volume
local showVolumeTime = 1.5
local showVolumeTimer = 0

function love.load(args)
    love.physics.setMeter(meter)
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

    -- Parses arguments (like cheat mode)
    for _, arg in ipairs(args) do
        if arg == "cheats=1" then
            cheatsEnabled = true
        end
    end

    registry.cheatsEnabled = cheatsEnabled

    levelLoader.loadLevel("LevelHUB")

    crtCanvas = love.graphics.newCanvas(VW, VH)
    crtCanvas:setFilter("nearest", "nearest")

    crtShader = love.graphics.newShader( "assets/crtShader.ps", "assets/crtShader.vs" )
end

function love.update(dt)
    -- Window dimensions
    VW, VH = love.graphics.getDimensions()
    accumulatedTime = accumulatedTime + dt

    -- Stops updating if paused
    if paused then
        camera:update(player)
        showVolumeTimer = math.max(0.0, showVolumeTimer - dt)
        return
    end
    showVolumeTimer = 0

    -- Does subtick to make bullets more predictable even on low fps
    local minTick = 1/120
    local maxSteps = 10
    local steps =  math.max(1, math.floor(dt / minTick))
    steps = math.min(steps, maxSteps)
    local subtick = dt / steps

    -- Fast wind cheat
    if love.keyboard.isDown("5") and cheatsEnabled then
        subtick = subtick * 5
    end

    for _ = 1, steps do
        if not levelLoader.gotonext then
            World:update(subtick)
            player:update(subtick)

            for i = #Bullet.bulletList, 1, -1 do
                local b = Bullet.bulletList[i]
                b:update(subtick)
                if b.dead then b:destroy() end
            end

            if player.dead then player:kill() end

            levelLoader.update(subtick)
        end

        fireball.updateAll(subtick)

        -- Passes to next level after a few time
        if levelLoader.gotonext then
            timertonext = math.max(0, timertonext - subtick)
            if timertonext == 0 then
                levelLoader.gotonext = false
                levelLoader.nextLevel()
                timertonext = 1
            end
        end
    end

    camera:update(player)
end

function love.mousepressed(x, y, button)
    -- Shoot
    if (player.explosionShot and button == 1) or (player.implosionShot and button == 2) then
        -- Dont shoot when paused (duh), if player cooldown hasnt zeroed yet or it shots are over
        if paused or player.timer > 0 or player.remainingShots == 0 then return end

        -- Resets cooldown
        player.timer = player.cooldown

        -- Find out direction (in rads) to shoot
        local mouseX = camera.x + x
        local mouseY = camera.y + y
        local dx = mouseX - player.x
        local dy = mouseY - player.y
        local angle = math.atan2(dy, dx)

        -- FIRE IN THE HOLE!
        Bullet.new(player.x, player.y, angle, button == 2)

        player.bullets = player.bullets + 1
        player.levelBullets = player.levelBullets + 1

        player.remainingShots = math.max(0, player.remainingShots - 1)

        sfx.effects["shoot"]:clone():play()
    elseif button == 3 then
        -- Teleportation cheat
        if not cheatsEnabled then return end
        local mouseX = camera.x + x
        local mouseY = camera.y + y

        player.body:setX(mouseX)
        player.body:setY(mouseY)
        player.body:setLinearVelocity(player.body:getLinearVelocity(), 0)
    end
end

function love.keypressed(key)
    -- Pauses and unpauses game
    if key == "escape" or key == "p" then
        if paused then
            sfx.effects["deactivated"]:clone():play()
        else
            sfx.effects["activated"]:clone():play()
        end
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
    elseif key == "i" and cheatsEnabled then
        player.immortal = not player.immortal
    elseif key == "h" and paused then
        paused = false
        levelLoader.hardmode = levelLoader.isCurrentLevelHardmode
        levelLoader.comingFromHub = true
        levelLoader.loadLevel("LevelHUB")
    elseif key == "f10" then
        -- If someone dislikes the shader or think it makes the game harder, they can disable the curvature or the whole shader
        crtShaderMode = (crtShaderMode + 1) % 3 + 1 -- Range [1, 3]
    elseif key == "m" then
        -- Mute toggler
        sfx.effects["activated"]:clone():play() -- Plays an SFX for muting
        sfx.muted = not sfx.muted -- Toggles muted state
        if sfx.muted then -- Actually applies (or de-applies) the muted state
            love.audio.setVolume(0)
        else
            love.audio.setVolume(sfx.volume/100.0)
        end
    elseif key == "space" then
        -- Controlls zooming
        isDescaled = not isDescaled
    end
end

function love.wheelmoved(_, y)
    if not paused or y == 0 then return end -- Only changes volume in pause screen while avoiding crashed
    local direction = y / math.abs(y) -- Either 1 or -1
    local factor = 5 -- Percentage each mouse movement will add
    sfx.volume = math.max(0, math.min(100, sfx.volume + direction*factor)) -- Clamps between 0 and 100
    love.audio.setVolume(sfx.volume/100.0) -- Translates percentage into decimal
    showVolumeTimer = showVolumeTime -- Resets timer
end

-- Font data
local font = love.graphics.newFont(12)
local pausedFont = love.graphics.newFont(20)

function love.draw()
    love.graphics.setCanvas(crtCanvas)
    love.graphics.clear(0, 0, 0, 1)

    love.graphics.setFont(font)

    -- Renders the world (deslocated by camera so player is always centralized)
    love.graphics.push()
        -- Make sure the player is centralized, zooming out when requested
        if isDescaled then
            love.graphics.translate(VW/2, VH/2)
            love.graphics.scale(0.5)
            love.graphics.translate(-VW/2, -VH/2)
        end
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

        ui.drawShootCooldown()
    love.graphics.pop()

    if isDescaled then
        ui.drawDescaleFeedback()
    end

    -- Passing level feedback
    if levelLoader.gotonext then
        ui.drawPassingLevelFeedback()
    end

    -- Pause screen
    if paused then
        ui.drawPauseScreen(pausedFont, showVolumeTimer > 0)
    end

    love.graphics.setCanvas()

    -- Sets shader mode if enabled
    if crtShaderMode == 3 or crtShaderMode == 2 then
        crtShader:send("curvature", crtShaderMode == 3 and 0.1 or 0)
        crtShader:send("accumulatedTime", accumulatedTime)
        love.graphics.setShader(crtShader)
    end

    -- Draws the canvas
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(crtCanvas)

    -- Sets to no shaders (default)
    love.graphics.setShader()

    -- Death counter
    ui.drawDeathCounter(font)

    -- Coordinate printer (helps debugging)
    if renderDebugUi then
        ui.drawDebugUi(font, camera, meter)
    end
end

function love.resize(w, h)
    crtCanvas = love.graphics.newCanvas(w, h)
    crtCanvas:setFilter("nearest", "nearest")
end