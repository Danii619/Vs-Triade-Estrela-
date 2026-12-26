local starPower = 0
local starMax = 100

local starGain = 2
local starMissLoss = 3

local starActive = false
local starDrain = 10

-- Cabeça do Danii que enche de líquido (images/starpower/)
local PASTA_CABECA = 'starpower/'
local CABECA_W, CABECA_H = 164, 152
local CABECA_X, CABECA_Y = 92, 618     -- centro da cabeça
local CABECA_GIRO = -9                 -- inclinação dela
local PLACA_X, PLACA_Y = 0, 586        -- canto da plaquinha torta
local ESTRELAS = {{192, 618}, {199, 647}, {206, 676}}  -- centros, de cima pra baixo
local painelY = 0                      -- sobe tudo pra quem joga com as setas embaixo
local estrelaAcesa = {false, false, false}
local estrelaPulo = {0, 0, 0}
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

local shaderName = 'starPowerShader'
local temShader = false   -- só usa se o arquivo existir em shaders/

local shaderIntensity = 0
local shaderTarget = 0
local shaderTime = 0

local opacidadeLaranja = 0.225
local qtdEstrelas = 20

local COR_OURO = {0xFFD700, 0xFFAA00, 0xFFFFFF}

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
local textoEscala = 0.085      -- tamanho do texto (aumenta/diminui aqui)
local textoCentroX = 645      -- centro horizontal do texto
local textoCentroY = 160       -- centro vertical do texto
local textoPulso = 1.15        -- força do pulso no beat (1.0 = sem pulso)
local textoPulsoVelocidade = 12 -- velocidade da volta ao tamanho normal
local textoStarPowerX = 0      -- calculado no onCreatePost
local textoStarPowerY = 0      -- calculado no onCreatePost
local textoStarPowerVisivel = false

-- Entrada do texto: chega grande no meio, dá um pulo e vai pro lugar
local textoGrande = 2.4        -- quantas vezes maior na entrada
local textoGrandeY = 330       -- altura do centro da tela onde ele aparece
local textoTempo = -1          -- tempo da entrada (-1 = já terminou)

-- Batida: os raios de sol dão uma acendida e apagam
local batida = 0
local batidaVelocidade = 5

-- Tutorial Danii Mix: Star Power "de mentirinha", só acontece depois do rebobinar
local tutorial = false
local tutorialUsado = false
local TUT_ENCHE = 47400   -- a barra começa a encher (durante o rebobinar)
local TUT_ATIVA = 50250   -- liga o Star Power
local TUT_FIM = 94200     -- a barra zera junto com o fim da música

function onCreatePost()
    tutorial = string.lower(songName) == 'tutorialdanii'
    precacheSound('cheering')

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
            nil,
            math.random(0, screenWidth + 200),
            math.random(750, 1100)
        )

        makeGraphic(
            tag,
            math.random(6, 12),
            math.random(6, 12),
            'FFE666'
        )

        setProperty(tag .. '.alpha', 0)
        setBlendMode(tag, 'add')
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

    -- Shader: camada transparente por cima do jogo e atrás do HUD
    if checkFileExists('shaders/' .. shaderName .. '.frag') then
        makeLuaSprite('starShaderLayer', nil, 0, 0)
        makeGraphic('starShaderLayer', screenWidth, screenHeight, 'FFFFFF')
        setObjectCamera('starShaderLayer', 'hud')
        initLuaShader(shaderName)
        temShader = setSpriteShader('starShaderLayer', shaderName) == true
        if temShader then
            setShaderFloat('starShaderLayer', 'uIntensity', 0)
            setShaderFloat('starShaderLayer', 'uTime', 0)
            setShaderFloat('starShaderLayer', 'uBatida', 0)
            setProperty('starShaderLayer.visible', false)
            addLuaSprite('starShaderLayer', false)
        else
            removeLuaSprite('starShaderLayer', true)   -- shaders desligados nas opções
        end
    end

    -- atrás das notas, pra não tampar nada quando chega grande
    addLuaSprite('starPowerText', false)

    -- painel do canto, de trás pra frente: plaquinha, estrelas, cabeça vazia, líquido e o desenho
    painelY = downscroll and -530 or 0

    if checkFileExists('shaders/' .. shaderLiquido .. '.frag') then
        initLuaShader(shaderLiquido)
        makeLuaSprite('cabecaLiquido', PASTA_CABECA .. 'cabeca_mascara', 0, 0)
        temLiquido = setSpriteShader('cabecaLiquido', shaderLiquido) == true
    end

    if not temLiquido then
        makeLuaSprite('cabecaLiquido', nil, 0, 0)
        loadGraphic('cabecaLiquido', PASTA_CABECA .. 'cabeca_liquido', QUADRO_W, QUADRO_H)
        for n = 0, NIVEIS do
            local quadros = {}
            for o = 1, ONDAS do quadros[o] = n * ONDAS + o - 1 end
            addAnimation('cabecaLiquido', 'nivel' .. n, quadros, ONDAS_FPS, true)
        end
    end

    makeLuaSprite('cabecaPlaca', PASTA_CABECA .. 'cabeca_placa', 0, 0)
    makeLuaSprite('cabecaVazia', PASTA_CABECA .. 'cabeca_vazia', 0, 0)
    makeLuaSprite('cabecaLinha', PASTA_CABECA .. 'cabeca_linha', 0, 0)

    setGraphicSize('cabecaPlaca', 264, 140)
    updateHitbox('cabecaPlaca')
    setObjectCamera('cabecaPlaca', 'hud')
    addLuaSprite('cabecaPlaca', false)

    for i = 1, 3 do
        local tag = 'cabecaEstrela' .. i
        makeLuaSprite(tag, PASTA_CABECA .. 'estrela', 0, 0)
        setGraphicSize(tag, 28, 28)
        updateHitbox(tag)
        setObjectCamera(tag, 'hud')
        addLuaSprite(tag, false)
    end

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
        batida = 1
        puloCabeca = math.max(puloCabeca, 0.04)
    end

    if starActive then
        setProperty('gf.specialAnim', true)
        playAnim('gf', 'star-power', true)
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
            activateStarPower()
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
    if not starActive and not tutorial then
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

