-- lev14.lua

local level = {}

local levelHeight = 17

level.data = { implosionShot = true }
level.layout = {}
level.props = {
    { id = 7, x = -32*5 + 16, y = 32*(levelHeight/2 + 1), orientation = 0, data = { height = 32*levelHeight, followXSpeed = 32*5, behindFactor = 0.95 } } -- Laser that follows player fast (like a chase level)
}

-- Helper functions
local function fill(row, content, amount)
    for _ = 1, amount do
        table.insert(row, content)
    end
end

local function insertGap(row, size, isBottom)
    if not isBottom then
        local laser = { id = 7, x = 32*(#row + size/2), y = 16, orientation = 90, data = { height = 32*size } }
        table.insert(level.props, laser)
    end

    fill(row, 0, size)
end

local function insertSurface(row, size)
    fill(row, 1, size)
end

local function insertSection(topr, bottomr, width, isGap1, isGap2)
    if isGap1 then
        insertGap(topr, width, false)
    else
        insertSurface(topr, width)
    end

    if isGap2 then
        insertGap(bottomr, width, true)
    else
        insertSurface(bottomr, width)
    end
end

-- Settings
local initialPlatSize = 20
local endPlatSize = 20
local betweenPlat = 80
local spawnMargin = 5
local protectionHeight = 7
local explodemeMarginX = 3
local explodemeMarginY = 2

-- Actual magic
local topRow = {1}
local bottomRow = {1}

-- Level design
insertSection(topRow, bottomRow, initialPlatSize)
insertSection(topRow, bottomRow, 250, false, true)
insertSection(topRow, bottomRow, betweenPlat, true, false)
insertSection(topRow, bottomRow, 90, true, true)
insertSection(topRow, bottomRow, betweenPlat, true, false)
insertSection(topRow, bottomRow, 250, false, true)
insertSection(topRow, bottomRow, 50, true, true)
insertSection(topRow, bottomRow, betweenPlat, true, false)
insertSection(topRow, bottomRow, 250, false, true)
insertSection(topRow, bottomRow, betweenPlat, true, false)
insertSection(topRow, bottomRow, 90, true, true)
insertSection(topRow, bottomRow, endPlatSize)

-- Calculates level width (uses average to compensate if somehow they're different)
local levelWidth = (#topRow + #bottomRow)/2

-- Inserts all rows
table.insert(level.layout, topRow)
for _ = 1, levelHeight do -- Needed because Lua shares tables by reference
    local middleRow = {1}
    fill(middleRow, 0, levelWidth - 2)
    table.insert(middleRow, 1)
    table.insert(level.layout, middleRow)
end
table.insert(level.layout, bottomRow)

-- Sets up protection for explodeme
local bounder = #level.layout - 1
for i = bounder - protectionHeight, bounder do
    level.layout[i][levelWidth - explodemeMarginX*2 - 2] = 1
end

-- Puts explodeme
local x = 32*(levelWidth - explodemeMarginX - 2) + 16
local y = 32*(#level.layout - explodemeMarginY - 2) + 16
local explodeme = { id=2, x=x, y=y, orientation=0, data = { hardmode = true } }
table.insert(level.props, explodeme)

-- Puts spawnpoint
level.layout[levelHeight + 1][spawnMargin + 2] = 2

return level