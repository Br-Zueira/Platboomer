local Player = {
    x = 0, y = 0,
    width = 32, height = 64,
    color = {0.0, 1.0, 0.0, 1.0},
    immortalColor = {0.0, 0.0, 1.0, 1.0},
    type = "Player", walkSpeed = 2048, maxWalkSpeed = 512,
    deaths = 0, levelDeaths = 0, bullets = 0, levelBullets = 0, time = 0, levelTime = 0,
    cooldown = 0.5, timer = 0, remainingShots = math.huge,
    immortal = false
}
Player.__index = Player

local levelLoader = require("modules.levelLoader")
local sfx = require("modules.sfx")

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x
    self.y = y
    self.font = love.graphics.newFont(20)
    self.body = love.physics.newBody(World, self.x, self.y, "dynamic")
    self.body:setUserData(self)
    self.body:setFixedRotation(true)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setCategory(2)
    return self
end

function Player:update(dt)
    self.x, self.y = self.body:getPosition()

    local vx, _ = self.body:getLinearVelocity()

    if love.keyboard.isDown("left", "a") and vx > -self.maxWalkSpeed then
        self.body:applyForce(-self.walkSpeed, 0)
    elseif love.keyboard.isDown("right", "d") and vx < self.maxWalkSpeed then
        self.body:applyForce(self.walkSpeed, 0)
    end

    if self.y > levelLoader.levelHeight + love.physics:getMeter() * 3 then self.dead = true end

    self.timer = math.max(0, self.timer - dt)

    self.time = self.time + dt
    self.levelTime = self.levelTime + dt
end

function Player:draw()
    if self.immortal then
        love.graphics.setColor(self.immortalColor)
    else
        love.graphics.setColor(self.color)
    end

    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )

    if self.remainingShots ~= math.huge then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.setFont(self.font)
        local textWidth = self.font:getWidth(self.remainingShots)
        local textHeight = self.font:getHeight()
        love.graphics.print(
            self.remainingShots, self.x - textWidth/2, self.y - textHeight - self.height - 8
        )
    end
end

function Player:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

function Player:kill()
    if self.immortal then return end
    self.dead = false
    self.deaths = self.deaths + 1
    self.levelDeaths = self.levelDeaths + 1
    levelLoader.loadLevel(levelLoader.loadedLevel)
    sfx.effects["death"]:clone():play()
end

return Player