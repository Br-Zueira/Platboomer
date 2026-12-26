-- lev13.lua

local level = {}

level.data = { 
    implosionShot = true
}

level.layout = {}

local levelHeight = 20
local spawnPlatform = 20
local spawnMargin = 5
local gapWidth = 122
local goalPlatform = 8
local explodemeMarginX = 3
local explodemeMarginY = 2
local protectionHeight = 15
local protectionMargin = 3
local textMarginX = 10
local textMarginY = 8

local ceiling = {1}
local wall = {1}
local wallProtection = {1}
local spawnRow = {1}
local bottomRow = {1}

-- Ceiling
for _ = 1, spawnPlatform + gapWidth + goalPlatform + 1 do
    table.insert(ceiling, 1)
end

-- Wall row standard
for _ = 1, spawnPlatform + gapWidth + goalPlatform do
    table.insert(wall, 0)
end
table.insert(wall, 1)

-- Wall row with protection
for _ = 1, spawnPlatform + gapWidth + goalPlatform - protectionMargin - explodemeMarginX - 2 do
    table.insert(wallProtection, 0)
end
table.insert(wallProtection, 1)
for _ = 1, protectionMargin + explodemeMarginX + 1 do
    table.insert(wallProtection, 0)
end
table.insert(wallProtection, 1)

-- Wall row with spawnpoint
for _ = 1, spawnMargin do
    table.insert(spawnRow, 0)
end
table.insert(spawnRow, 2)
for _ = 1, spawnPlatform - spawnMargin - 1 + gapWidth + goalPlatform - protectionMargin - explodemeMarginX - 2 do
    table.insert(spawnRow, 0)
end
table.insert(spawnRow, 1)
for _ = 1, protectionMargin + explodemeMarginX + 1 do
    table.insert(spawnRow, 0)
end
table.insert(spawnRow, 1)

-- Bottom row (spawn platform + gap + end platform)
for _ = 1, spawnPlatform do
    table.insert(bottomRow, 1)
end
for _ = 1, gapWidth do
    table.insert(bottomRow, 0)
end
for _ = 1, goalPlatform + 1 do
    table.insert(bottomRow, 1)
end

-- Placement of everything
table.insert(level.layout, ceiling)
for _ = 1, levelHeight - protectionHeight - 1 do
    table.insert(level.layout, wall)
end
for _ = 1, protectionHeight - 1 do
    table.insert(level.layout, wallProtection)
end
table.insert(level.layout, spawnRow)
table.insert(level.layout, bottomRow)

local rotatingLaserPlacement = spawnPlatform + levelHeight/2 + 5
local spikePlacement = rotatingLaserPlacement + 20
local jumpLaserPlacement = spikePlacement + 5

local rotatingLaserSmallHeight = 10
local rotatingLaserSmallPlacement = jumpLaserPlacement + rotatingLaserSmallHeight/2 + 10
local rotatingLaserSmallPlacement2 = rotatingLaserSmallPlacement + rotatingLaserSmallHeight + 3
local rotatingLaserSmallPlacement3 = rotatingLaserSmallPlacement2 + rotatingLaserSmallHeight + 3

local rotatingPlatPlacement = rotatingLaserSmallPlacement3 + levelHeight + 5

level.props = {
    { id = 11, x = 32*(1 + textMarginX) + 16, y = 32*(#level.layout - textMarginY) + 16, orientation = 0, data = { text = "You already know how to do this :)", fontSize = 30 } },

    { id = 7, x = -32*10 + 16, y = 32*(#level.layout/2), orientation = 0, data = { height = 32*(#level.layout - 2), followXSpeed = 32*2 } },

    { id = 7, x = 32*rotatingLaserPlacement + 16, y = 32*(levelHeight/2 + 1) + 16, orientation = 0, data = { height = 32*levelHeight, spinningSpeed = 180 } },
    { id = 3, x = 32*spikePlacement + 16, y = 32*1 + 8, orientation = 180, data = {} },
    { id = 7, x = 32*jumpLaserPlacement + 16, y = 32*1.5, orientation = 0, data = { height = 32*1 } },
    { id = 7, x = 32*rotatingLaserSmallPlacement + 16, y = 32*0 + 16, orientation = 0, data = { height = 32*rotatingLaserSmallHeight, spinningSpeed = -120 } },
    { id = 7, x = 32*rotatingLaserSmallPlacement2 + 16, y = 32*0 + 16, orientation = 0, data = { height = 32*rotatingLaserSmallHeight, spinningSpeed = -180 } },
    { id = 7, x = 32*rotatingLaserSmallPlacement3 + 16, y = 32*0 + 16, orientation = 0, data = { height = 32*rotatingLaserSmallHeight, spinningSpeed = -240 } },

    { id = 12, x = 32*rotatingPlatPlacement + 16, y = 32*(levelHeight/2 + 1) + 16, orientation = 0, data = { height = 32*levelHeight, spinningSpeed = -45 } },

    { id = 2, x = 32*(spawnPlatform + gapWidth + goalPlatform - explodemeMarginX) + 16, y = 32*(#level.layout - explodemeMarginY - 2) + 16, orientation = 0, data = { hardmode = true } },
}

return level