local Player = {
    x = 0, y = 0,
    width = 32, height = 64,
    color = {0.0, 1.0, 0.0, 1.0},
    type = "Player", walkSpeed = 2048,
    maxWalkSpeed = 256
}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x
    self.y = y
    self.body = love.physics.newBody(World, self.x, self.y, "dynamic")
    self.body:setUserData(self)
    self.body:setFixedRotation(true)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setCategory(2)
    return self
end

function Player:update(dt)
    self.x, self.y = self.body:getPosition()

    local vx, vy = self.body:getLinearVelocity()

    if love.keyboard.isDown("left", "a") and vx > -self.maxWalkSpeed then
        self.body:applyForce(-self.walkSpeed, 0)
    elseif love.keyboard.isDown("right", "d") and vx < self.maxWalkSpeed then
        self.body:applyForce(self.walkSpeed, 0)
    end
end

function Player:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )
end

function Player:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Player