local Dispenser = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {1.0, 1.0, 1.0, 1.0},
    type = "Dispenser", amount = math.huge
}
Dispenser.__index = Dispenser

local registry = require("modules.registry")
local crate = require("props.crate")
local sfx = require("modules.sfx")

function Dispenser.new(x, y, _, data)
    local self = setmetatable({}, Dispenser)
    self.x = x
    self.y = y
    if data.amount then
        self.amount = data.amount + 1
        self.font = love.graphics.newFont(20)
        self.fontHeight = self.font:getHeight()
    end
    self.name = data.name or "dispenser"
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    return self
end

function Dispenser:update(dt)
    local alreadySpawned = false
    local crateName = self.name .. ".Crate"

    for _, p in ipairs(registry.props) do
        if p.type == "Crate" and p.name == crateName then
            alreadySpawned = true
        end
    end

    if not alreadySpawned and self.amount >= 1 then
        -- Spawns a crate
        self.amount = math.max(0, self.amount - 1)
        table.insert(registry.props,
            crate.new(self.x, self.y + love.physics.getMeter(), 0, {name = crateName})
        )

        -- SFX
        sfx.effects["dispenser"]:clone():play()
    end
end

function Dispenser:draw()
    love.graphics.setColor(self.color)
    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )

    if self.amount ~= math.huge then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.setFont(self.font)
        local fontWidth = self.font:getWidth(self.amount)
        love.graphics.print(self.amount, self.x - fontWidth/2, self.y - self.height - self.fontHeight/2 - 16)
    end
end

function Dispenser:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Dispenser