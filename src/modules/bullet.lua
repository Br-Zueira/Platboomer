local Bullet = {
    x = 0, y = 0,
    speed = 100, direction = 0,
    width = 8, height = 8,
    blastRadius = 10, 
    color = {1.0, 1.0, 0.0, 1.0}, invertedColor = {0.0, 0.0, 1.0, 1.0},
    lifeTime = 10, timer = 0,
    type = "Bullet", dead = false,
    blastPower = 1500
}
Bullet.__index = Bullet

local levelLoader = require("modules.levelLoader")
local fireball = require("modules.fireball")
local sfx = require("modules.sfx")

Bullet.bulletList = {}

function Bullet.new(x, y, direction, isImplosion)
    local self = setmetatable({}, Bullet)
    self.x = x
    self.y = y
    self.direction = direction
    self.isImplosion = isImplosion
    self.body = love.physics.newBody(World, self.x, self.y, "dynamic")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)
    self.fixture:setCategory(3)
    self.fixture:setMask(2)

    -- Calculates trajectory
    local sinDir = math.sin(direction)
    local cosDir = math.cos(direction)
    self.body:applyLinearImpulse(cosDir * self.speed, sinDir * self.speed)

    -- Inserts bullet into bulletList
    table.insert(Bullet.bulletList, self)
    return self
end

function Bullet:update(dt)
    self.x, self.y = self.body:getPosition()
    self.timer = self.timer + dt
    if self.timer >= self.lifeTime then
        self.dead = true
    end
end

function Bullet:explode()
    -- Marks the bullet as dead
    self.dead = true

    -- Converts from meters to pixels
    local blastRadiusPx = self.blastRadius * love.physics.getMeter()

    -- Visual and sound effects
    fireball.new(self.x, self.y, blastRadiusPx, self.isImplosion)
    sfx.effects["explosion"]:clone():play()

    -- Get all fixtures in a square
    World:queryBoundingBox(
        self.x - blastRadiusPx, self.y - blastRadiusPx,
        self.x + blastRadiusPx, self.y + blastRadiusPx,
        function (fixture)
            -- Get the body from the fixture
            local body = fixture:getBody()

            -- Distances
            local bx, by = body:getPosition()
            local dx = bx - self.x
            local dy = by - self.y
            local distance = math.sqrt(dx*dx + dy*dy)

            -- Avoids division by zero and avoids negative speed
            if distance == 0 or distance > blastRadiusPx then return true end

            local other = body:getUserData()
            if other.type and distance <= (blastRadiusPx * 0.9) / 3 then -- Must be at the yellow sphere (almost be directly hit) to actually trigger the props
                -- Goal
                if other.type == "Explodeme" and not other.locked then
                    levelLoader.gotonext = true
                    levelLoader.gotolevelid = other.levelId -- Allows going to specific level (useful for level hub)
                    levelLoader.hardmode = other.hardmode -- Allows going to hardmode levels
                    sfx.effects["explodeme"]:clone():play()
                    return true
                -- Button activated by near explosion
                elseif other.type == "ExplodeButton" then
                    other:activate()
                    return true
                -- Destroys fragile tiles
                elseif other.type == "Tile" and other.isFragile then
                    for i, t in ipairs(levelLoader.tiles) do
                        if t == other then
                            table.remove(levelLoader.tiles, i)
                            other:destroy()
                            return true
                        end
                    end
                -- Destroys fragile moving platforms
                elseif other.type == "MovingPlat" and other.isFragile then
                    other.isDead = true
                    return true
                end
            end

            -- Only applies speed to dynamic bodies that arent the bullet itseld
            if body:getType() ~= "dynamic" or body == self.body then return true end

            -- Normalize distances
            local nx = dx/distance
            local ny = dy/distance

            -- Exponential formula to calculate speed
            local t = math.max(0, 1.0 - (distance / blastRadiusPx))
            local curveSharpness = 3
            local speed = self.blastPower * (t ^ curveSharpness) * (self.isImplosion and -1.5 or 1)

            -- Kaboom!
            body:applyLinearImpulse(nx * speed, ny * speed)
            return true
        end
    )
end

function Bullet:draw()
    if self.isImplosion then
        love.graphics.setColor(self.invertedColor)
    else
        love.graphics.setColor(self.color)
    end

    love.graphics.rectangle("fill",
        self.x - self.width/2,
        self.y - self.height/2,
        self.width, self.height
    )
end

function Bullet:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
    for i = #Bullet.bulletList, 1, -1 do
        if Bullet.bulletList[i] == self then
            table.remove(Bullet.bulletList, i)
            break
        end
    end
end

function Bullet:clearAll()
    for _, b in ipairs(Bullet.bulletList) do
        b.dead = true
    end
end

return Bullet