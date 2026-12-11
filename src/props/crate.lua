local Crate = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.5, 0.25, 0, 1.0},
    type = "Crate"
}
Crate.__index = Crate

local registry = require("modules.registry")

function Crate.new(x, y, _, data)
    local self = setmetatable({}, Crate)
    self.x = x
    self.y = y
    self.name = data.name or ""
    self.body = love.physics.newBody(World, self.x, self.y, "dynamic")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 5.0)
    self.fixture:setUserData(self)
    return self
end

function Crate:update()
    if self.body then self.x, self.y = self.body:getPosition() end

    if self.y > registry.levelHeight + love.physics:getMeter() * 3 then self.dead = true end
end

function Crate:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )
end

function Crate:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Crate