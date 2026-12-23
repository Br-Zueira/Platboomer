local Saw = {
    x = 0, y = 0,
    width = 32, height = 32,
    radius = 30,
    orientation = 0, rotationSpeed = 360,
    color = {0.5, 0.5, 0.5, 1.0}, innerColor = {1.0, 1.0, 1.0, 1.0},
    type = "Saw", isLethal = true
}
Saw.__index = Saw

function Saw.new(x, y, orientation)
    local self = setmetatable({}, Saw)
    self.x = x
    self.y = y
    self.orientation = orientation
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.orientation = orientation
    self.shape = love.physics.newCircleShape(self.radius)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Saw:update(dt)
    self.orientation = self.orientation + self.rotationSpeed*dt
end

function Saw:draw()
    love.graphics.setColor(self.color)

    -- Rotates love.graphics at any degree so spike can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)

        love.graphics.rotate(math.rad(self.orientation))
        love.graphics.rectangle("fill", -self.width/2, -self.height/2, self.width, self.height)

        love.graphics.rotate(math.rad(self.orientation + 22.5))
        love.graphics.rectangle("fill", -self.width/2, -self.height/2, self.width, self.height)

        love.graphics.rotate(math.rad(self.orientation + 45))
        love.graphics.rectangle("fill", -self.width/2, -self.height/2, self.width, self.height)

        love.graphics.setColor(self.innerColor)
        love.graphics.circle("fill", 0, 0, self.radius/3)
    love.graphics.pop()
end

function Saw:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Saw