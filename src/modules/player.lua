local Player = {
    x = 0, y = 0,
    width = 32, height = 64,
    color = {0.0, 1.0, 0.0, 1.0}
}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x
    self.y = y
    return self
end

function Player:update(dt)
end

function Player:draw(camera)
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - camera.x,
        self.y - camera.y,
        self.width, self.height
    )
end

return Player