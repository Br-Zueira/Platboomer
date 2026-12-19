local Clocker = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {1.0, 0.0, 0.0, 1.0},
    activatedColor = {0.0, 1.0, 0.0, 1.0},
    type = "Clocker", timer = 0,
    activated = false
}
Clocker.__index = Clocker

local registry = require("modules.registry")
local sfx = require("modules.sfx")

function Clocker.new(x, y, _, data)
    local self = setmetatable({}, Clocker)
    self.x = x
    self.y = y
    self.name = data.name or ""
    self.time = data.time or 2
    self.activatedTime = data.activatedTime or data.time
    self.timer = self.time
    self.activated = data.activated or false
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setSensor(true)
    return self
end

function Clocker:update(dt)
    -- Countdown
    self.timer = math.max(0, self.timer - dt)

    if self.timer == 0 then
        -- Allows diffrent times depending on state
        if self.activated then
            self.timer = self.time
        else
            self.timer = self.activatedTime
        end

        -- Inverts state
        self.activated = not self.activated

        -- Plays SFX if near player
        local meter = love.physics.getMeter()
        local dx = registry.player.x - self.x
        local dy = registry.player.y - self.y
        local dist = math.sqrt(dx*dx + dy*dy)
        local volume = math.max(0.0, math.min(1.0, 1.0 - dist/(10*meter)))
        sfx.effects["clocker"]:setVolume(volume)
        sfx.effects["clocker"]:clone():play()
    end
end

function Clocker:draw()
    if self.activated then
        love.graphics.setColor(self.activatedColor)
    else
        love.graphics.setColor(self.color)
    end

    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )

    -- Cooldown feedback
    local indicatorRadius = 8
    local margin = 16
    local startAngle = 270

    -- How much filled is the arc
    local t = 0
    if self.activated then
        t = self.activatedTime > 0 and self.timer / self.activatedTime or 0
    else
        t = self.time > 0 and self.timer / self.time or 0
    end

    local x = self.x
    local y = self.y - self.height/2 - indicatorRadius - margin

    -- Background for arc
    love.graphics.setColor(0.25, 0.25, 0.25, 0.8)
    love.graphics.circle("fill", x, y, indicatorRadius)

    if self.activated then
        love.graphics.setColor(0.0, 1.0, 0.0, 1.0)
    else
        love.graphics.setColor(1.0, 0.0, 0.0, 1.0)
    end

    -- Arc that indicates how charged is the next shot
    love.graphics.arc(
        "fill", x, y, indicatorRadius,
        math.rad(startAngle), math.rad(t * 360 + startAngle)
    )
end

function Clocker:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Clocker