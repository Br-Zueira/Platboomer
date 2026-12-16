-- lev1.lua

local level = {}

level.layout = {}

local meter = love.physics.getMeter()

local platform = 30
local gap = 80
local secondPlatform = 20
local climbWidth = 80
local climbHeight = 100
local levelDepth = 20
local spawnX = 5

local l1 = {}
for _ = 1, platform + gap + secondPlatform do
    table.insert(l1, 0)
end
for _ = 1, climbWidth do
    table.insert(l1, 1)
end
for _ = 1, climbHeight - 1 do
    table.insert(level.layout, l1)
end

local spawnL1 = {}
for _ = 1, spawnX - 1 do
    table.insert(spawnL1, 0)
end
table.insert(spawnL1, 2)
for _ = 1, platform + gap + secondPlatform - spawnX do
    table.insert(spawnL1, 0)
end
for _ = 1, climbWidth do
    table.insert(spawnL1, 1)
end
table.insert(level.layout, spawnL1)

local l2 = {}
for _ = 1, platform do
    table.insert(l2, 1)
end
for _ = 1, gap do
    table.insert(l2, 0)
end
for _ = 1, secondPlatform + climbWidth do
    table.insert(l2, 1)
end
for _ = 1, levelDepth do
    table.insert(level.layout, l2)
end

local explodemeRecoil = 5
local explodeMeHeight = 3
level.props = {
    { id = 2, x = meter*(platform + gap + secondPlatform + climbWidth - explodemeRecoil) + 16, y = -meter*(explodeMeHeight), orientation = 0, data = { hardmode = true } },
    { id = 7, x = -32*5, y = 0, orientation = 0, data = { height = 32*10000, followXSpeed = 50, behindFactor = 0.6 } },
}

local pileWidth = 3
local pileHeight = 20
local pilePos = 20
for i = 1, pileWidth do
    for j = 1, pileHeight do
        local crate = { id = 1, x = meter*(platform + gap + secondPlatform + pilePos + (i-1)) + (i-1) + 16, y = -meter*(pileHeight+(j-1)) - 16 - j, orientation = 0, data = {} }
        table.insert(level.props, crate)
    end
end

return level