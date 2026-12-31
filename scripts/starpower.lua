local starPower = 0
local starMax = 100

local starGain = 2
local starMissLoss = 3

local starActive = false
local pronto = false           -- cheio, esperando o jogador ligar (so nas musicas com improviso, scripts/improviso.lua)
local starDrain = 10

-- Cabeça do Danii que enche de líquido (images/starpower/)
local PASTA_CABECA = 'starpower/'
local CABECA_W, CABECA_H = 164, 152
local CABECA_X, CABECA_Y = 92, 618     -- centro da cabeça
local CABECA_GIRO = -9                 -- inclinação dela
local PLACA_X, PLACA_Y = 0, 586        -- canto da plaquinha torta
local painelY = 0                      -- sobe tudo pra quem joga com as setas embaixo
local cabecaEntrada = 0        -- 0 = fora da tela, 1 = no lugar
local shaderLiquido = 'starPowerLiquido'
local temLiquido = false       -- shader do líquido ligado?

-- reserva pra quem joga com shaders desligados: líquido em quadros prontos
local QUADRO_W, QUADRO_H = 140, 130
local NIVEIS = 40              -- 0 = vazia, 40 = cheia
local ONDAS = 8                -- quadros da ondinha em cada nível
local ONDAS_FPS = 12

-- cor do líquido conforme enche: roxo -> dourado
local CORES_LIQUIDO = {
    {0.00,  76,   0, 163},     -- 4C00A3
    {0.42,  88,   6, 166},
    {0.60, 172,  48, 128},
    {0.77, 244, 122,  44},
    {1.00, 255, 206,  28}
}

local nivelMostrado = 0        -- segue o starPower de forma suave
local nivelAtual = -1
local tempoOnda = 0
local puloCabeca = 0
local agito = 0                -- o líquido balança a cada nota acertada
local ouro = 0

-- luz: a tarde la fora clareia um pouco (images/starpower/luz_faixas). Fica atras da barraca
local LUZ_TEMPO = 1.2          -- segundos pra clarear e pra apagar
local LUZ_TOM = 0.10           -- quanto o fundo esquenta
local LUZ_FPS = 6              -- as faixas mexem em poucos quadros, que nem desenho
local luz, luzAlvo, luzTempo = 0, 0, 0
local temFaixas = false

local opacidadeLaranja = 0.225
local qtdEstrelas = 20

local COR_OURO = {0xFFD700, 0xFFFFFF, 0xB87400}   -- cor da nota, linha, lado escuro

-- quanto a camera afasta. A festa tem o tamanho exato da tela, entao la afasta menos
local zoomRecuo = 0.20

-- cores que as notas e setas tinham antes do Star Power
local coresNotas = {}
local currentBeat = 0

local strumMoveX = 30
local strumMoveSpeed = 0.5

-- Ícone animado do Danii
local escalaDesejada = 0.25
local fpsAnimacao = 8
local usandoIconeAnimado = false

local animacoes = {
    idle = 'idle',
    singLEFT = 'singLEFT',
    singDOWN = 'singDOWN',
    singUP = 'singUP',
    singRIGHT = 'singRIGHT',
    losing = 'losing'
}

-- Texto do Star Power
local textoEscala = 0.36       -- tamanho do texto (aumenta/diminui aqui)
local textoCentroX = 640      -- centro horizontal do texto
local textoCentroY = 158       -- centro vertical do texto
local textoPulso = 1.04        -- força do pulso no beat (1.0 = sem pulso)
local textoPulsoVelocidade = 12 -- velocidade da volta ao tamanho normal
local textoStarPowerX = 0      -- calculado no onCreatePost
local textoStarPowerY = 0      -- calculado no onCreatePost
local textoStarPowerVisivel = false

-- Entrada do texto: chega grande no meio, dá um pulo e vai pro lugar
local textoGrande = 1.9        -- quantas vezes maior na entrada
local textoGrandeY = 330       -- altura do centro da tela onde ele aparece
local textoTempo = -1          -- tempo da entrada (-1 = já terminou)

-- Tutorial Danii Mix: Star Power "de mentirinha", só acontece depois do rebobinar
local tutorial = false
local tutorialUsado = false
local TUT_ENCHE = 46600   -- a barra começa a encher (durante o rebobinar)
local TUT_CHEIA = 47800   -- cheia: ja da pra ligar
local TUT_TELA = 47000    -- a tela escurece e explica (images/starpower/tutorial_pc e tutorial_cel)
local TUT_SAI = 50000     -- a explicacao sai antes da voz do Danii voltar
local TUT_ATIVA = 52800   -- quem nao apertou ate aqui: liga sozinho
local TUT_ESCURO = 0.55
local tutTela = 0         -- 0 = fora, 1 = na tela
local TUT_FIM = 94200     -- a barra zera junto com o fim da música

