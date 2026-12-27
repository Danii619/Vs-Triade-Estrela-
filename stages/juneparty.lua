function onCreate()
    -- Céu
    makeLuaSprite('ceu', 'JuneParty/ceu', 0, 0)
    setScrollFactor('ceu', 0.5, 0.5)
    addLuaSprite('ceu', false)

    -- Barraquinhas de trás
    makeLuaSprite('barraquinhas_tras', 'JuneParty/barraquinhas_tras', 0, 0)
    setScrollFactor('barraquinhas_tras', 0.8, 0.8)
    addLuaSprite('barraquinhas_tras', false)

    -- NPC's (reduzir tamanho)
    makeLuaSprite('npcs', 'JuneParty/npcs', 0, 0)
    scaleObject('npcs', 0.7, 0.7)
    setScrollFactor('npcs', 0.9, 0.9)
    addLuaSprite('npcs', false)

    -- Barraquinhas da frente
    makeLuaSprite('barraquinhas_frente', 'JuneParty/barraquinhas_frente', 0, 0)
    setScrollFactor('barraquinhas_frente', 1.0, 1.0)
    addLuaSprite('barraquinhas_frente', true)

    -- Bandeirinhas (subir mais)
    makeLuaSprite('bandeirinhas', 'JuneParty/bandeirinhas', 0, -150)
    setScrollFactor('bandeirinhas', 1.0, 1.0)
    addLuaSprite('bandeirinhas', true)

    close(true)
end