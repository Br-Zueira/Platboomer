local Explodeme = {
    x = 0, y = 0,
    width = 32, height = 32,
    color = {0.0, 0.75, 1.0, 1.0}, lockedColor = {0.0, 0.25, 0.5, 1.0},
    type = "Explodeme"
}
Explodeme.__index = Explodeme

local registry = require("modules.registry")

function Explodeme.new(x, y, _, data)
    local self = setmetatable({}, Explodeme)
    self.x = x
    self.y = y
    self.levelId = data.levelId
    self.hideLevel = data.hideLevel
    self.hardmode = data.hardmode
    self.locked = data.locked
    self.body = love.physics.newBody(World, self.x, self.y, "static")
    self.body:setUserData(self)
    self.shape = love.physics.newRectangleShape(self.width, self.height)
    self.fixture = love.physics.newFixture(self.body, self.shape, 1.0)
    self.fixture:setUserData(self)

    -- Preloads necessary variables for rendering the explodeme associated level, if any
    if self.levelId then
        local levelData = registry.savefile[tostring(self.levelId)]
        local specificLeveldata = levelData and levelData[self.hardmode and "hard" or "normal"] or nil

        local deaths = specificLeveldata and specificLeveldata.deaths or "--"
        local bullets = specificLeveldata and specificLeveldata.bullets or "--"
        local time = "--"
        if specificLeveldata and specificLeveldata.time then
            local totalMilliseconds = math.floor(specificLeveldata.time * 1000)
            local hours = math.floor(totalMilliseconds / 3600000)
            local minutes = math.floor(totalMilliseconds / 60000) % 60
            local seconds = math.floor(totalMilliseconds / 1000) % 60
            local milliseconds = totalMilliseconds % 1000

            if hours > 0 then
                time = string.format("%02d:%02d:%02d.%03d", hours, minutes, seconds, milliseconds)
            else
                time = string.format("%02d:%02d.%03d", minutes, seconds, milliseconds)
            end
        end
        self.text = "Level " .. self.levelId .. 
                    "\nLeast deaths: " .. deaths ..
                    "\nLeast bullets: " .. bullets ..
                    "\nLeast time: " .. time
        self.font = love.graphics.newFont(20)
        self.textWidth = self.font:getWidth(self.text)
        self.textHeight = self.font:getHeight()
    end
    return self
end

function Explodeme:draw()
    if self.locked then 
        love.graphics.setColor(self.lockedColor)
    else 
        love.graphics.setColor(self.color)
    end

    love.graphics.rectangle("fill",
        self.x - self.width/2, self.y - self.height/2,
        self.width, self.height
    )

    -- Renders the explodeme associated level, if any
    if self.levelId and not self.hideLevel then
        love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
        love.graphics.setFont(self.font)
        love.graphics.printf(self.text, self.x - self.textWidth/2, self.y - self.textHeight*3 - self.height - 10, self.textWidth, "center")
    end
end

function Explodeme:destroy()
    if self.body then self.body:destroy() end
    self.body = nil
    self.fixture = nil
    self.shape = nil
end

return Explodeme