-- O Star Power e do Danii: jogando com outro personagem ele nem carrega
-- poe a camada logo atras do alvo. Se ela ja vem antes na lista, tirar ela puxa o alvo uma casa pra tras
local function logoAtras(tag, alvo)
    local a, t = getObjectOrder(alvo), getObjectOrder(tag)
    if a < 0 or t < 0 then return end
    setObjectOrder(tag, t < a and a - 1 or a)
end

local function desligar()
    for _, f in ipairs({'onBeatHit', 'goodNoteHit', 'noteMiss', 'onUpdate', 'onUpdatePost', 'onTweenCompleted', 'onTimerCompleted'}) do
        _G[f] = nil
    end
end

local function gfTemStarPower()
    return string.find(string.lower(gfName or ''), 'partners', 1, true) ~= nil
end

function onCreatePost()
    if not string.find(string.lower(boyfriendName or 'danii'), 'danii', 1, true) then
        desligar()
        return
    end

    tutorial = string.lower(songName) == 'tutorialdanii'
    precacheSound('cheering')

    if string.find(curStage or '', 'JunePartyNew', 1, true) then
        zoomRecuo = 0.12
    elseif curStage == 'Danii House' then
        zoomRecuo = 0.15
    elseif curStage == 'LastDrinkBar' then
        zoomRecuo = 0.08               -- os quatro ja estao grandes: afasta pouco
        textoGrandeY = 170             -- e o texto entra por cima das cabecas
    elseif curStage == 'Meriva' then
        zoomRecuo = 0                  -- dentro do carro nao tem pra onde afastar
        textoGrandeY = 170
    end

    -- Sobreposição laranja
    makeLuaSprite('tomStarPower', nil, -300, -300)
    makeGraphic('tomStarPower', screenWidth + 600, screenHeight + 600, 'FF8C33')
    setScrollFactor('tomStarPower', 0, 0)
    setProperty('tomStarPower.alpha', 0)
    setBlendMode('tomStarPower', 'multiply')
    setObjectCamera('tomStarPower', 'camGame')
    addLuaSprite('tomStarPower', true)

    -- Partículas
    for i = 1, qtdEstrelas do
        local tag = 'estrela_particula' .. i

        makeLuaSprite(
            tag,
            'starpower/lasca' .. (i % 3 + 1),
            math.random(0, screenWidth + 200),
            math.random(750, 1100)
        )

        local tamanho = 0.55 + (i % 4) * 0.15
        scaleObject(tag, tamanho, tamanho)
        setProperty(tag .. '.angle', i * 47 % 360)

        setProperty(tag .. '.alpha', 0)
        setScrollFactor(tag, 0.4, 0.4)
        setObjectCamera(tag, 'camGame')
        addLuaSprite(tag, true)
    end

    -- Texto: arquivo em images/STARPOWERtext.png
    makeLuaSprite('starPowerText', 'STARPOWERtext', 0, 0)
    setObjectCamera('starPowerText', 'hud')

    -- Escala depois de criar o sprite
    scaleObject('starPowerText', textoEscala, textoEscala)
    updateHitbox('starPowerText')

    -- Posição final calculada pelo centro desejado
    if downscroll then textoCentroY = 208 end      -- em downscroll a barra fica em cima
    textoStarPowerX = textoCentroX - getProperty('starPowerText.width') / 2
    textoStarPowerY = textoCentroY - getProperty('starPowerText.height') / 2

    setProperty('starPowerText.x', textoStarPowerX)
    setProperty('starPowerText.y', textoStarPowerY)
    setProperty('starPowerText.alpha', 0)
    setProperty('starPowerText.visible', false)

    -- Ícone animado do Danii
    makeAnimatedLuaSprite(
        'iconAnimadoP1',
        'icons/animated-icon_danii',
        getProperty('iconP1.x'),
        getProperty('iconP1.y')
    )

    setProperty('iconAnimadoP1.flipX', false)
    scaleObject('iconAnimadoP1', escalaDesejada, escalaDesejada)

    addAnimationByPrefix('iconAnimadoP1', 'idle', animacoes.idle, fpsAnimacao, true)
    addAnimationByPrefix('iconAnimadoP1', 'singLEFT', animacoes.singLEFT, fpsAnimacao, false)
    addAnimationByPrefix('iconAnimadoP1', 'singDOWN', animacoes.singDOWN, fpsAnimacao, false)
    addAnimationByPrefix('iconAnimadoP1', 'singUP', animacoes.singUP, fpsAnimacao, false)
    addAnimationByPrefix('iconAnimadoP1', 'singRIGHT', animacoes.singRIGHT, fpsAnimacao, false)
    addAnimationByPrefix('iconAnimadoP1', 'losing', animacoes.losing, fpsAnimacao, true)

    setObjectCamera('iconAnimadoP1', 'hud')
    setScrollFactor('iconAnimadoP1', 0, 0)
    setProperty('iconAnimadoP1.visible', false)
    addLuaSprite('iconAnimadoP1', true)

    -- Luz do sol la fora: entre o povo e a barraca, entao ninguem fica lavado
    temFaixas = string.find(curStage or '', 'JunePartyNew', 1, true) ~= nil
    local naFrenteDaLuz = temFaixas and 'barraquinhas_tras' or curStage == 'Meriva' and 'carroFundo' or 'gfGroup'
    makeLuaSprite('luzTom', nil, -300, -300)
    makeGraphic('luzTom', screenWidth + 600, screenHeight + 600, 'FFB45A')
    setScrollFactor('luzTom', 0, 0)
    setBlendMode('luzTom', 'add')
    setProperty('luzTom.alpha', 0)
    addLuaSprite('luzTom', false)
    logoAtras('luzTom', naFrenteDaLuz)
    if temFaixas then
        for i = 1, 2 do
            makeLuaSprite('luzFaixas' .. i, 'starpower/luz_faixas' .. i, -100, -100)
            setProperty('luzFaixas' .. i .. '.alpha', 0)
            addLuaSprite('luzFaixas' .. i, false)
            logoAtras('luzFaixas' .. i, naFrenteDaLuz)
        end
    end

    -- atrás das notas, pra não tampar nada quando chega grande
    addLuaSprite('starPowerText', false)

    if tutorial then
        makeLuaSprite('tutEscuro', nil, -100, -100)
        makeGraphic('tutEscuro', screenWidth + 200, screenHeight + 200, '0B0716')
        setObjectCamera('tutEscuro', 'hud')
        setProperty('tutEscuro.alpha', 0)
        addLuaSprite('tutEscuro', false)          -- atras das setas e da cabeca: as duas ficam acesas
        local celular = buildTarget == 'android' or buildTarget == 'ios'
        makeLuaSprite('tutTexto', nil, 0, 0)
        loadGraphic('tutTexto', PASTA_CABECA .. (celular and 'tutorial_cel' or 'tutorial_pc'), 736, 232)   -- 4 quadros, um por batida
        setObjectCamera('tutTexto', 'hud')
        screenCenter('tutTexto', 'x')
        setProperty('tutTexto.alpha', 0)
        addLuaSprite('tutTexto', false)
    end

    -- painel do canto, de trás pra frente: plaquinha, cabeça vazia, líquido e o desenho
    painelY = downscroll and -530 or 0

    if checkFileExists('shaders/' .. shaderLiquido .. '.frag') then
        initLuaShader(shaderLiquido)
        makeLuaSprite('cabecaLiquido', PASTA_CABECA .. 'cabeca_mascara', 0, 0)
        temLiquido = setSpriteShader('cabecaLiquido', shaderLiquido) == true
    end

    if not temLiquido then
        makeLuaSprite('cabecaLiquido', nil, 0, 0)
        loadGraphic('cabecaLiquido', PASTA_CABECA .. 'cabeca_liquido', QUADRO_W, QUADRO_H)
    end

    makeLuaSprite('cabecaPlaca', PASTA_CABECA .. 'cabeca_placa', 0, 0)
    makeLuaSprite('cabecaVazia', PASTA_CABECA .. 'cabeca_vazia', 0, 0)
    makeLuaSprite('cabecaLinha', PASTA_CABECA .. 'cabeca_linha', 0, 0)

    setGraphicSize('cabecaPlaca', 264, 140)
    updateHitbox('cabecaPlaca')
    setObjectCamera('cabecaPlaca', 'hud')
    addLuaSprite('cabecaPlaca', false)

    for _, tag in ipairs({'cabecaVazia', 'cabecaLiquido', 'cabecaLinha'}) do
        setGraphicSize(tag, CABECA_W, CABECA_H)
        updateHitbox(tag)
    end

    for _, tag in ipairs({'cabecaVazia', 'cabecaLiquido', 'cabecaLinha'}) do
        setObjectCamera(tag, 'hud')
        addLuaSprite(tag, false)
    end

    animarCabeca(0)
