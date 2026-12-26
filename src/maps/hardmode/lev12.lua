-- lev12.lua

local level = {}

level.data = {
    vitalProp = "companionCrate"
}

level.layout = {}

local levelWidth = 200
local crateTrackHeight = 10
local playerTrackHeight = 10
local spawnMargin = 5
local explodemeRoomWidth = 10
local gapPos = 100
local gapSize = 58

local ceiling = {} -- Ends up like {1, 1, 1, 1... 1}
for _ = 1, levelWidth do
    table.insert(ceiling, 1)
end

local separator = {} -- Ends up like {1, 1, 1, 1... 1}
for _ = 1, levelWidth + explodemeRoomWidth + 2 do
    table.insert(separator, 1)
end

local floor = {} -- Ends up like {1, 1, 1, 1... 1}
for _ = 1, gapPos do
    table.insert(floor, 1)
end
for _ = 1, gapSize do
    table.insert(floor, 0)
end
for _ = 1, levelWidth - (gapPos + gapSize) + explodemeRoomWidth + 2 do
    table.insert(floor, 1)
end

local trackFiller = {1} -- Ends up like {1, 0, 0, 0... 1}
for _ = 1, levelWidth - 2 do
    table.insert(trackFiller, 0)
end
table.insert(trackFiller, 1)

local secondaryTrackFiller = {1} -- Ends up like {1, 0, 0, 0... 1}
for _ = 1, levelWidth + explodemeRoomWidth do
    table.insert(secondaryTrackFiller, 0)
end
table.insert(secondaryTrackFiller, 1)

local spawnRowFiller = {1} -- Ends up like {1, 0, 0, 0... 1}
for _ = 1, spawnMargin do
    table.insert(spawnRowFiller, 0)
end
table.insert(spawnRowFiller, 2)
for _ = 1, levelWidth + explodemeRoomWidth - spawnMargin - 1 do
    table.insert(spawnRowFiller, 0)
end
table.insert(spawnRowFiller, 1)

table.insert(level.layout, ceiling)
for _ = 1, crateTrackHeight do
    table.insert(level.layout, trackFiller)
end
table.insert(level.layout, separator)
for _ = 1, playerTrackHeight - 1 do
    table.insert(level.layout, secondaryTrackFiller)
end
table.insert(level.layout, spawnRowFiller)
table.insert(level.layout, floor)

local fizzlerClockerTime = 2
local defaultFizzlerSpeed = -108
level.props = {
    { id = 1, x = 32*(spawnMargin + 1) + 16, y = 32*crateTrackHeight + 16, orientation = 0, data = { name = "companionCrate" } },

    { id = 4, x = 32*(levelWidth - 2) + 16, y = 32*crateTrackHeight + 24, orientation = 0, data = { name = "pushBtn" } },
    { id = 5, x = 32*(levelWidth - 1) + 16, y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 0, data = { activatorName = "pushBtn", height = 32*playerTrackHeight } },

    { id = 2, x = 32*(levelWidth + explodemeRoomWidth/2), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 0, data = { hardmode = true } },

    { id = 9, x = 32*15, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { activatorName = "fizzlerToggler", height = 32*crateTrackHeight } },
    { id = 8, x = 32*17, y = 32*(crateTrackHeight - 1), orientation = 0, data = { name = "fizzlerToggler", time = fizzlerClockerTime  } },
    { id = 8, x = 32*17, y = 32*10000, orientation = 0, data = { name = "fizzlerTogglerHidden", activated = true, time = fizzlerClockerTime  } },
    { id = 9, x = 32*19, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { activatorName = "fizzlerTogglerHidden", height = 32*crateTrackHeight } },

    { id = 9, x = 32*30, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { height = 32*crateTrackHeight, spinningSpeed = defaultFizzlerSpeed } },

    { id = 9, x = 32*50, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { height = 32*crateTrackHeight, spinningSpeed = defaultFizzlerSpeed } },
    { id = 9, x = 32*50, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { height = 32*crateTrackHeight, activatorName = "explodeBtn" } },
    { id = 6, x = 32*50, y = 32*(crateTrackHeight + 2) + 8, orientation = 180, data = { cooldown = 2, name = "explodeBtn" } },

    { id = 9, x = 32*70, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { height = 32*crateTrackHeight, spinningSpeed = defaultFizzlerSpeed } },
    { id = 9, x = 32*70, y = 32*(crateTrackHeight/2 + 1), orientation = 90, data = { height = 32*crateTrackHeight, spinningSpeed = defaultFizzlerSpeed } },

    { id = 9, x = 32*90, y = 32*(crateTrackHeight/2 + 1), orientation = 0, data = { height = 32*crateTrackHeight, spinningSpeed = defaultFizzlerSpeed*2 } },

    { id = 7, x = 32*(170 + playerTrackHeight*0), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 0, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },
    { id = 7, x = 32*(170 + playerTrackHeight*0), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 90, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },

    { id = 7, x = 32*(170 + playerTrackHeight*1), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 0, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },
    { id = 7, x = 32*(170 + playerTrackHeight*1), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 90, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },

    { id = 7, x = 32*(170 + playerTrackHeight*2), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 0, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },
    { id = 7, x = 32*(170 + playerTrackHeight*2), y = 32*(crateTrackHeight + playerTrackHeight/2 + 2), orientation = 90, data = { height = 32*(playerTrackHeight - 2), spinningSpeed = defaultFizzlerSpeed } },

    { id = 7, x = -32*10, y = 32*(crateTrackHeight + 1), orientation = 0, data = { height = 32*(crateTrackHeight + playerTrackHeight + 3), followXSpeed = 32*2 } },
}

return level