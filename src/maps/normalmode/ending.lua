-- ending.lua

local level = {}

level.layout = {
    -- Wall at left of crate island
    {1},
    {1, -- Spawn
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 2,},
    {
        1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -- Crates island
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -- Player island
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, -- Platform archipelago
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
    },
}

level.props = {
    -- Crates from the crate platform
    { id = 1, x = 32*1 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*3 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*5 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*7 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*9 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*11 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*13 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*15 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*17 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*19 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*21 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*23 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*25 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*27 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*29 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*31 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*33 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*35 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*37 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*39 + 16, y = -16, orientation = 0, data = {} },
    { id = 1, x = 32*41 + 16, y = -16, orientation = 0, data = {} },

    -- Dispenser on main island
    { id = 10, x = 32*94 + 16, y = -32*7 - 16, orientation = 0, data = { name = "dispenser" } },

    -- Explode me that restarts the game
    { id = 11, x = 32*94 + 16, y = -32*12, orientation = 0, data = { text = "Restart Game", fontSize = 20 } },
    { id = 2, x = 32*94 + 16, y = -32*10 - 16, orientation = 0, data = {} },

    -- Congrats text
    { id = 11, x = 32*94, y = -32*5, orientation = 0, data = {
        text = "Congrats, you just beat Platboomer! Your prize is this little level where you can freely play around\n" ..
            "(There's more to the left and to the right)\n" ..
            "I Challenge you to beat the game in hard mode, in less time, using less bullets and dying less\n" ..
            "Authoral game by Br-Zueira, based on Love2D and proudly open source under the AGPLv3 license on Github\n" ..
            "Check out github.com/Br-Zueira/Platboomer if you haven't done so",
        fontSize = 20 }
    },
}

return level