end

function onBeatHit()
    if starActive then
        puloCabeca = math.max(puloCabeca, 0.04)
    end

    if starActive then
        if gfTemStarPower() then
            playAnim('gf', 'star-power', true)
            setProperty('gf.specialAnim', true)   -- depois do playAnim, que zera isso
        end
    end

    if usandoIconeAnimado then
        setProperty('iconAnimadoP1.scale.x', escalaDesejada * 1.2)
        setProperty('iconAnimadoP1.scale.y', escalaDesejada * 1.2)
    end

    -- Pulso do texto Star Power
    if textoStarPowerVisivel and textoTempo < 0 then
        setProperty('starPowerText.scale.x', textoEscala * textoPulso)
        setProperty('starPowerText.scale.y', textoEscala * textoPulso)
    end
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    agito = math.max(agito, isSustainNote and 0.4 or 1)

    -- Sistema original de ganho: preservado
    if not starActive and not tutorial then
        if isSustainNote then
            starPower = starPower + 0.78125
        else
            starPower = starPower + starGain
        end

        if starPower > starMax then
            starPower = starMax
        end


        if starPower >= starMax and not starActive then
            if getVar('improvisoTem') == 1 then pronto = true else activateStarPower() end
        end
    end

    -- Animação do ícone, sem alterar a lógica das notas
    if usandoIconeAnimado then
        if direction == 0 then
            playAnim('iconAnimadoP1', 'singLEFT', true)
        elseif direction == 1 then
            playAnim('iconAnimadoP1', 'singDOWN', true)
        elseif direction == 2 then
            playAnim('iconAnimadoP1', 'singUP', true)
        elseif direction == 3 then
            playAnim('iconAnimadoP1', 'singRIGHT', true)
        end

        setProperty('iconAnimadoP1.scale.x', escalaDesejada * 1.25)
        setProperty('iconAnimadoP1.scale.y', escalaDesejada * 1.25)
    end
