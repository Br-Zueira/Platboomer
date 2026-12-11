local registry = require("modules.registry")

local Ui = {}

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
    love.graphics.setColor(1.0, 0.0, 0.0, 1.0)
    love.graphics.arc(
        "fill", x, y, indicatorRadius,
        math.rad(startAngle), math.rad(t * 360 + startAngle)
    )
end

function Ui.drawPauseScreen(font, fontHeight)
    -- Overlay to show its paused
    love.graphics.setColor(0.1, 0.1, 0.1, 0.5)
    love.graphics.rectangle("fill", 0, 0, VW, VH)

    -- "Paused" text
    local text  = "Paused"
    local textWidth = font:getWidth(text)
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.print(text, VW/2 - textWidth/2, VH/2 - fontHeight/2)
end

function Ui.drawDebugUi(fontHeight, camera, meter)
    local margin = 10

    love.graphics.print(
        "Player: X: " .. math.floor(registry.player.x) ..
        " Y: " .. math.floor(registry.player.y),
        10, margin + fontHeight
    )

    local mouseX, mouseY = love.mouse.getPosition()
    mouseX = math.floor(mouseX + camera.x)
    mouseY = math.floor(mouseY + camera.y)

    love.graphics.print(
        "Mouse: X: " .. mouseX ..
        " Y: " .. mouseY,
        10, margin + fontHeight * 2
    )

    love.graphics.print(
        "Mouse (Grid Coordinates): X: " .. math.floor(mouseX / meter)..
        " Y: " .. math.floor(mouseY / meter),
        10, margin + fontHeight * 3
    )
end

function Ui.drawPassingLevelFeedback()
    love.graphics.setColor(1.0, 0.0, 0.0, 0.25)
    love.graphics.rectangle("fill", 0, 0, VW, VH)
end

function Ui.drawDeathCounter()
    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
    love.graphics.print("Deaths: " .. registry.player.deaths, 10, 10)
end

return Ui