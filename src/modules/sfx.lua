local sfx = {}
sfx.effects = {}

function sfx.newAudio(name, length, startTone, endTone, volume, rawRate)
    local rate    = rawRate or 44100
    local samples = math.max(1, math.floor(length * rate))
    local vol     = volume or 0.2
    local target  = endTone or startTone
    local fadeLen = math.floor(rate * 0.025) -- 25ms end fade prevents cutoff clicks
    local data    = love.sound.newSoundData(samples, rate, 16, 1)

    for i = 0, samples - 1 do
        local t     = i / samples
        local freq  = startTone + (target - startTone) * t
        local decay = 1 - (t * 0.7) -- Gentle taper so long tones don't drone
        local tail  = math.min(1, (samples - 1 - i) / math.max(1, fadeLen))

        local sample = math.sin(2 * math.pi * freq * (i / rate)) * vol * decay * tail
        data:setSample(i, sample)
    end

    local source = love.audio.newSource(data, "static")
    sfx.effects[name] = source
    return source
end

sfx.volume = 100.0
sfx.muted = false

sfx.newAudio("explosion", 0.35, 180, 42, 1)
sfx.newAudio("explodeme", 0.5, 750, 750, 1)
sfx.newAudio("disentegrate", 0.16, 2200, 120, 0.20)
sfx.newAudio("activated", 0.2, 300, 600, 0.5)
sfx.newAudio("deactivated", 0.2, 600, 300, 0.5)
sfx.newAudio("clocker", 0.2, 500, 700, 0.5)
sfx.newAudio("dispenser", 0.2, 800, 800, 0.5)
sfx.newAudio("shoot", 0.35, 900, 450, 0.25)
sfx.newAudio("death", 0.15, 1050, 160, 0.2)

return sfx