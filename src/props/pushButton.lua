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

function PushButton.new(x, y, _, data)
    local self = setmetatable({}, PushButton)
    self.x = x
    self.y = y
    self.name = data.name or ""
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setSensor(true)
    return self
end

function PushButton:update(dt)
    -- Resets activated state
    self.activated = false

    -- Make it so prop/player needs to be a bit inside the button to activate it rather than just barely touching it
    local widthToCheck = self.activationWidth - 4

    -- Get all fixtures in a square
    World:queryBoundingBox(
        self.x - widthToCheck/2, self.y - self.height/2,
        self.x + widthToCheck/2, self.y + self.height/2,
        function (fixture)
            -- If a dynamic body that isnt the button itself is touching the button, activate it
            local body = fixture:getBody()
            if fixture == self.fixture or body:getType() ~= "dynamic" then return true end
            self.activated = true
        end
    )
end

function PushButton:draw()
    -- If pressed, draw it in a different color and a bit smaller (as if its "pushed")
    if self.activated then
        love.graphics.setColor(self.pushedColor)
        love.graphics.rectangle("fill",
            self.x - self.activationWidth/2, self.y + self.height/2 - self.pushedHeight,
            self.activationWidth, self.pushedHeight
        )
    else
        love.graphics.setColor(self.color)
        love.graphics.rectangle("fill",
            self.x - self.activationWidth/2, self.y - self.height/2,
            self.activationWidth, self.height
        )
    end

    love.graphics.setColor(self.padColor)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y + self.height/2 - self.padHeight,
        self.width, self.padHeight
    )
end

function PushButton:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return PushButton