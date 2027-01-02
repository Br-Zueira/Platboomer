local tile = require("modules.tile")
local registry = require("modules.registry")
local fireball = require("modules.fireball")
local save = require("modules.save")

local levelLoader = {}

levelLoader.tiles = {}
levelLoader.props = {}
levelLoader.loadedLevel = 0
levelLoader.levelHeight = 0
levelLoader.gotonext = false
levelLoader.hardmode = false
levelLoader.gotolevelid = nil
levelLoader.comingFromHub = false
levelLoader.loadedLevelHard = false
levelLoader.bulletClear = function() end

-- Loads saved data
local savefile = save.loadJson("save")
if not savefile then savefile = {} end
registry.savefile = savefile

levelLoader.constructors = {
    [1] = require("props.crate"),
    [2] = require("props.explodeme"),
    [3] = require("props.spike"),
    [4] = require("props.pushButton"),
    [5] = require("props.door"),
    [6] = require("props.explodeButton"),
    [7] = require("props.laser"),
    [8] = require("props.clocker"),
    [9] = require("props.fizzler"),
    [10] = require("props.dispenser"),
    [11] = require("props.label"),
    [12] = require("props.movingPlat"),
    [13] = require("props.saw")
}

levelLoader.levelSchema = {
    -- Level hub (duh)
    ["LevelHUB"] = "levelHub",

    -- Campaign levels
    [1] = "lev1",
    [2] = "lev2",
    [3] = "lev3",
    [4] = "lev4",
    [5] = "lev5",
    [6] = "lev6",
    [7] = "lev7",
    [8] = "lev8",
    [9] = "lev9",
    [10] = "lev10",
    [11] = "lev11",
    [12] = "lev12",
    [13] = "lev13",
    [14] = "lev14",
    [15] = "lev15",
    [16] = "lev16",

    -- End Of Game, similar to EOL - "End Of File"
    ["EOG"] = "ending",
}
registry.levelSchema = levelLoader.levelSchema

function levelLoader.init(bulletClear)
    levelLoader.bulletClear = bulletClear
end

function levelLoader.loadLevel(levelid)
    -- Resets state
    levelLoader.gotolevelid = nil
    levelLoader.gotonext = false
    registry.player.remainingShots = math.huge

    -- Manages save
    local isNewLevel = levelLoader.loadedLevel ~= levelid and levelLoader.loadedLevel ~= 0
    if isNewLevel and not levelLoader.comingFromHub then
        -- Information to access the correct data slot
        local key = tostring(levelLoader.loadedLevel)
        local mode = levelLoader.loadedLevelHard and "hard" or "normal"

        -- Avoids nil accessing error
        if not savefile[key] then savefile[key] = {} end

        -- Actually save things
        local data = savefile[key][mode]
        savefile[key][mode] = {
            deaths = math.min((data and data.deaths) or math.huge, registry.player.levelDeaths),
            bullets = math.min((data and data.bullets) or math.huge, registry.player.levelBullets),
            time = math.min((data and data.time) or math.huge, registry.player.levelTime)
        }
        save.saveJson("save", savefile)
    end
    registry.savefile = savefile

    -- Resets state
    registry.player.levelDeaths = 0
    registry.player.levelBullets = 0
    registry.player.levelTime = 0
    registry.player.vitalProp = nil
    registry.player.implosionShot = false
    registry.player.explosionShot = true
    levelLoader.comingFromHub = false

    -- Loads the new level
    local levelname = levelLoader.levelSchema[levelid]
    local level = {}
    local modulePath = ""
    if levelLoader.isCurrentLevelHardmode then
        modulePath = "maps.hardmode." .. levelname
    else
        modulePath = "maps.normalmode." .. levelname
    end

    package.loaded[modulePath] = nil
    level = require(modulePath)

    levelLoader.loadedLevelHard = levelLoader.isCurrentLevelHardmode and true or false
    levelLoader.hardmode = false
    levelLoader.loadedLevel = levelid

    -- Unload existing level
    for _, prop in ipairs(levelLoader.props) do
        prop:destroy()
    end

    for _, tile in ipairs(levelLoader.tiles) do
        tile:destroy()
    end

    levelLoader.bulletClear()

    fireball.killAll()

    levelLoader.props = {}
    levelLoader.tiles = {}

    if level.data then
        registry.player.remainingShots = level.data.maxShots or math.huge
        registry.player.vitalProp = level.data.vitalProp
        registry.player.implosionShot = level.data.implosionShot
        registry.player.explosionShot = not level.data.disableExplosionShot
    end

    -- Creates the new level from the data
    local meter = love.physics.getMeter()
    for i = 1, #level.layout, 1 do
        local row = level.layout[i]
        local j = 1
        while j <= #row do
            local id = row[j]

            -- Normal tiles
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

                table.insert(levelLoader.tiles, tile.new(x, y, width, height, false))
            elseif id == 2 then
                -- Kills momentum
                registry.player.body:setLinearVelocity(0, 0)

                -- Sets player coordinates to spawnpoint
                local x = (j - 1) * meter + registry.player.width/2
                local y = (i - 1) * meter + 2
                registry.player.body:setPosition(x, y)

                -- Resets shooting cooldown when entering a level
                registry.player.timer = registry.player.cooldown

                j = j + 1
            -- Fragile tiles
            elseif id == 3 then
                local startCol = j
                while j <= #row and row[j] == 3 do
                    j = j + 1
                end
                local endCol = j - 1
                local numTiles = (endCol - startCol + 1)

                local width = meter * numTiles
                local height = meter
                local x = ((startCol - 1) * meter) + (width/2)
                local y = ((i - 1) * meter) + (height/2)

                table.insert(levelLoader.tiles, tile.new(x, y, width, height, true))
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

    registry.levelHeight = levelLoader.levelHeight
    registry.props = levelLoader.props
end

function levelLoader.nextLevel()
    -- Resets state
    levelLoader.gotonext = false
    levelLoader.isCurrentLevelHardmode = levelLoader.hardmode

    -- Allows going to specific level (useful for level hub)
    if levelLoader.gotolevelid then
        levelLoader.loadLevel(levelLoader.gotolevelid)
        levelLoader.hardmode = false
        return
    end

    -- If on ending level, restarts the game
    if levelLoader.loadedLevel == "EOG" then
        levelLoader.loadLevel("LevelHUB")
        levelLoader.hardmode = false
        return
    end

    -- Goes to ending level if beaten all the other levels, else goes to next level
    local nextId = levelLoader.loadedLevel + 1
    if levelLoader.levelSchema[nextId] then
        levelLoader.loadLevel(nextId)
    else
        levelLoader.loadLevel("EOG")
    end
    levelLoader.hardmode = false -- Uses normal mode as default/fallback to avoid possible state errors
end

function levelLoader.update(dt)
    for _, prop in ipairs(levelLoader.props) do
        if prop.update then prop:update(dt) end
    end

    local vitalProp = registry.player.vitalProp
    local vitalPropAlive = false
    for i = #levelLoader.props, 1, -1 do
        local p = levelLoader.props[i]
        if p.dead then
            p:destroy()
            table.remove(levelLoader.props, i)
        end
        if p.name and p.name == vitalProp then
            vitalPropAlive = true
        end
    end
    if vitalProp and not vitalPropAlive then
        registry.player.dead = true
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