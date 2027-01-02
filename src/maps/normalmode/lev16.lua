-- lev16.lua

local level = {}

level.data = { implosionShot = true, disableExplosionShot = true }

level.layout = {
    {1, 1, 1, 1, 1},
    {0, 0, 2, 0, 0},
}

level.props = {}

function invertLayout()
    local buffer = {}
    for i = #level.layout, 1, -1 do
        table.insert(buffer, level.layout[i])
    end
    level.layout = buffer
end

local rotatingPlatSize1 = 25
local rotatingPlatPlacement1 = 5 + rotatingPlatSize1/2

local rotatingPlatSize2 = 100
local rotatingPlatPlacement2 = rotatingPlatPlacement1 + rotatingPlatSize1/2 + rotatingPlatSize2/2 + 10

local rotatingPlatSize3 = 50
local rotatingPlatPlacement3 = rotatingPlatPlacement2 + rotatingPlatSize2/2 + rotatingPlatSize3/2 + 10

local staticPlatSize = 100
local staticPlatPlacement = math.ceil(rotatingPlatPlacement3 + rotatingPlatSize3/2 + staticPlatSize/2 + 20)

for _ = 1, rotatingPlatSize3/2 + 30 do
    table.insert(level.layout, {0})
end
local rotatingPlatY1 = -5
local rotatingPlatY2 = rotatingPlatY1
local rotatingPlatY3 = rotatingPlatY2 - rotatingPlatSize2/2 - rotatingPlatSize3/2 - 5
local staticPlatY = math.ceil(rotatingPlatY3) + 50
local explodemeMarginX = 30
local explodemeMarginY = 10

local staticPlatRow = {}
for _ = 1, staticPlatY - #level.layout - 1 do
    table.insert(level.layout, 1, {0})
end
for _ = 1, staticPlatPlacement do
    table.insert(staticPlatRow, 0)
end
for _ = 1, staticPlatSize do
    table.insert(staticPlatRow, 1)
end
table.insert(level.layout, staticPlatRow)

invertLayout()

local marginToFall = math.ceil(rotatingPlatSize2/2 + 10)
for i = 1, marginToFall do
    table.insert(level.layout, {0})
end

table.insert(level.props, { id = 11, x = 32*6, y = 32*(#level.layout - 5 - marginToFall), orientation = 0, data = { text = "Now u can only implode :) (Tip, press Space)", fontSize = 30 } } )

table.insert(level.props, { id = 11, x = 32*rotatingPlatPlacement1, y = 32*(#level.layout - rotatingPlatY1 - marginToFall - 5), orientation = 0, data = { text = "East", fontSize = 50 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement1 + 16, y = 32*(#level.layout - rotatingPlatY1 - marginToFall), orientation = 0, data = { width = 32*rotatingPlatSize1, spinningSpeed = 36 } } )

table.insert(level.props, { id = 11, x = 32*rotatingPlatPlacement2, y = 32*(#level.layout - rotatingPlatY2 - marginToFall - 5), orientation = 0, data = { text = "Northeast (More North Than East)", fontSize = 50 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement2 + 16, y = 32*(#level.layout - rotatingPlatY2 - marginToFall), orientation = 0, data = { width = 32*rotatingPlatSize2, spinningSpeed = 18 } } )

table.insert(level.props, { id = 11, x = 32*rotatingPlatPlacement3, y = 32*(-20), orientation = 0, data = { text = "[BELOW HERE]", fontSize = 250 } } )
table.insert(level.props, { id = 11, x = 32*rotatingPlatPlacement3, y = 32*(-5), orientation = 0, data = { text = "East, With A Touch Of North", fontSize = 50 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement3 + 16, y = 32*(0), orientation = 0, data = { width = 32*rotatingPlatSize3, spinningSpeed = -36 } } )

table.insert(level.props, { id = 11, x = 32*(staticPlatPlacement + staticPlatSize/2), y = 32*(-5), orientation = 0, data = { text = "East, With A Touch Of North", fontSize = 50 } } )
table.insert(level.props, { id = 7, x = 32*(staticPlatPlacement + staticPlatSize/2), y = 32*1, orientation = 0, data = { height = 32*staticPlatSize, spinningSpeed = 9} })
table.insert(level.props, { id = 2, x = 32*(staticPlatPlacement + staticPlatSize + explodemeMarginX) + 16, y = 32*(-explodemeMarginY) + 16, orientation = 0, data = {} } )

return level