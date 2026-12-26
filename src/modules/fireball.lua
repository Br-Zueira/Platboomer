local Fireball = {
    x = 0, y = 0, blastRadius = 3200,
    grow = 0.125, fade = 0.75, totalLifetime = 1,
    radius = 0, opacity = 1,
    timer = 0
}
Fireball.__index = Fireball

Fireball.fireballs = {}

-- Instance based

function Fireball.new(x, y, blastRadius, isImplosion)
    local self = setmetatable({}, Fireball)
    self.x = x
    self.y = y
    self.blastRadius = blastRadius
    self.isImplosion = isImplosion
    self.totalLifetime = self.grow + self.fade
    table.insert(Fireball.fireballs, self)
    return self
end

function Fireball:update(dt)
    self.timer = self.timer + dt
    if self.timer > self.totalLifetime then
        self:delete()
        return
    end

    local t = self.isImplosion and (self.totalLifetime - self.timer) or self.timer

    self.radius = math.min(1, t / self.grow) * (self.blastRadius * 0.75)
    self.opacity = math.max(0, math.min(0.5, self.fade - (t - self.grow)))
end

function Fireball:draw()
    love.graphics.setBlendMode("add")

    if self.isImplosion then
        love.graphics.setColor(0.0, 1.0, 1.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius)

        love.graphics.setColor(0.0, 0.5, 1.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius * 2/3)

        love.graphics.setColor(0.0, 0.0, 1.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius * 1/3)
    else
        love.graphics.setColor(1.0, 0.0, 0.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius)

        love.graphics.setColor(1.0, 0.5, 0.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius * 2/3)

        love.graphics.setColor(1.0, 1.0, 0.0, self.opacity)
        love.graphics.circle("fill", self.x, self.y, self.radius * 1/3)
    end

    love.graphics.setBlendMode("alpha")
end

function Fireball:delete()
    for i, f in ipairs(Fireball.fireballs) do
        if f == self then
            table.remove(Fireball.fireballs, i)
            return
        end
    end
end

-- Groupers

function Fireball.updateAll(dt)
    for i = #Fireball.fireballs, 1, -1 do
        Fireball.fireballs[i]:update(dt)
    end
end

function Fireball.drawAll()
    for _, f in ipairs(Fireball.fireballs) do
        f:draw()
    end
end

function Fireball.killAll()
    Fireball.fireballs = {}
end

return Fireball