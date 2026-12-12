local Label = {
    x = 0, y = 0,
    color = {1.0, 1.0, 1.0, 1.0},
    type = "Label", fontSize = 12
}
Label.__index = Label

function Label.new(x, y, orientation, data)
    local self = setmetatable({}, Label)
    self.x = x
    self.y = y
    self.orientation = orientation
    if data.color then self.color = data.color end
    if data.fontSize then self.fontSize = data.fontSize end
    self.text = data.text
    self.font = love.graphics.newFont(self.fontSize)
    self.width = self.font:getWidth(self.text)
    self.height = self.font:getHeight()

    return self
end

function Label:draw()
    love.graphics.setColor(self.color)

    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        love.graphics.setFont(self.font)

        love.graphics.print(self.text,
            -self.width/2, -self.height/2
        )
    love.graphics.pop()
end

function Label:destroy()
end

return Label