local function dourarNotas()
    for i = 0, getProperty('notes.length') - 1 do
        if getPropertyFromGroup('notes', i, 'rgbShader.r') ~= COR_OURO[1] then
            coresNotas[chaveDaNota(i)] = lerCores('notes', i)
            setRGBColor('notes', i, COR_OURO[1], COR_OURO[2], COR_OURO[3])
            setPropertyFromGroup('notes', i, 'rgbShader.enabled', true)
        end
    end
end

-- A imagem das notas é vermelha pura: quem pinta é o rgbShader.
-- Por isso ele volta com a cor original, em vez de ser desligado.
local function restaurarNotas()
    for i = 0, getProperty('notes.length') - 1 do
        local c = coresNotas[chaveDaNota(i)]
        if c then
            setRGBColor('notes', i, c[1], c[2], c[3])
            setPropertyFromGroup('notes', i, 'rgbShader.enabled', c[4])
        end
    end
    coresNotas = {}
end

function activateStarPower()
    starActive = true
    shaderTarget = 1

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
    batida = 1

    -- Ativar ícone animado e esconder o ícone original
    usandoIconeAnimado = true
    setProperty('iconP1.visible', false)
    setProperty('iconAnimadoP1.visible', true)
    playAnim('iconAnimadoP1', 'idle', true)

    setProperty('gf.specialAnim', true)
    playAnim('gf', 'star-power', true)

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

    setProperty('defaultCamZoom', getProperty('defaultCamZoom') - 0.20)
end

function onTimerCompleted(tag)
    if tag == 'removerBlackFlash' then
        removeLuaSprite('starBlackFlash', true)
    end
end

function deactivateStarPower()
    starActive = false
    shaderTarget = 0

    setProperty('gf.specialAnim', false)
    playAnim('gf', 'idle', true)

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

    setProperty('defaultCamZoom', getProperty('defaultCamZoom') + 0.20)
end

function onUpdate(elapsed)
    if tutorial and not tutorialUsado then
        local pos = getSongPosition()
        if pos >= TUT_ATIVA then
            tutorialUsado = true
            starPower = starMax
            starDrain = starMax / ((TUT_FIM - TUT_ATIVA) / 1000)
            activateStarPower()
        elseif pos >= TUT_ENCHE then
            starPower = starMax * (pos - TUT_ENCHE) / (TUT_ATIVA - TUT_ENCHE)
        end
    end

    currentBeat = (getSongPosition() / 1000) * (bpm / 60)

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

        if starPower <= 0 then
            starPower = 0
            deactivateStarPower()
        end

    end

    if temShader and shaderIntensity ~= shaderTarget then
        local speed = 4 * elapsed

        if shaderTarget > shaderIntensity then
            shaderIntensity = math.min(shaderIntensity + speed, shaderTarget)
        else
            shaderIntensity = math.max(shaderIntensity - speed, shaderTarget)
        end

        setShaderFloat('starShaderLayer', 'uIntensity', shaderIntensity)
        setProperty('starShaderLayer.visible', shaderIntensity > 0)
    end

    if temShader and shaderIntensity > 0 then
        shaderTime = shaderTime + elapsed
        setShaderFloat('starShaderLayer', 'uTime', shaderTime)

        batida = math.max(batida - batidaVelocidade * elapsed * batida, 0)
        setShaderFloat('starShaderLayer', 'uBatida', batida)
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
        if nivel ~= nivelAtual then
            nivelAtual = nivel
            -- continua a ondinha de onde ela estava
            playAnim('cabecaLiquido', 'nivel' .. nivel, true, false, math.floor(tempoOnda * ONDAS_FPS) % ONDAS)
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

    -- as três estrelas acendem de baixo pra cima: 1/3, 2/3 e cheia
    for i = 1, 3 do
        local tag = 'cabecaEstrela' .. i
        local ordem = 4 - i
        local acesa
        if starActive then
            acesa = nivelMostrado > (ordem - 1) / 3
        else
            acesa = nivelMostrado >= ordem / 3 - 0.01
        end

        if acesa and not estrelaAcesa[i] then estrelaPulo[i] = 0.6 end
        estrelaAcesa[i] = acesa
        estrelaPulo[i] = estrelaPulo[i] * math.exp(-elapsed * 6)

        local escala = 0.5 * ((acesa and 1 or 0.85) + estrelaPulo[i])
        setProperty(tag .. '.x', fora + ESTRELAS[i][1] - 14)
        setProperty(tag .. '.y', painelY + ESTRELAS[i][2] - 14)
        setProperty(tag .. '.scale.x', escala)
        setProperty(tag .. '.scale.y', escala)
        setProperty(tag .. '.color', acesa and 0xFFCD1E or 0x54466E)
    end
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