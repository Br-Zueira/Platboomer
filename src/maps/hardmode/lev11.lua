-- lev11.lua

local level = {}

level.layout = {{2}}

local travellingDist = 100
local travelPlatWidth = 5
local travelPlatSpeed = 5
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
    { id = 12, x = -32*1 + 16, y = 32*height + 16, orientation = 0, data = { width = 32*travelPlatWidth, speed = 32*travelPlatSpeed, endPos = { x = 32*(travellingDist + endPlatWidth) + 16, y = 32*height + 16}, isOnePass = true } }, -- Moving platform

    { id = 13, x = 32*20 + 16, y = 32*(height - 2) + 16, orientation = 0, data = {} }, -- Saw

    { id = 7, x = 32*40 + 16, y = 32*height + 16, orientation = 0, data = { height = 32*30 } }, -- Laser to jump over

    { id = 3, x = 32*80, y = 32*(height - 11) + 16, orientation = 0, data = {} }, -- Spike over explode button to avoid exploit
    { id = 6, x = 32*80, y = 32*(height - 10), orientation = 180, data = { name = "explodeBtn", cooldown = 2 } }, -- Explode Button to deactivate laser
    { id = 7, x = 32*(travellingDist - 2) + 16, y = -32*((10000 / 2) - 1 - height), orientation = 0, data = { activatorName = "explodeBtn", height = 32*10000 } }, -- Laser to deactivate

    { id = 7, x = 32*travellingDist + 16, y = 32*((height / 2) + 1), orientation = 0, data = { height = 32*height } }, -- Laser (instincts player to jump, consequentially going to the final platform even if its out of screen)
    { id = 2, x = 32*(travellingDist + endPlatWidth - 2) + 16, y = -32*2, orientation = 0, data = { hardmode = true } }, -- Explodeme
}

-- Column of saws with a gap to pass through
local thingHeightToGap = 11
local thingGap = 4
local thingSecondHeight = 50

for i = 0, thingHeightToGap - 1 do
    table.insert(level.props, { id = 13, x = 32*60 + 16, y = 32*(height - 2 - i) + 16, orientation = 0, data = {} })
end
for i = thingHeightToGap + thingGap, thingSecondHeight do
    table.insert(level.props, { id = 13, x = 32*60 + 16, y = 32*(height - 2 - i) + 16, orientation = 0, data = {} })
end

return level