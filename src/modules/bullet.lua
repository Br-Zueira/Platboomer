local Bullet = {
    x = 0, y = 0,
    speed = 100, direction = 0,
    width = 8, height = 8,
    blastRadius = 10, color = {1.0, 1.0, 0.0, 1.0},
    type = "Bullet"
}
Bullet.__index = Bullet

Bullet.bulletList = {}

function Bullet.new(x, y, direction)
    local self = setmetatable({}, Bullet)
    self.x = x
    self.y = y
    self.direction = direction
    self.body = love.physics.newBody(World, self.x, self.y, "dynamic")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)

    -- Calculates trajectory
    local radDir = math.rad(self.direction)
    local sinDir = math.sin(radDir)
    local cosDir = math.cos(radDir)
    local dirVector = {cosDir, sinDir}
    self.body:applyLinearImpulse(dirVector * self.speed)

    -- Inserts bullet into bulletList
    table.insert(Bullet.bulletList, self)
    return self
end

function Bullet:explode()
    -- Marks the bullet as dead
    self.dead = true

    -- Converts from meters to pixels
    local blastRadiusPx = self.blastRadius * love.physics.getMeter()

    -- Get all fixtures in a square
    World:queryBoundingBox(
        self.x - blastRadiusPx, self.y - blastRadiusPx,
        self.x + blastRadiusPx, self.y + blastRadiusPx,
        function (fixture)
            -- Get the body from the fixture
            local body = fixture:getBody()

            -- Only applies speed to dynamic bodies that arent the bullet itseld
            if body:getType() ~= "dynamic" or body == self.body then return true end

            -- Distances
            local dx = body.x - self.x
            local dy = body.y - self.y
            local distance = math.sqrt(dx*dx + dy*dy)

            -- Avoids division by zero and avoids negative speed
            if distance == 0 or distance > blastRadiusPx then return end

            -- Normalize distances
            local nx = dx/distance
            local ny = dy/distance

            -- Quadratic formula to calculate speed
            local speed = 1.0 - distance / blastRadiusPx

            -- Kaboom!
            World:applyLinearImpulse({nx, ny} * speed)
            return true
        end
    )
end

function Bullet:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
end

function Bullet:destroy()
    self.body:destroy()
    self.body = nil
    self.fixture = nil
    self.shape:destroy()
    self.shape = nil
    for i = #Bullet.bulletList, 1, -1 do
        if Bullet.bulletList[i] == self then
            table.remove(Bullet.bulletList, i)
            break
        end
    end
end