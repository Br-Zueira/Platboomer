local Tile = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.5, 0.5, 0.5, 1.0}, fragileColor = {0.7, 0.3, 0.3, 1.0},
    type = "Tile"
}
Tile.__index = Tile

function Tile.new(x, y, width, height, isFragile)
    local self = setmetatable({}, Tile)
    self.x = x
    self.y = y
    if width then self.width = width end
    if height then self.height = height end
    self.isFragile = isFragile
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Tile:draw()
    if self.isFragile then
        love.graphics.setColor(self.fragileColor)
    else
        love.graphics.setColor(self.color)
    end

    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )
end

function Tile:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Tile