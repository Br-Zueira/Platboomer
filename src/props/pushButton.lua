local PushButton = {
    x = 0, y = 0,
    width = 32, activationWidth = 24,
    height = 16, pushedHeight = 12, padHeight = 8,
    color = {1.0, 0.0, 0.0, 1.0},
    pushedColor = {0.0, 1.0, 0.0, 1.0},
    padColor = {0.5, 0.5, 0.5, 1.0},
    type = "PushButton"
}
PushButton.__index = PushButton

local sfx = require("modules.sfx")

function PushButton.new(x, y, orientation, data)
    local self = setmetatable({}, PushButton)
    self.x = x
    self.y = y
    self.orientation = orientation
    self.name = data.name or ""
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.body:setAngle(math.rad(orientation))
    self.shape = love.physics.newRectangleShape(self.activationWidth, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setSensor(true)
    return self
end

function PushButton:update(dt)
    -- Checks for any contact
    if not self.body then return end
    for _, contact in ipairs(self.body:getContacts()) do
        if contact:isTouching() then
            if not self.activated then sfx.effects["activated"]:play() end -- Calls SFX play for a single frame
            self.activated = true
            return
        end
    end

    -- Calls SFX play for a single frame
    if self.activated then
        sfx.effects["deactivated"]:play()
    end

    -- Resets activated state
    self.activated = false
end

function PushButton:draw()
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
end

function PushButton:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return PushButton