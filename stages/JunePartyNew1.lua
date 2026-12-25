-- Variável para controlar a velocidade do movimento dos NPCs
local velocidadeNPC = 30 -- Aumente ou diminua para mudar a velocidade

function onCreate()
    -- Céu
    makeLuaSprite('ceu', 'JunePartyNew1/ceu', 0, 0)
    setGraphicSize('ceu', 1280, 720)
    updateHitbox('ceu')
    setScrollFactor('ceu', 1.0, 1.0)
    addLuaSprite('ceu', false)

    -- NPC's Antigos (Estáticos)
    makeLuaSprite('npcs', 'JunePartyNew1/npcs', 0, 0)
    setGraphicSize('npcs', 1280, 720)
    updateHitbox('npcs')
    setScrollFactor('npcs', 1.0, 1.0)
    addLuaSprite('npcs', false)

    -- NOVOS NPC's (Animados, Menores e Ajustados Mais para a Direita)
    makeAnimatedLuaSprite('frontnpcs', 'JunePartyNew1/frontnpcs', 830, 40)
    -- FPS aumentado para 12
    addAnimationByPrefix('frontnpcs', 'idle', 'idle', 10, false)
    scaleObject('frontnpcs', 0.4, 0.4)
    updateHitbox('frontnpcs')
    setScrollFactor('frontnpcs', 1.0, 1.0)
    addLuaSprite('frontnpcs', false)

    -- Barraquinhas de trás
    makeLuaSprite('barraquinhas_tras', 'JunePartyNew1/barraquinhas_tras', 0, 0)
    setGraphicSize('barraquinhas_tras', 1280, 720)
    updateHitbox('barraquinhas_tras')
    setScrollFactor('barraquinhas_tras', 1.0, 1.0)
    addLuaSprite('barraquinhas_tras', false)

    -- Barraquinhas da frente
    makeLuaSprite('barraquinhas_frente', 'JunePartyNew1/barraquinhas_frente', 0, 0)
    setGraphicSize('barraquinhas_frente', 1280, 720)
    updateHitbox('barraquinhas_frente')
    setScrollFactor('barraquinhas_frente', 1.0, 1.0)
    addLuaSprite('barraquinhas_frente', false)

    defaultCamZoom = 1.2

    -- Inicia a animação logo no primeiro frame
    objectPlayAnimation('frontnpcs', 'idle', true)
end

function onCreatePost()
    -- Reduzir tamanho dos personagens
    setProperty('boyfriend.scale.x', 0.4)
    setProperty('boyfriend.scale.y', 0.4)
    setProperty('dad.scale.x', 0.4)
    setProperty('dad.scale.y', 0.4)
    setProperty('gf.scale.x', 0.4)
    setProperty('gf.scale.y', 0.4)

    -- Organização das camadas (Order) - Modificado para colocar atrás da GF
    setObjectOrder('frontnpcs', getObjectOrder('gfGroup') - 1)
    setObjectOrder('barraquinhas_frente', getObjectOrder('gfGroup') + 1)
    setObjectOrder('dadGroup', getObjectOrder('barraquinhas_frente') + 1)
    setObjectOrder('boyfriendGroup', getObjectOrder('dadGroup') + 1)
end

function onUpdate(elapsed)
    -- Faz o NPC andar da direita para a esquerda
    local npcX = getProperty('frontnpcs.x')
    npcX = npcX - (velocidadeNPC * elapsed)
    setProperty('frontnpcs.x', npcX)

    -- Sistema de looping: se sumir da tela na esquerda, volta pela direita
    -- Se o sprite for muito largo e sumir antes da hora, diminua o "-500" (ex: "-800)"
    if npcX < -500 then
        setProperty('frontnpcs.x', 1300) -- Renasce bem na direita, fora da tela de 1280px
    end
end

function onUpdatePost(elapsed)
    camFollowPos.y = camFollowPos.y + 100
end

-- Ajustado para forçar a animação a cada tick da contagem (sem atrasos)
function onCountdownTick(tick)
    objectPlayAnimation('frontnpcs', 'idle', true)
end

-- Faz os novos NPCs dançarem a cada 2 batidas da música
function onBeatHit()
    if curBeat % 2 == 0 then
        objectPlayAnimation('frontnpcs', 'idle', true)
    end
end
