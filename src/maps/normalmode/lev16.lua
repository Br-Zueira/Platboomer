-- lev16.lua

local level = {}

level.data = { implosionShot = true, disableExplosionShot = true }

level.layout = {
    {0, 0, 2, 0, 0},
    {1, 1, 1, 1, 1},
}

level.props = {}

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
local staticPlatY = math.ceil(rotatingPlatY3)

local staticPlatRow = {}
for _ = 1, staticPlatY - #level.layout - 1 do
    table.insert(level.layout, 1, {0})
end
for _ = 1, staticPlatPlacement do
    table.insert(staticPlatRow, 0)
end
for i = 1, staticPlatSize do
    table.insert(staticPlatRow, 1)
    table.insert(level.props, { id = 3, x = 32*(staticPlatSize + i - 1) + 16, y = 32*(staticPlatY - 1) + 16, orientation = 0, data = {} } )
end
table.insert(level.layout, 1, staticPlatRow)

-- TODO: Make the platform actually appear higher rather than below spawn height (invert level.layout I assume)

table.insert(level.props, { id = 11, x = 32*6, y = -32*3, orientation = 0, data = { text = "Now u can only implode :)", fontSize = 30 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement1 + 16, y = 32*rotatingPlatY1, orientation = 0, data = { width = 32*rotatingPlatSize1, spinningSpeed = 36 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement2 + 16, y = 32*rotatingPlatY2, orientation = 0, data = { width = 32*rotatingPlatSize2, spinningSpeed = 18 } } )
table.insert(level.props, { id = 12, x = 32*rotatingPlatPlacement3 + 16, y = 32*rotatingPlatY3, orientation = 0, data = { width = 32*rotatingPlatSize3, spinningSpeed = 36 } } )

return level