end

function noteMiss(id, direction, noteType, isSustainNote)
    -- Sistema original de perda: preservado
    if not starActive and not tutorial and not pronto then
        starPower = starPower - starMissLoss

        if starPower < 0 then
            starPower = 0
        end

    end
end

local function lerCores(grupo, i)
    return {
        getPropertyFromGroup(grupo, i, 'rgbShader.r'),
        getPropertyFromGroup(grupo, i, 'rgbShader.g'),
        getPropertyFromGroup(grupo, i, 'rgbShader.b'),
        getPropertyFromGroup(grupo, i, 'rgbShader.enabled')
    }
end

-- identifica a nota mesmo quando a posição dela na lista muda
local function chaveDaNota(i)
    return tostring(getPropertyFromGroup('notes', i, 'strumTime'))
        .. '|' .. tostring(getPropertyFromGroup('notes', i, 'noteData'))
        .. '|' .. tostring(getPropertyFromGroup('notes', i, 'mustPress'))
        .. '|' .. tostring(getPropertyFromGroup('notes', i, 'isSustainNote'))
end

local function corDoRespingo(i, r, g, b)
    setPropertyFromGroup('notes', i, 'noteSplashData.r', r)
    setPropertyFromGroup('notes', i, 'noteSplashData.g', g)
    setPropertyFromGroup('notes', i, 'noteSplashData.b', b)
end

local function dourarNotas()
    for i = 0, getProperty('notes.length') - 1 do
        if getPropertyFromGroup('notes', i, 'rgbShader.r') ~= COR_OURO[1] then
            coresNotas[chaveDaNota(i)] = lerCores('notes', i)
            setRGBColor('notes', i, COR_OURO[1], COR_OURO[2], COR_OURO[3])
            setPropertyFromGroup('notes', i, 'rgbShader.enabled', true)
            -- as lascas do Sick douram junto (-1 = usa a cor da seta)
            if getPropertyFromGroup('notes', i, 'noteSplashData.r') == -1 then
                corDoRespingo(i, COR_OURO[1], COR_OURO[2], COR_OURO[3])
            end
        end
    end
end

