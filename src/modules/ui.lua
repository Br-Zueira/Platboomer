local registry = require("modules.registry")
local levelLoader = require("modules.levelLoader")

local Ui = {}
local sfx = require("modules.sfx")

function Ui.drawShootCooldown()
    -- Cooldown feedback
    local indicatorRadius = 8
    local margin = 16
    local startAngle = 270

    -- How much filled is the arc
    local t = registry.player.cooldown > 0 and 1 - (registry.player.timer / registry.player.cooldown) or 1

    local x = registry.player.x
    local y = registry.player.y - registry.player.height/2 - indicatorRadius - margin

    love.graphics.setColor(0.25, 0.25, 0.25, 0.8)
    love.graphics.circle("fill", x, y, indicatorRadius)

    -- Arc that indicates how charged is the next shot
    if registry.player.remainingShots == 0 then return end
    love.graphics.setColor(1.0, 0.0, 0.0, 1.0)
    love.graphics.arc(
        "fill", x, y, indicatorRadius,
        math.rad(startAngle), math.rad(t * 360 + startAngle)
    )
end

function Ui.drawPauseScreen(font, showVolume)
    -- Sets font
    love.graphics.setFont(font)
    local fontHeight = font:getHeight()

    -- Overlay to show its paused
    love.graphics.setColor(0.1, 0.1, 0.1, 0.5)
    love.graphics.rectangle("fill", 0, 0, VW, VH)

    -- "Paused" text
    local text  = "[PAUSED]\n[PRESS H TO GO TO LEVEL HUB]"
    local textWidth = font:getWidth(text)
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.printf(text, VW/2 - textWidth/2, VH/2 - fontHeight, textWidth, "center")

    -- "Volume" text (always shows if muted, shows actual volume just when requested)
    local text = ""
    if showVolume then
        text = "VOLUME: " .. sfx.volume .. (sfx.muted and " [MUTED]" or "")
    elseif sfx.muted then
        text = "[VOLUME MUTED]"
    else return end
    textWidth = font:getWidth(text)
    love.graphics.printf(text, VW/2 - textWidth/2, 10 + fontHeight, textWidth, "center")
end

function Ui.drawDebugUi(font, camera, meter)
    -- Sets font
    love.graphics.setFont(font)
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    local fontHeight = font:getHeight()

    -- Margin between UI elements
    local margin = 10

    -- Deaths and bullets
    love.graphics.print(
        "Deaths (On this level): " .. registry.player.levelDeaths,
        10, margin + fontHeight
    )

    love.graphics.print(
        "Bullets fired: " .. registry.player.bullets,
        10, margin + fontHeight * 2
    )

    love.graphics.print(
        "Bullets fired (On this level): " .. registry.player.levelBullets,
        10, margin + fontHeight * 3
    )

    -- Time status
    local totalMilliseconds = math.floor(registry.player.time * 1000)
    local hours = math.floor(totalMilliseconds / 3600000)
    local minutes = math.floor(totalMilliseconds / 60000) % 60
    local seconds = math.floor(totalMilliseconds / 1000) % 60
    local milliseconds = totalMilliseconds % 1000

    local time = string.format("%02d:%02d:%02d.%03d", hours, minutes, seconds, milliseconds)
    love.graphics.print(
        "Elapsed time: " .. time,
        10, margin + fontHeight * 4
    )

    local totalLevelMilliseconds = math.floor(registry.player.levelTime * 1000)
    local levelHours = math.floor(totalLevelMilliseconds / 3600000)
    local levelMinutes = math.floor(totalLevelMilliseconds / 60000) % 60
    local levelSeconds = math.floor(totalLevelMilliseconds / 1000) % 60
    local levelMilliseconds = totalLevelMilliseconds % 1000

    local levelTime = string.format("%02d:%02d:%02d.%03d", levelHours, levelMinutes, levelSeconds, levelMilliseconds)
    love.graphics.print(
        "Elapsed time (On this level): " .. levelTime,
        10, margin + fontHeight * 5
    )

    -- Hardmode
    love.graphics.print(
        "Hardmode: " .. (levelLoader.isCurrentLevelHardmode and "True" or "False"),
        10, margin + fontHeight * 6
    )

    -- Player absolute coordinates (in px and in meters)
    love.graphics.print(
        "Player: X: " .. math.floor(registry.player.x) ..
        " Y: " .. math.floor(registry.player.y),
        10, margin + fontHeight * 7
    )
    love.graphics.print(
        "Player (Grid Coordinates): X: " .. math.floor(registry.player.x / meter)..
        " Y: " .. math.floor(registry.player.y / meter),
        10, margin + fontHeight * 8
    )

    -- Mouse absolute coordinates (in px and in meters)
    local mouseX, mouseY = love.mouse.getPosition()
    mouseX = math.floor(mouseX + camera.x)
    mouseY = math.floor(mouseY + camera.y)

    love.graphics.print(
        "Mouse: X: " .. mouseX ..
        " Y: " .. mouseY,
        10, margin + fontHeight * 9
    )
    love.graphics.print(
        "Mouse (Grid Coordinates): X: " .. math.floor(mouseX / meter)..
        " Y: " .. math.floor(mouseY / meter),
        10, margin + fontHeight * 10
    )

    -- Draws arrow indicating player movement vector
    local vecX, vecY = registry.player.body:getLinearVelocity()
    local vecIntensity = math.sqrt(vecX*vecX + vecY*vecY)

    -- Triangle data
    local triangleSize = 32
    local half = triangleSize/2
    local vecAngle = math.atan2(vecY, vecX)

    -- If speed too low, dont draw the arrow
    if vecIntensity > meter then
        love.graphics.push()
            love.graphics.translate(10 + triangleSize/2 * math.sqrt(2), margin + fontHeight * 11 + triangleSize * math.sqrt(2))
            love.graphics.rotate(vecAngle)

            local x1 = -half
            local y1 = -half

            local x2 = triangleSize * 0.6 -- Make the triangle a little taller to indicate direction
            local y2 = 0

            local x3 = -half
            local y3 = half

            -- Indicate speed by color (from deep blue to pure red)
            local t = math.min(1.0, vecIntensity/1000) -- Some random ass value that feels cool and useful
            local q = 1.0 - t
            love.graphics.setColor(t, 0.0, q, 1.0)

            -- The arrow itself
            love.graphics.polygon("fill", x1, y1, x2, y2, x3, y3)
        love.graphics.pop()
    end
end

function Ui.drawPassingLevelFeedback()
    love.graphics.setColor(1.0, 0.0, 0.0, 0.25)
    love.graphics.rectangle("fill", 0, 0, VW, VH)
end

function Ui.drawDeathCounter(font)
    love.graphics.setFont(font)
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.print("Deaths: " .. registry.player.deaths, 10, 10)
end

function Ui.drawDescaleFeedback()
    love.graphics.setColor(0.5, 0.0, 0.5, 0.25)
    love.graphics.rectangle("fill", 0, 0, VW, VH)
end

return Ui