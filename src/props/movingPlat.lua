local MovingPlat = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.5, 0.5, 0.5, 1.0}, fragileColor = {0.7, 0.3, 0.3, 1.0},
    type = "MovingPlat"
}
MovingPlat.__index = MovingPlat

function MovingPlat.new(x, y, orientation, data)
    -- The basics
    local self = setmetatable({}, MovingPlat)
    self.x = x
    self.y = y
    self.orientation = orientation
    if data.width then self.width = data.width end
    if data.height then self.height = data.height end

    -- Physics
    self.body = love.physics.newBody(World, self.x, self.y, "kinematic")
    self.body:setUserData(self)
    self.body:setAngle(math.rad(orientation))
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)

    -- Movement
    if data.spinningSpeed then self.body:setAngularVelocity(math.rad(data.spinningSpeed)) end
    self.startPos = data.startPos or { x=x, y=y }
    self.endPos = data.endPos
    self.speed = data.speed or 32
    self.isOnePass = data.isOnePass
    self.isComingBack = false

    -- Misc
    self.isFragile = data.isFragile
    return self
end

function MovingPlat:update(dt)
    -- Avoids nil accessing related crashes
    if not self.body then return end

    -- Keeps local data aligned with physics data
    self.x, self.y = self.body:getPosition()
    self.orientation = math.deg(self.body:getAngle())

    -- Only applies the following destination logic if theres an actual destination
    if not self.endPos then return end

    -- Set destination based whether we're going or coming
    local destination = {}
    if self.isComingBack then
        destination = self.startPos
    else
        destination = self.endPos
    end

    -- Distances
    local dx = destination.x - self.x
    local dy = destination.y - self.y
    local dist = math.sqrt(dx*dx + dy*dy)

    -- Normalization
    local nx = 0
    local ny = 0
    if dist > 0 then -- Avoids crashes because of division by zero (NaN)
        nx = dx/dist
        ny = dy/dist
    end

    -- Impulse to be applied
    local sx = nx*self.speed
    local sy = ny*self.speed

    -- Check whether we're overshooting the target
    local newX, newY = self.x + sx * dt, self.y + sy * dt
    local newDX, newDY = newX - destination.x, newY - destination.y
    local newDist = math.sqrt(newDX*newDX + newDY*newDY)

    -- If overshooting, teleports to destination and comes back, else keeps moving
    if newDist > dist then
        if self.isOnePass then self.dead = true return end
        self.body:setPosition(destination.x, destination.y)
        self.isComingBack = not self.isComingBack
    else
        self.body:setLinearVelocity(sx, sy)
    end
end

function MovingPlat:draw()
    -- Sets color for drawing
    if self.isFragile then
        love.graphics.setColor(self.fragileColor)
    else
        love.graphics.setColor(self.color)
    end

    -- Rotates love.graphics at any degree so platform can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        love.graphics.rectangle("fill",
            -self.width/2, -self.height/2,
            self.width, self.height
        )
    love.graphics.pop()
end

function MovingPlat:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return MovingPlat