-- A imagem das notas é vermelha pura: quem pinta é o rgbShader.
-- Por isso ele volta com a cor original, em vez de ser desligado.
local function restaurarNotas()
    for i = 0, getProperty('notes.length') - 1 do
        local c = coresNotas[chaveDaNota(i)]
        if c then
            if getPropertyFromGroup('notes', i, 'noteSplashData.r') == COR_OURO[1] then
                corDoRespingo(i, -1, -1, -1)
            end
            setRGBColor('notes', i, c[1], c[2], c[3])
            setPropertyFromGroup('notes', i, 'rgbShader.enabled', c[4])
        end
    end
    coresNotas = {}
end

-- cheio: Espaco liga; no celular, um toque na cabeca do Danii
local function pediuStarPower()
    if keyboardJustPressed('SPACE') then return true end
    if not mouseClicked('left') then return false end
    local x, y = getMouseX('hud'), getMouseY('hud')
    return math.abs(x - CABECA_X) < 95 and math.abs(y - (CABECA_Y + painelY)) < 95
end

function activateStarPower()
    pronto = false
    starActive = true
    setVar('starPowerLigado', 1)         -- scripts/notas.lua pulsa mais forte
    luzAlvo = 1

    puloCabeca = 0.15
    agito = 1
    nivelMostrado = 1

    playSound('cheering', 1.6)

    -- Flash original de ativação
    makeLuaSprite('starBlackFlash', nil, -300, -300)
    makeGraphic('starBlackFlash', screenWidth + 600, screenHeight + 600, '000000')
    setScrollFactor('starBlackFlash', 0, 0)
    setObjectCamera('starBlackFlash', 'camOther')
    setProperty('starBlackFlash.alpha', 1)
    addLuaSprite('starBlackFlash', true)

    doTweenAlpha('blackFlashOut', 'starBlackFlash', 0, 0.18, 'quadOut')
    runTimer('removerBlackFlash', 0.2)

    -- Mostrar texto com entrada suave
    textoStarPowerVisivel = true
    setProperty('starPowerText.visible', true)
    cancelTween('textoStarPowerSairAlpha')
    cancelTween('textoStarPowerSairY')
    setProperty('starPowerText.x', textoStarPowerX)
    setProperty('starPowerText.alpha', 0)
    textoTempo = 0

    -- Ativar ícone animado e esconder o ícone original
    usandoIconeAnimado = true
    setProperty('iconP1.visible', false)
    setProperty('iconAnimadoP1.visible', true)
    local ordemUi = getObjectOrder('uiGroup')
    if ordemUi >= 0 and getObjectOrder('iconAnimadoP1') > ordemUi then
        setObjectOrder('iconAnimadoP1', ordemUi)      -- na frente da barra e atras das notas
    end
    playAnim('iconAnimadoP1', 'idle', true)

    if gfTemStarPower() then
        playAnim('gf', 'star-power', true)
        setProperty('gf.specialAnim', true)
    end

    cameraFlash('camGame', 'FFBB66', 0.25, true)

    doTweenAlpha(
        'entrarLaranja',
        'tomStarPower',
        opacidadeLaranja,
        0.4,
        'quadOut'
    )

    for i = 1, qtdEstrelas do
        local tag = 'estrela_particula' .. i

        setProperty(tag .. '.alpha', math.random() * 0.6 + 0.2)
        setProperty(tag .. '.y', math.random(720, 1100))
        setProperty(tag .. '.x', math.random(-100, screenWidth + 100))
    end

    dourarNotas()

    setProperty('defaultCamZoom', getProperty('defaultCamZoom') - zoomRecuo)
end

function onTimerCompleted(tag)
    if tag == 'removerBlackFlash' then
        removeLuaSprite('starBlackFlash', true)
    end
end

