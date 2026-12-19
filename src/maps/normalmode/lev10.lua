-- lev10.lua

local level = {}

level.data = {
    maxShots = 10
}

level.layout = {
    {1, 0, 0, 2},
}

local ceiling = {}
local layer = {}
local function platform(size)
    for _ = 1, size do
        table.insert(layer, 1)
    end
end
local function gap(size)
    for _ = 1, size do
        table.insert(layer, 0)
    end
end

local platformSize = 250
local height = 30
platform(10)
gap(10)
platform(platformSize)
gap(12)
platform(platformSize)
gap(14)
platform(platformSize)
gap(16)
platform(platformSize)

for _ = 1, #layer do
    table.insert(ceiling, 1)
end

table.insert(level.layout, 1, ceiling)
for _ = 1, height do
    table.insert(level.layout, 2, {1})
end
table.insert(level.layout, layer)

level.props = {
    { id = 10,  x = 32*6 + 16, y = 32*20 + 16, orientation = 0, data = { amount = 3 } },
    { id = 4, x = 32*(#layer - 8) + 16, y = 32*(height + 2) - 8, orientation = 0, data = { name = "pushBtn" } },
    { id = 5, x = 32*(#layer - 1) + 16, y = 32*(height/2 + 1) + 16, orientation = 0, data = { activatorName = "pushBtn", height = (height + 1)*32 } },
    { id = 2, x = 32*(#layer + 5) + 16, y = 32*(height + 5) + 16, data = {} }
}

return level