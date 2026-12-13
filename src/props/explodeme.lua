local Explodeme = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.0, 0.75, 1.0, 1.0},
    type = "Explodeme"
}
Explodeme.__index = Explodeme

function Explodeme.new(x, y, _, data)
    local self = setmetatable({}, Explodeme)
    self.x = x
    self.y = y
    self.levelId = data.levelId
    self.hideLevel = data.hideLevel
    self.hardmode = data.hardmode
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)

    -- Preloads necessary variables for rendering the explodeme associated level, if any
    if self.levelId then
        self.text = "Level " .. self.levelId
        self.font = love.graphics.newFont(20)
        self.textWidth = self.font:getWidth(self.text)
        self.textHeight = self.font:getHeight()
    end
    return self
end

function Explodeme:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )

    -- Renders the explodeme associated level, if any
    if self.levelId and not self.hideLevel then
        love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
        love.graphics.setFont(self.font)
        love.graphics.print(self.text, self.x - self.textWidth/2, self.y - self.textHeight/2 - self.height - 10)
    end
end

function Explodeme:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Explodeme