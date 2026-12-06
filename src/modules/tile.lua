local Tile = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.5, 0.5, 0.5, 1.0},
    type = "Tile"
}
Tile.__index = Tile

function Tile.new(x, y)
    local self = setmetatable({}, Tile)
    self.x = x
    self.y = y
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Tile:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )
end

function Tile:destroy()
    self.body:destroy()
    self.body = nil
    self.fixture = nil
    self.shape:destroy()
    self.shape = nil
end

return Tile