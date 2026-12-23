-- lev9.lua

local level = {}

level.data = {
    maxShots = 11
}

level.layout = {}

local function platform(width, offset)
    local p = {}
    for _ = 1, offset do
        table.insert(p, 0)
    end
    for _ = 1, width do
        table.insert(p, 3)
    end
    table.insert(level.layout, p)
    return p
end

local function gap(height)
    for _ = 1, height do
        table.insert(level.layout, {0})
    end
end

local function spawnGap(width)
    local g = {}
    for _ = 1, width do
        table.insert(g, 0)
    end
    table.insert(g, 2)
    table.insert(level.layout, g)
end

local platformWidth = 5
local platformOffset = 25
local gapHeight = 18
local gapWidth = 75
local secondaryPlatformWidth = 8
local horizontalPatternRepetition = 5

local firstLayer = platform(platformWidth, platformOffset)
gap(gapHeight)
platform(platformWidth, 0)
gap(gapHeight)
platform(platformWidth, platformOffset)
gap(gapHeight)
platform(platformWidth, 0)
gap(gapHeight)
platform(platformWidth, platformOffset)
gap(gapHeight - 1)
spawnGap(math.floor(platformWidth/2))
platform(platformWidth, 0)

for _ = 1, horizontalPatternRepetition do
    for _ = 1, gapWidth do
        table.insert(firstLayer, 0)
    end 
    for _ = 1, secondaryPlatformWidth do
        table.insert(firstLayer, 3)
    end
end

level.props = {
    { id = 2, x = 32*(platformOffset + platformWidth + (gapWidth + secondaryPlatformWidth)*horizontalPatternRepetition) + 16, y = 16, orientation = 0, data = { hardmode = true } }
}

return level