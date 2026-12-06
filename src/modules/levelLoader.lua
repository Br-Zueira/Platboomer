local tile = require("modules.tile")

local levelLoader = {}

levelLoader.tiles = {}
levelLoader.props = {}

levelLoader.constructors = {
    [1] = require("props.crate")
}

function levelLoader.loadLevel(levelname, player, bulletList)
    local meter = love.physics.getMeter()
    local level = require("maps." .. levelname)

    -- Unload existing level
    for _, prop in ipairs(levelLoader.props) do
        prop:delete()
    end

    for _, tile in ipairs(levelLoader.tiles) do
        tile:delete()
    end

    for _, bullet in ipairs(bulletList) do
        bullet.dead = true
    end

    levelLoader.props = {}
    levelLoader.tiles = {}

    for i = 1, #level.layout, 1 do
        for j = 1, #level.layout[i], 1 do
            local id = level.layout[i][j]
            local x = (j - 1) * meter
            local y = (i - 1) * meter
            if id == 1 then
                table.insert(levelLoader.tiles, tile.new(x, y))
            elseif id == 2 then
                player.body:setLinearVelocity(0, 0)
                player.body:setPosition(x, y)
            end
        end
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