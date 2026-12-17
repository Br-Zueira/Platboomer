-- levelHub.lua

local level = {}
local registry = require("modules.registry")

level.layout = {
    {0, 0, 2, 0, 0},
}

level.props = {
    { id = 11, x = -32*3 + 16, y = -32*4, orientation = 0, data = { text = "Go back to normal mode", fontSize = 20 } },
    { id = 2, x = -32*3 + 16, y = -32*2 -16, orientation = 0, data = { levelId = "LevelHUB", hideLevel = true } },

    { id = 11, x = 32*10, y = -32*4, orientation = 0, data = { text = "Welcome to Platboomer but on hard mode!\nExplode one of the explodeme to select a level", fontSize = 20, color = {1.0, 0.0, 0.0, 1.0} } }
}

local i = 1
local platform = {}
local gap = 10
local explodeMeHeight = 10

while registry.levelSchema[i] do
    -- Explodeme list
    local data = registry.savefile[tostring(i - 1)]
    local unlocked = i == 1 or (data and data["hard"] and type(data["hard"]) == "table")
    table.insert(level.props, { id = 2, x = 32*(i*(gap+1)) + 16, y = -32*explodeMeHeight -16, orientation = 0, data = { levelId = i, hardmode = true, locked = not unlocked } })

    -- Tiles
    for _ = 1, gap + 1 do
        table.insert(platform, 1)
    end

    i = i + 1
end
for _ = 1, gap + 1 do
    table.insert(platform, 1)
end

table.insert(level.layout, platform)

return level