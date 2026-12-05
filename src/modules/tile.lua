local Tile = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.5, 0.5, 0.5, 1.0}
}
Tile.__index = Tile

function Tile.new(x, y)
    local self = setmetatable({}, Tile)
    self.x = x
    self.y = y
    return self
end

function Tile:draw(camera)
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill", 
        self.x - camera.x, 
        self.y - camera.y, 
        self.width, 
        self.height
    )
end
return Tile