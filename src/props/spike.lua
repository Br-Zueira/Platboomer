local Spike = {
    x = 0, y = 0,
    width = 32, height = 16,
    orientation = 0,
    color = {0.5, 0.5, 0.5, 1.0},
    type = "Spike", isLethal = true
}
Spike.__index = Spike

function Spike.new(x, y, orientation)
    local self = setmetatable({}, Spike)
    self.x = x
    self.y = y
    self.orientation = orientation
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.body:setAngle(math.rad(orientation))
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Spike:draw()
    love.graphics.setColor(self.color)

    -- Rotates love.graphics at any degree so spike can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        -- Renders teeth instead of a single block
        local teethCount = 3 -- Edit here if want to change spike
        local toothW = self.width / teethCount

        local halfW = self.width * 0.5
        local halfH = self.height * 0.5

        -- Calculate each vertex position for each teeth, then render the isosceles triangle
        for i = 0, teethCount - 1 do
            local x1 = -halfW + i * toothW
            local x2 = x1 + toothW * 0.5
            local x3 = x1 + toothW

            love.graphics.polygon("fill",
                x1, halfH,
                x2, -halfH,
                x3, halfH
            )
        end
    love.graphics.pop()
end

function Spike:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Spike