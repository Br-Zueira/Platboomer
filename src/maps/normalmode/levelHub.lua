-- levelHub.lua

local level = {}
local registry = require("modules.registry")

level.layout = {
    {0, 0, 2, 0, 0},
}

local data = registry.savefile[tostring("EOG")]
local unlocked = data and data["normal"] and type(data["normal"]) == "table"
level.props = {
    { id = 11, x = -32*3 + 16, y = -32*4, orientation = 0, data = { text = "Go to hard mode", fontSize = 20 } },
    { id = 2, x = -32*3 + 16, y = -32*2 -16, orientation = 0, data = { levelId = "LevelHUB", hideLevel = true, hardmode = true, locked = not unlocked } },

    { id = 11, x = 32*10, y = -32*4, orientation = 0, data = { text = "Welcome to Platboomer!\nExplode one of the explodeme to select a level", fontSize = 20 } },
}

local i = 1
local platform = {}
local gap = 10
local explodeMeHeight = 10

while registry.levelSchema[i] do
    -- Explodeme list
    local data = registry.savefile[tostring(i - 1)]
    local unlocked = i == 1 or (data and data["normal"] and type(data["normal"]) == "table")
    table.insert(level.props, { id = 2, x = 32*(i*(gap+1)) + 16, y = -32*explodeMeHeight -16, orientation = 0, data = { levelId = i, locked = not unlocked } })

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