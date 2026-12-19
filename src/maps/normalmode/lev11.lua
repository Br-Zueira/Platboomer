-- lev11.lua

local level = {}

level.layout = {{2}}

local travellingDist = 100
local travelPlatWidth = 5
local travelPlatSpeed = 3
local endPlatWidth = 30
local height = 19

local row = {}
for _ = 1, travellingDist do
    table.insert(row, 0)
end
for _ = 1, endPlatWidth do
    table.insert(row, 1)
end
table.insert(level.layout, 1, row)

for _ = 1, height - 1 do
    table.insert(level.layout, 2, {0})
end

level.props = {
    { id = 12, x = -32*1 + 16, y = 32*height + 16, orientation = 0, data = { width = 32*travelPlatWidth, speed = 32*travelPlatSpeed, endPos = { x = 32*(travellingDist + endPlatWidth) + 16, y = 32*height + 16, isOnePass = true } } },

    { id = 7, x = 32*40 + 16, y = 32*height + 16, orientation = 0, data = { height = 32*30 } },

    { id = 7, x = 32*travellingDist + 16, y = 32*((height / 2) + 1), orientation = 0, data = { height = 32*height } },
    { id = 2, x = 32*(travellingDist + endPlatWidth - 2) + 16, y = -32*2, orientation = 0, data = {} },

    { id = 13, x = 32*20 + 16, y = 32*(height - 2) + 16, orientation = 0, data = {} },
}

return level