function deactivateStarPower()
    starActive = false
    setVar('starPowerLigado', 0)
    luzAlvo = 0

    if gfTemStarPower() then
        setProperty('gf.specialAnim', false)
        playAnim('gf', 'idle', true)
    end

    doTweenAlpha('sumirLaranja', 'tomStarPower', 0, 0.5, 'linear')

    for i = 1, qtdEstrelas do
        doTweenAlpha('sumirPart' .. i, 'estrela_particula' .. i, 0, 0.4, 'linear')
    end

    -- Esconder o texto ao terminar o efeito
    textoStarPowerVisivel = false
    textoTempo = -1

    doTweenAlpha(
        'textoStarPowerSairAlpha',
        'starPowerText',
        0,
        0.2,
        'quadOut'
    )

    doTweenY(
        'textoStarPowerSairY',
        'starPowerText',
        textoStarPowerY - 20,
        0.2,
        'quadIn'
    )

    -- Restaurar o ícone normal do jogo
    usandoIconeAnimado = false
    setProperty('iconAnimadoP1.visible', false)
    setProperty('iconP1.visible', true)

    -- Flash original de encerramento
    makeLuaSprite('starBlackFlashEnd', nil, -300, -300)
    makeGraphic('starBlackFlashEnd', screenWidth + 600, screenHeight + 600, '000000')
    setScrollFactor('starBlackFlashEnd', 0, 0)
    setObjectCamera('starBlackFlashEnd', 'camOther')
    setProperty('starBlackFlashEnd.alpha', 1)
    addLuaSprite('starBlackFlashEnd', true)

    doTweenAlpha('blackFlashEndOut', 'starBlackFlashEnd', 0, 0.18, 'quadOut')

    restaurarNotas()

    -- setas do jogador voltam pro lugar
    for i = 4, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'x', _G['defaultPlayerStrumX' .. (i - 4)])
    end

    setProperty('defaultCamZoom', getProperty('defaultCamZoom') + zoomRecuo)
end

-- no tutorial ele dura ate o fim da musica
function ligarNoTutorial()
    tutorialUsado = true
    starPower = starMax
    starDrain = starMax / (math.max(TUT_FIM - getSongPosition(), 1000) / 1000)
    activateStarPower()
end

function rodarTutorial(elapsed)
    local pos = getSongPosition()
    if not tutorialUsado then
        if pos >= TUT_ATIVA then
            ligarNoTutorial()
        elseif pos >= TUT_CHEIA then
            starPower = starMax
            pronto = true
        elseif pos >= TUT_ENCHE then
            starPower = starMax * (pos - TUT_ENCHE) / (TUT_CHEIA - TUT_ENCHE)
        end
    end

    -- a explicacao: escurece, o texto sobe um pouquinho, e sai se o jogador ja ligou
    local alvo = (not tutorialUsado and pos >= TUT_TELA and pos < TUT_SAI) and 1 or 0
    if tutTela ~= alvo then
        local passo = elapsed / (tutorialUsado and 0.12 or 0.35)      -- ligou: some rapido
        tutTela = alvo > tutTela and math.min(1, tutTela + passo) or math.max(0, tutTela - passo)
        local suave = tutTela * tutTela * (3 - 2 * tutTela)
        setProperty('tutEscuro.alpha', TUT_ESCURO * suave)
        setProperty('tutTexto.alpha', suave)
        setProperty('tutTexto.y', 244 + 24 * (1 - suave))
    end
    if tutTela > 0 then setProperty('tutTexto.animation.frameIndex', math.floor(pos / crochet) % 4) end
end

function onUpdate(elapsed)
    if tutorial then rodarTutorial(elapsed) end

    currentBeat = (getSongPosition() / 1000) * (bpm / 60)

    if pronto then
        if currentBeat % 1 < 0.12 then puloCabeca = 0.15 end      -- pula na batida: ta pronto
        if pediuStarPower() then
            if tutorial then ligarNoTutorial() else activateStarPower() end
        end
    end

    animarCabeca(elapsed)

    if starActive then
        for i = 4, 7 do
            local defaultX = _G['defaultPlayerStrumX' .. (i - 4)]

            local moverX = math.sin(
                (currentBeat * strumMoveSpeed + i * 0.25) * math.pi
            ) * strumMoveX

            setPropertyFromGroup('strumLineNotes', i, 'x', defaultX + moverX)
        end
    end

    if starActive then
        for i = 1, qtdEstrelas do
            local tag = 'estrela_particula' .. i

            setProperty(
                tag .. '.y',
                getProperty(tag .. '.y') - (150 + (i * 5)) * elapsed
            )

            if getProperty(tag .. '.y') < -50 then
                setProperty(tag .. '.y', math.random(740, 950))
                setProperty(tag .. '.x', math.random(-100, screenWidth + 100))
            end
        end

        starPower = starPower - (starDrain * elapsed)
        if getVar('cortaStarPower') == 1 then starPower = 0 end    -- a musica parou (bronca da Back Seat)

        if starPower <= 0 then
            starPower = 0
            deactivateStarPower()
        end

    end

    if luz ~= luzAlvo or luz > 0 then
        local passo = elapsed / LUZ_TEMPO
        luz = luzAlvo > luz and math.min(luzAlvo, luz + passo) or math.max(luzAlvo, luz - passo)
        local suave = luz * luz * (3 - 2 * luz)
        setProperty('luzTom.alpha', LUZ_TOM * suave)
        if temFaixas then
            luzTempo = luzTempo + elapsed
            local t = math.floor(luzTempo * LUZ_FPS) / LUZ_FPS
            setProperty('luzFaixas1.alpha', suave)
            setProperty('luzFaixas2.alpha', suave)
            setProperty('luzFaixas1.angle', math.sin(t * 0.9) * 0.6)
            setProperty('luzFaixas2.angle', math.sin(t * 0.7 + 2) * 0.6)
        end
    end
