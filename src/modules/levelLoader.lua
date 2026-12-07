local tile = require("modules.tile")
local bullet = require("modules.bullet")

local levelLoader = {}

levelLoader.tiles = {}
levelLoader.props = {}
levelLoader.loadedLevel = ""
levelLoader.levelHeight = 0

levelLoader.constructors = {
    [1] = require("props.crate")
}

function levelLoader.loadLevel(levelname, player)
    local meter = love.physics.getMeter()
    local level = require("maps." .. levelname)

    levelLoader.loadedLevel = levelname

    -- Unload existing level
    for _, prop in ipairs(levelLoader.props) do
        prop:destroy()
    end

    for _, tile in ipairs(levelLoader.tiles) do
        tile:destroy()
    end

    for _, bullet in ipairs(bullet.bulletList) do
        bullet.dead = true
    end

    levelLoader.props = {}
    levelLoader.tiles = {}

    for i = 1, #level.layout, 1 do
        local row = level.layout[i]
        local j = 1
        while j <= #row do
            local id = row[j]

            if id == 1 then
                local startCol = j
                while j <= #row and row[j] == 1 do
                    j = j + 1
                end
                local endCol = j - 1
                local numTiles = (endCol - startCol + 1)

                local width = meter * numTiles
                local height = meter
                local x = ((startCol - 1) * meter) + (width/2)
                local y = ((i - 1) * meter) + (height/2)

                table.insert(levelLoader.tiles, tile.new(x, y, width, height))
            elseif id == 2 then
                player.body:setLinearVelocity(0, 0)

                local x = (j - 1) * meter
                local y = (i - 1) * meter + 2

                player.body:setPosition(x, y)
                j = j + 1
            else
                j = j + 1
            end
        end
        levelLoader.levelHeight = i * meter
    end

    for _, prop in ipairs(level.props) do
        if levelLoader.constructors[prop.id] then
            local p = levelLoader.constructors[prop.id].new(prop.x, prop.y, prop.orientation, prop.data)
            table.insert(levelLoader.props, p)
        end
    end
end

function levelLoader.update(dt)
    for _, prop in ipairs(levelLoader.props) do
        if prop.update then prop:update(dt) end
    end
end

function levelLoader.draw()
    for _, tile in ipairs(levelLoader.tiles) do
        tile:draw()
    end
    for _, prop in ipairs(levelLoader.props) do
        prop:draw()
    end
end

return levelLoader