local Camera = {
    x = 0, y = 0
}
Camera.__index = Camera

function Camera.new()
    local self = setmetatable({}, Camera)
    return self
end

function Camera:update(player)
    self.x = player.x - VW/2 + player.width/2
    self.y = player.y - VH/2 + player.height/2
end

return Camera