end

function onUpdatePost(elapsed)
    -- Notas que forem aparecendo durante o Star Power também ficam douradas
    if starActive then
        dourarNotas()
    end

    -- Volta suave do pulso do texto Star Power
    if textoTempo >= 0 then
        animarEntradaTexto(elapsed)
    elseif textoStarPowerVisivel then
        local t = boundTo(elapsed * textoPulsoVelocidade, 0, 1)

        setProperty(
            'starPowerText.scale.x',
            lerp(getProperty('starPowerText.scale.x'), textoEscala, t)
        )

        setProperty(
            'starPowerText.scale.y',
            lerp(getProperty('starPowerText.scale.y'), textoEscala, t)
        )
    end

    -- Posicionamento e animação do ícone, somente durante o efeito
    if usandoIconeAnimado and starActive then
        setProperty(
            'iconAnimadoP1.x',
            getProperty('iconP1.x')
                - (getProperty('iconAnimadoP1.width') - getProperty('iconP1.width')) / 2
        )

        setProperty(
            'iconAnimadoP1.y',
            getProperty('iconP1.y')
                - (getProperty('iconAnimadoP1.height') - getProperty('iconP1.height')) / 2
        )

        setProperty(
            'iconAnimadoP1.scale.x',
            lerp(
                getProperty('iconAnimadoP1.scale.x'),
                escalaDesejada,
                boundTo(elapsed * 15, 0, 1)
            )
        )

        setProperty(
            'iconAnimadoP1.scale.y',
            lerp(
                getProperty('iconAnimadoP1.scale.y'),
                escalaDesejada,
                boundTo(elapsed * 15, 0, 1)
            )
        )

        local vida = getHealth()
        local animAtual = getProperty('iconAnimadoP1.animation.curAnim.name')

        if vida < 0.4 and animAtual == 'idle' then
            playAnim('iconAnimadoP1', 'losing', false)
        elseif vida >= 0.4 and animAtual == 'losing' then
            playAnim('iconAnimadoP1', 'idle', false)
        end

        local animTerminou = getProperty('iconAnimadoP1.animation.curAnim.finished')
        animAtual = getProperty('iconAnimadoP1.animation.curAnim.name')

        if animTerminou and animAtual ~= 'idle' and animAtual ~= 'losing' then
            playAnim(
                'iconAnimadoP1',
                vida < 0.4 and 'losing' or 'idle',
                true
            )
        end
    end
end

function animarEntradaTexto(elapsed)
    textoTempo = textoTempo + elapsed

    local ENTRA, FICA, VAI = 0.25, 0.70, 1.05
    local escala, y

    if textoTempo < ENTRA then
        -- cresce passando um pouquinho do tamanho e volta
        local k = textoTempo / ENTRA - 1
        escala = textoGrande * (1 + 2.7 * k * k * k + 1.7 * k * k)
        y = textoGrandeY
    elseif textoTempo < FICA then
        escala = textoGrande
        y = textoGrandeY
    else
        local k = boundTo((textoTempo - FICA) / (VAI - FICA), 0, 1)
        k = k * k * (3 - 2 * k)
        escala = lerp(textoGrande, 1, k)
        y = lerp(textoGrandeY, textoCentroY, k)
    end

    setProperty('starPowerText.alpha', boundTo(textoTempo / 0.12, 0, 1))
    setProperty('starPowerText.scale.x', textoEscala * escala)
    setProperty('starPowerText.scale.y', textoEscala * escala)
    setProperty('starPowerText.y', textoStarPowerY + (y - textoCentroY))

    if textoTempo >= VAI then
        textoTempo = -1
    end
end

