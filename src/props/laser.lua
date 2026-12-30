local Laser = {
    x = 0, y = 0,
    width = 8, height = 64, middleWidth = 0,
    color = {1.0, 0.0, 0.0, 1.0}, auraColor = {1.0, 0.0, 0.0, 0.5},
    type = "Laser", activated = false, isLethal = true,
    activatorName = "", behindFactor = 0.75
}
Laser.__index = Laser

local registry = require("modules.registry")
local sfx = require("modules.sfx")

function Laser.new(x, y, orientation, data)
    local self = setmetatable({}, Laser)
    self.x = x
    self.y = y
    self.orientation = orientation
    if data.width then self.width = data.width end
    if data.height then self.height = data.height end
    self.followXSpeed = data.followXSpeed
    self.followYSpeed = data.followYSpeed
    if data.behindFactor then self.behindFactor = data.behindFactor end
    self.activatorName = data.activatorName
    self.body = love.physics.newBody(World, self.x, self.y, (data.spinningSpeed or data.followXSpeed or data.followYSpeed) and "kinematic" or "static")
    self.body:setUserData(self)
    self.body:setFixedRotation(false)
    self.body:setAngularDamping(0)
    self.body:setAngle(math.rad(orientation))
    if data.spinningSpeed then self.body:setAngularVelocity(math.rad(data.spinningSpeed)) end
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setSensor(true)
    return self
end

function Laser:update(dt)
    -- Avoid crashing
    if self.body then 
        -- Updates orientation and position
        self.orientation = math.deg(self.body:getAngle())
        self.x, self.y = self.body:getPosition()

        local playerVelX, playerVelY = registry.player.body:getLinearVelocity()

        local followXSpeed, followYSpeed = 0, 0

        -- Chooses whats faster (min chasing speed or player speed, when the same is going on the same direction as the laser) and goes to player direction
        if self.followXSpeed then
            local diff = (registry.player.x - self.x)
            local direction = diff ~= 0 and (diff / math.abs(diff)) or 0
            followXSpeed = math.max(math.abs(self.followXSpeed), playerVelX * self.behindFactor * direction) * direction
        end
        if self.followYSpeed then
            local diff = (registry.player.y - self.y)
            local direction = diff ~= 0 and (diff / math.abs(diff)) or 0
            followYSpeed = math.max(math.abs(self.followYSpeed), playerVelY * self.behindFactor * direction) * direction
        end

        self.body:setLinearVelocity( followXSpeed, followYSpeed )
    end

    -- All existent bodies in the world (duh)
    local allBodies = World:getBodies()

    -- Copy its activator (found by name) state
    self.activated = false
    for _, b in ipairs(allBodies) do
        local prop = b:getUserData()

        if prop.name == self.activatorName then
            if prop.activated then
                self.activated = true
                break
            end
        end
    end

    -- Deactivates laser lethality when laser deactivated
    self.isLethal = not self.activated

    -- Checks for player contact
    if not self.isLethal or not self.body then return end
    for _, contact in ipairs(self.body:getContacts()) do
        if contact:isEnabled() and contact:isTouching() then
            local fa, fb = contact:getFixtures()
            local oa = fa:getUserData()
            local ob = fb:getUserData()

            if oa.type == "Player" then oa:kill() sfx.effects["disentegrate"]:clone():play() end
            if ob.type == "Player" then ob:kill() sfx.effects["disentegrate"]:clone():play() end

            if oa.type == "Bullet" then oa:explode() sfx.effects["disentegrate"]:clone():play() end
            if ob.type == "Bullet" then ob:explode() sfx.effects["disentegrate"]:clone():play() end
        end
    end
end

function Laser:draw()
    -- Only draws Laser if its closed
    if self.activated then return end

    -- Rotates love.graphics at any degree so laser can be rotated
    love.graphics.push()
        love.graphics.translate(self.x, self.y)
        love.graphics.rotate(math.rad(self.orientation))

        local t = (math.sin(love.timer.getTime() * 5) + 1) / 2 -- between 0 and 1
        local changer = t * 0.25 + 0.75 -- between 0.75 and 1
        local auraWidth = self.width + (self.width * changer)

        love.graphics.setColor(self.auraColor)
        love.graphics.rectangle("fill",
            -auraWidth/2, -self.height/2,
            auraWidth, self.height
        )

        love.graphics.setColor(self.color)
        love.graphics.rectangle("fill",
            -self.width/2, -self.height/2,
            self.width, self.height
        )

        local middleWidth = self.width * 0.4
        love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
        love.graphics.rectangle("fill",
            -middleWidth/2, -self.height/2,
            middleWidth, self.height
        )
    love.graphics.pop()
end

function Laser:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Laser