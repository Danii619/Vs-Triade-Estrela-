-- "1, 2, 3, Vai!" da Jade
-- Cada fala: a câmera dá um pulinho pra frente e a tela escurece um pouco.
-- Quando a música volta: a cor volta de uma vez, com um clarão curto.

local FALAS = {72000, 72600, 73200, 73800}   -- 1, 2, 3, Vai!
local SOLTA = 74400                          -- a música volta

local ESCURO = {0.14, 0.26, 0.38, 0.46}
local PASSO = 0.055      -- quanto a câmera fica mais perto a cada fala
local PULO = 0.05        -- força do pulinho
local CLARAO = 0.45

local feitas = 0
local soltou = false

local function camada(tag, cor)
    makeLuaSprite(tag, nil, -400, -300)
    makeGraphic(tag, screenWidth + 800, screenHeight + 600, cor)
    setScrollFactor(tag, 0, 0)
    setProperty(tag .. '.alpha', 0)
    addLuaSprite(tag, true)
end

function onCreatePost()
    camada('contagemEscuro', '0B0716')
    camada('contagemClarao', 'FFF3D0')
end

local function pula(forca)
    if cameraZoomOnBeat == false then return end
    setProperty('camGame.zoom', getProperty('camGame.zoom') + forca)
end

function onUpdate(elapsed)
    if soltou then return end
    local pos = getSongPosition()

    while feitas < #FALAS and pos >= FALAS[feitas + 1] and pos < SOLTA do
        feitas = feitas + 1
        setProperty('defaultCamZoom', getProperty('defaultCamZoom') + PASSO)
        pula(PULO)
        doTweenAlpha('contagemEscuroT', 'contagemEscuro', ESCURO[feitas], 0.15, 'quadOut')
    end

    if pos >= SOLTA then
        soltou = true
        setProperty('defaultCamZoom', getProperty('defaultCamZoom') - PASSO * feitas)
        cancelTween('contagemEscuroT')
        setProperty('contagemEscuro.alpha', 0)
        if feitas > 0 then
            pula(PULO)
            if flashingLights then
                setProperty('contagemClarao.alpha', CLARAO)
                doTweenAlpha('contagemClaraoT', 'contagemClarao', 0, 0.45, 'quadOut')
            end
        end
    end
end
