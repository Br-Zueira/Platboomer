local Door = {
    x = 0, y = 0,
    width = 16, height = 64,
    color = {0.5, 0.25, 0, 1.0},
    type = "Door", activated = false,
    activatorName = ""
}
Door.__index = Door

function Door.new(x, y, orientation, data)
    local self = setmetatable({}, Door)
    self.x = x
    self.y = y
    self.orientation = orientation
    if data.width then self.width = data.width end
    if data.height then self.height = data.height end
    self.orientation = orientation
    self.activatorName = data.activatorName
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.body:setAngle(math.rad(orientation))
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Door:update(dt)
    -- All existent bodies in the world (duh)
    local allBodies = World:getBodies()

    -- Copy its activator (found by name) state
    self.activated = false
    for _, b in ipairs(allBodies) do
        local prop = b:getUserData()

        if prop.name == self.activatorName then
            if prop.activated then
                self.activated = true
                break
            end
        end
    end

    -- Deactivates collision with the door without destroying its body
    if not self.fixture then return end
    if self.activated then
        self.fixture:setSensor(true)
    else
        self.fixture:setSensor(false)
    end
end

function Door:draw()
    -- Only draws door if its closed
    if self.activated then return end

    -- Rotates love.graphics at any degree so door can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        love.graphics.setColor(self.color)
        love.graphics.rectangle("fill",
            -self.width/2, -self.height/2,
            self.width, self.height
        )
    love.graphics.pop()
end

function Door:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Door