-- =========================================
-- DANII HOUSE
-- Psych Engine
-- =========================================

-- Escala do Danii (boyfriend) - 1,71 m pra 1,62 m da Jade
local daniiScale = 0.3414

-- Posição do Danii - encostado no carro
local daniiX = 33
local daniiY = -113

-- Escala da Jade (oponente) - um pouco menor que o Danii
local opponentScale = 0.325

-- Posição da Jade (oponente) - pés na mesma linha dos do Danii
local opponentX = -594
local opponentY = -68

-- Zoom
local initialZoom = 0.86

-- Posição inicial da câmera
-- Ajuste estes valores se necessário
local initialCamX = 27
local initialCamY = -165

function onCreate()
    makeLuaSprite(
        'daniiHouseBG',
        'Danii House/danii-house',
        -1123,
        -705
    )

    -- Fundo anda junto com a câmera, pra o Danii não descolar do carro
    setScrollFactor('daniiHouseBG', 1, 1)
    addLuaSprite('daniiHouseBG', false)
end

function onCreatePost()
    -- Semana Late Night: Kin dos dois lados, do mesmo tamanho e com os pés na mesma linha
    if string.find(string.lower(boyfriendName or ''), 'kin', 1, true) then
        daniiScale = opponentScale
        daniiX, daniiY = -175, -138
        opponentX, opponentY = -575, -138
    end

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

-- Câmera durante a música: chega mais perto e anda até quem tá cantando,
-- sem tirar o outro da tela
local zoomMusica = 1.05
local alvoJade = {-205, -133}
local alvoDanii = {95, -133}
local comecou = false

local function foca(quem)
    local alvo = quem == 'dad' and alvoJade or alvoDanii
    setProperty('camFollow.x', alvo[1])
    setProperty('camFollow.y', alvo[2])
end

function onSongStart()
    comecou = true
    setProperty('isCameraOnForcedPos', false)
    setProperty('defaultCamZoom', zoomMusica)
    foca(mustHitSection and 'boyfriend' or 'dad')
end

-- A engine chama isso toda vez que troca quem canta
function onMoveCamera(quem)
    if comecou then foca(quem) end
end