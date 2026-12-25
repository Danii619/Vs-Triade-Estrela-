-- =========================================
-- DANII HOUSE
-- Psych Engine
-- =========================================

-- Escala do Danii (boyfriend) - igual ao original
local daniiScale = 0.352

-- Posição do Danii - igual ao original
local daniiX = 150
local daniiY = -100

-- Escala da Jade (oponente) - um pouco menor que o Danii
local opponentScale = 0.325

-- Posição da Jade (oponente) - subiu um pouco e foi para a direita
local opponentX = -479
local opponentY = -48

-- Zoom
local initialZoom = 1.0

-- Posição inicial da câmera
-- Ajuste estes valores se necessário
local initialCamX = -150
local initialCamY = -100

function onCreate()
    makeLuaSprite(
        'daniiHouseBG',
        'Danii House/danii-house',
        -1000,
        -600
    )

    setScrollFactor('daniiHouseBG', 0.8, 0.8)
    addLuaSprite('daniiHouseBG', false)
end

function onCreatePost()
    -- Danii
    setProperty('boyfriend.scale.x', daniiScale)
    setProperty('boyfriend.scale.y', daniiScale)
    setProperty('boyfriend.x', daniiX)
    setProperty('boyfriend.y', daniiY)

    -- Jade (oponente)
    setProperty('dad.scale.x', opponentScale)
    setProperty('dad.scale.y', opponentScale)
    setProperty('dad.x', opponentX)
    setProperty('dad.y', opponentY)

    -- Zoom inicial
    setProperty('defaultCamZoom', initialZoom)

    -- Esconde a GF
    setProperty('gf.visible', false)

    -- Define o enquadramento inicial
    setProperty('isCameraOnForcedPos', true)
    setProperty('camFollow.x', initialCamX)
    setProperty('camFollow.y', initialCamY)
end

function onSongStart()
    -- Libera a câmera para acompanhar os cantores
    setProperty('isCameraOnForcedPos', false)
end