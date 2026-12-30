-- Clima da musica: escurece nas partes calmas, acende e pulsa nas fortes
local PARTES = {{0, 'calmo'}, {16, 'forte'}, {112, 'solo'}, {136, 'sobe'}, {144, 'forte'}, {208, 'calmo'}}
local FIM = 224                -- batida onde a musica acaba
local ESCURO = 0.62           -- o quanto o cenario escurece na parte calma
local ESCURO_FORTE = 0.52
local CORES = {'9B6BFF', '5C6CFF'}  -- luzes que trocam a cada batida
local PULSO = .16
local atual, parte, zoomExtra = 0, 'calmo', 0

-- poe a camada logo atras do alvo. Se ela ja vem antes na lista, tirar ela puxa o alvo uma casa pra tras
local function logoAtras(tag, alvo)
    local a, t = getObjectOrder(alvo), getObjectOrder(tag)
    if a < 0 or t < 0 then return end
    setObjectOrder(tag, t < a and a - 1 or a)
end

local function camada(tag, cor, alpha)
    makeLuaSprite(tag, nil, -400, -400)
    makeGraphic(tag, screenWidth + 800, screenHeight + 800, cor)
    setScrollFactor(tag, 0, 0)
    setObjectCamera(tag, 'camGame')
    setProperty(tag .. '.alpha', alpha)
    addLuaSprite(tag, false)
    -- fica atras dos personagens
    logoAtras(tag, 'dadGroup')
end

function onCreatePost()
    camada('climaEscuro', '1E1420', ESCURO)
    camada('climaLuz1', CORES[1], 0)
    camada('climaLuz2', CORES[2], 0)
    setBlendMode('climaLuz1', 'add')
    setBlendMode('climaLuz2', 'add')
    -- a voz de dentro: um Kin meio apagado
    setProperty('dad.color', getColorFromHex('6E7CD8'))
    setProperty('dad.alpha', 0.72)
end

local function aproxima(v)
    setProperty('defaultCamZoom', getProperty('defaultCamZoom') + v - zoomExtra)
    zoomExtra = v
end

local function muda(nova)
    parte = nova
    cancelTween('climaEscuroT')
    if parte == 'forte' then
        doTweenAlpha('climaEscuroT', 'climaEscuro', ESCURO_FORTE, 0.25, 'quadOut')
        cameraFlash('camGame', '9B6BFF', 0.35, true)
        aproxima(0)
    elseif parte == 'solo' then
        doTweenAlpha('climaEscuroT', 'climaEscuro', ESCURO + 0.12, 0.8, 'quadOut')
        aproxima(0.12)
    elseif parte == 'sobe' then
        doTweenAlpha('climaEscuroT', 'climaEscuro', ESCURO, 0.6, 'quadOut')
        aproxima(0.06)
    else
        doTweenAlpha('climaEscuroT', 'climaEscuro', ESCURO, 0.8, 'quadOut')
        aproxima(0)
    end
end

function onBeatHit()
    while atual < #PARTES and curBeat >= PARTES[atual + 1][1] do
        atual = atual + 1
        if PARTES[atual][2] ~= parte then muda(PARTES[atual][2]) end
    end
    if curBeat >= FIM then return end
    if parte == 'forte' then
        local luz = 'climaLuz' .. (curBeat % 2 + 1)
        cancelTween(luz .. 'T')
        setProperty(luz .. '.alpha', PULSO)
        doTweenAlpha(luz .. 'T', luz, 0, 60 / curBpm * 1.6, 'quadOut')
        triggerEvent('Add Camera Zoom', '0.018', '0.022')
    elseif parte == 'sobe' then
        triggerEvent('Add Camera Zoom', '0.01', '0.012')
    end
end