local function corDoLiquido(p)
    for i = 2, #CORES_LIQUIDO do
        local a, b = CORES_LIQUIDO[i - 1], CORES_LIQUIDO[i]
        if p <= b[1] then
            local k = (p - a[1]) / (b[1] - a[1])
            return lerp(a[2], b[2], k), lerp(a[3], b[3], k), lerp(a[4], b[4], k)
        end
    end
    local fim = CORES_LIQUIDO[#CORES_LIQUIDO]
    return fim[2], fim[3], fim[4]
end

function animarCabeca(elapsed)
    tempoOnda = tempoOnda + elapsed

    -- o nível sobe e desce macio até o valor do starPower
    local alvo = boundTo(starPower / starMax, 0, 1)
    nivelMostrado = lerp(nivelMostrado, alvo, boundTo(elapsed * 9, 0, 1))

    -- enchendo vai do roxo pro dourado; no Star Power esvazia sempre dourado
    local r, g, b = corDoLiquido(starActive and 1 or nivelMostrado)
    local corInteira = math.floor(r + 0.5) * 65536 + math.floor(g + 0.5) * 256 + math.floor(b + 0.5)

    agito = agito * math.exp(-elapsed * 2.5)
    ouro = lerp(ouro, starActive and 1 or 0, boundTo(elapsed * 6, 0, 1))

    local giro = CABECA_GIRO + math.sin(currentBeat * math.pi * 0.8) * 1.5

    if temLiquido then
        setShaderFloat('cabecaLiquido', 'uTime', tempoOnda)
        setShaderFloat('cabecaLiquido', 'uGiro', math.rad(giro))
        setShaderFloat('cabecaLiquido', 'uNivel', nivelMostrado)
        setShaderFloat('cabecaLiquido', 'uAgito', agito)
        setShaderFloat('cabecaLiquido', 'uOuro', ouro)
        setShaderFloat('cabecaLiquido', 'uR', r / 255)
        setShaderFloat('cabecaLiquido', 'uG', g / 255)
        setShaderFloat('cabecaLiquido', 'uB', b / 255)
    else
        local nivel = math.floor(nivelMostrado * NIVEIS + 0.5)
        local quadro = nivel * ONDAS + math.floor(tempoOnda * ONDAS_FPS) % ONDAS
        if quadro ~= nivelAtual then
            nivelAtual = quadro
            setProperty('cabecaLiquido.animation.frameIndex', quadro)
        end
        setProperty('cabecaLiquido.color', corInteira)
    end

    -- entra pulando pela esquerda; com as setas em cima, espera o aviso da música sair
    if getSongPosition() >= (downscroll and 0 or 4600) and cabecaEntrada < 1 then
        cabecaEntrada = math.min(cabecaEntrada + elapsed / 0.5, 1)
    end
    local e = cabecaEntrada - 1
    -- quanto o painel inteiro tá deslocado pro lado
    local fora = lerp(-280, 0, 1 + 2.7 * e * e * e + 1.7 * e * e)

    puloCabeca = puloCabeca * math.exp(-elapsed * 7)
    local pulo = 1 + puloCabeca

    for _, tag in ipairs({'cabecaVazia', 'cabecaLiquido', 'cabecaLinha'}) do
        -- vidro, molde e desenho têm o dobro do tamanho da tela
        local escalaX, escalaY = 0.5, 0.5
        if tag == 'cabecaLiquido' and not temLiquido then
            escalaX, escalaY = CABECA_W / QUADRO_W, CABECA_H / QUADRO_H
        end
        setProperty(tag .. '.x', fora + CABECA_X - CABECA_W / 2)
        setProperty(tag .. '.y', painelY + CABECA_Y - CABECA_H / 2)
        setProperty(tag .. '.scale.x', escalaX * pulo)
        setProperty(tag .. '.scale.y', escalaY * pulo)
        setProperty(tag .. '.angle', giro)
    end

    setProperty('cabecaPlaca.x', fora + PLACA_X)
    setProperty('cabecaPlaca.y', painelY + PLACA_Y)
end

function onTweenCompleted(tag)
    if tag == 'textoStarPowerSairAlpha' then
        if not textoStarPowerVisivel then
            setProperty('starPowerText.visible', false)
        end
    elseif tag == 'blackFlashEndOut' then
        removeLuaSprite('starBlackFlashEnd', true)
    end
end

function lerp(a, b, ratio)
    return a + ratio * (b - a)
end

function boundTo(value, min, max)
    return math.max(min, math.min(max, value))
end

function setRGBColor(group, index, color1, color2, color3)
    setPropertyFromGroup(group, index, 'rgbShader.r', color1)
    setPropertyFromGroup(group, index, 'rgbShader.g', color2)
    setPropertyFromGroup(group, index, 'rgbShader.b', color3)
end