local ExplodeButton = {
    x = 0, y = 0,
    width = 32, activationWidth = 24,
    height = 16, pushedHeight = 12, padHeight = 8,
    color = {1.0, 1.0, 0.0, 1.0},
    pushedColor = {0.0, 1.0, 0.0, 1.0},
    padColor = {0.5, 0.5, 0.5, 1.0},
    timer = 0, cooldown = 5,
    type = "ExplodeButton"
}
ExplodeButton.__index = ExplodeButton

local sfx = require("modules.sfx")

function ExplodeButton.new(x, y, orientation, data)
    local self = setmetatable({}, ExplodeButton)
    self.x = x
    self.y = y
    self.orientation = orientation
    self.cooldown = data.cooldown or 5
    self.name = data.name or ""
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.body:setAngle(math.rad(orientation))
    self.shape = love.physics.newRectangleShape(self.activationWidth, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function ExplodeButton:update(dt)
    -- Decreases the timer and deactivates the button when timer gets to 0
    self.timer = math.max(0, self.timer - dt)
    if self.timer == 0 and self.activated then
        self.activated = false

        -- SFX
        sfx.effects["deactivated"]:clone():play()
    end
end

function ExplodeButton:activate()
    -- Activates the button (called by the bullet if the bullet explodes near enough)
    self.activated = true
    self.timer = self.cooldown

    -- SFX
    sfx.effects["activated"]:clone():play()
end

function ExplodeButton:draw()
    -- Rotates love.graphics at any degree so spike can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        -- If pressed, draw it in a different color and a bit smaller (as if its "pushed")
        if self.activated then
            love.graphics.setColor(self.pushedColor)
            love.graphics.rectangle("fill",
                -self.activationWidth/2, self.height/2 - self.pushedHeight,
                self.activationWidth, self.pushedHeight
            )
        else
            love.graphics.setColor(self.color)
            love.graphics.rectangle("fill",
                -self.activationWidth/2, -self.height/2,
                self.activationWidth, self.height
            )
        end

        love.graphics.setColor(self.padColor)
        love.graphics.rectangle("fill",
            -self.width/2, self.height/2 - self.padHeight,
            self.width, self.padHeight
        )
    love.graphics.pop()

    -- Cooldown feedback
    local indicatorRadius = 8
    local margin = 16
    local startAngle = 270

    -- How much filled is the arc
    local t = self.cooldown > 0 and self.timer / self.cooldown or 0

    local x = self.x
    local y = self.y - self.height/2 - indicatorRadius - margin

    love.graphics.setColor(0.25, 0.25, 0.25, 0.8)
    love.graphics.circle("fill", x, y, indicatorRadius)

    -- Arc that indicates how charged is the next shot
    love.graphics.setColor(1.0, 0.0, 0.0, 1.0)
    love.graphics.arc(
        "fill", x, y, indicatorRadius,
        math.rad(startAngle), math.rad(t * 360 + startAngle)
    )
end

function ExplodeButton:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return ExplodeButton