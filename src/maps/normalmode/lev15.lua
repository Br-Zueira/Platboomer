-- lev14.lua

local level = {}

-- Configs

local levelWidth = 20
local endPlatHeight = 20
local endPlatWidth = 40
local explodemeMarginX = 10
local explodemeMarginY = 10

level.data = { implosionShot = true }
level.layout = {}
level.props = {}

-- Helpers

local function insertBegin()
    local firstRow = {1, 1}
    for _ = 1, levelWidth - 1 do
        table.insert(firstRow, 0)
    end
    table.insert(firstRow, 1)

    local spawnRow = {1, 2}
    for _ = 1, levelWidth - 1 do
        table.insert(spawnRow, 0)
    end
    table.insert(spawnRow, 1)

    table.insert(level.layout, firstRow)
    table.insert(level.layout, spawnRow)
end

local function insertSection(height, isLeftGap, isRightGap)
    for _ = 1, height do
        local row = {isLeftGap and 0 or 1}
        for _ = 1, levelWidth do
            table.insert(row, 0)
        end
        table.insert(row, isRightGap and 0 or 1)
        table.insert(level.layout, row)
    end
end

local function insertEnd()
    local lastRow = level.layout[#level.layout]
    for _ = 1, endPlatWidth do
        table.insert(lastRow, 1)
    end

    insertSection(endPlatHeight, false, true)
    for i = #level.layout - endPlatHeight, #level.layout do
        local row = level.layout[i]
        for _ = 1, endPlatWidth - 1 do
            table.insert(row, 0)
        end
        table.insert(row, 1)
    end

    local ceiling = {}
    for _ = 1, levelWidth + endPlatWidth + 2 do
        table.insert(ceiling, 1)
    end
    table.insert(level.layout, ceiling)
end

local function reverseLayout()
    local buffer = {}
    for i = #level.layout, 1, -1 do
        local row = level.layout[i]
        table.insert(buffer, row)
    end
    level.layout = buffer
end

insertBegin()
    insertSection(20)

    insertSection(50, false, true)
    insertSection(50, true, false)
    insertSection(30, true, true)

    insertSection(20)

    insertSection(50, true, true)
    insertSection(30, true, false)

    insertSection(10, false, true)
    insertSection(10, true, false)
    insertSection(10, false, true)
    insertSection(10, true, false)
    insertSection(10, false, true)
    insertSection(10, true, false)
    insertSection(10, false, true)
    insertSection(10, true, false)
    insertSection(10, false, true)
    insertSection(10, true, false)

    insertSection(10, false, true)
    insertSection(10, true, true)
    insertSection(10, false, true)
    insertSection(10, true, true)
    insertSection(10, false, true)
    insertSection(10, true, true)
    insertSection(10, false, true)
    insertSection(10, true, true)
    insertSection(10, false, true)
    insertSection(10, true, true)

    insertSection(300)
    local rotatingLaserHeight1 = #level.layout - 50
    local rotatingLaserHeight2 = rotatingLaserHeight1 + levelWidth + 15
    local rotatingLaserHeight3 = rotatingLaserHeight2 + levelWidth + 15
    local rotatingLaserHeight4 = rotatingLaserHeight3 + levelWidth + 15
    local rotatingLaserHeight5 = rotatingLaserHeight4 + levelWidth + 35

    insertSection(200)
insertEnd()

reverseLayout()

-- Rotating laser sequence
table.insert(level.props, { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout - rotatingLaserHeight1), orientation = 90, data = { height = 32*levelWidth, spinningSpeed = 36 } })
table.insert(level.props, { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout - rotatingLaserHeight2), orientation = 90, data = { height = 32*levelWidth, spinningSpeed = 72 } })
table.insert(level.props, { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout - rotatingLaserHeight3), orientation = 90, data = { height = 32*levelWidth, spinningSpeed = 144 } })
table.insert(level.props, { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout - rotatingLaserHeight4), orientation = 90, data = { height = 32*levelWidth, spinningSpeed = 288 } })
table.insert(level.props, { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout - rotatingLaserHeight5), orientation = 90, data = { height = 32*levelWidth, spinningSpeed = -180 } })

-- Laser that follows player fast (like a chase level)
local chasingLaserWidth = levelWidth + 100
local chasingLaser = { id = 7, x = 32*(levelWidth/2 + 1), y = 32*(#level.layout + 5), orientation = 90, data = { height = 32*chasingLaserWidth, followYSpeed = 32*3 } }
table.insert(level.props, chasingLaser)

-- Goal
local explodeme = { id = 2, x = 32*(levelWidth + endPlatWidth - explodemeMarginX) + 16, y = 32*(endPlatHeight - explodemeMarginY) + 16, orientation = 0, data = {} }
table.insert(level.props, explodeme)

return level