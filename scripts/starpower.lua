local starPower = 0
local starMax = 100

local starGain = 2
local starMissLoss = 3

local starActive = false
local starDrain = 10

local barX = 1204             -- encostada no canto, fora das setas
local barY = 165

local barW = 75
local barH = 500

local iconTam = 80            -- tamanho da carinha
local iconOffsetX = -3
local iconOffsetY = -18

local iconColor = 0xFF32127D
local activeBarColor = 0xFFFFB65D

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
local coresSetas = {}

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

    -- Barra
    makeLuaSprite('starBase', 'starBase', 0, 0)
    setObjectCamera('starBase', 'hud')
    setGraphicSize('starBase', barW, barH)
    updateHitbox('starBase')
    setProperty('starBase.x', barX)
    setProperty('starBase.y', barY)
    addLuaSprite('starBase', true)

    makeLuaSprite('starFill', 'starFill', 0, 0)
    setObjectCamera('starFill', 'hud')
    addLuaSprite('starFill', true)
    setProperty('starFill.color', iconColor)

    -- Ícones da barra
    makeLuaSprite('starIcon', 'starIcon', 0, 0)
    setObjectCamera('starIcon', 'hud')
    setGraphicSize('starIcon', iconTam, iconTam)
    updateHitbox('starIcon')
    setProperty('starIcon.x', barX + iconOffsetX)
    addLuaSprite('starIcon', true)

    makeLuaSprite('starIcon_dourada', 'starIcon_dourada', 0, 0)
    setObjectCamera('starIcon_dourada', 'hud')
    setGraphicSize('starIcon_dourada', iconTam, iconTam)
    updateHitbox('starIcon_dourada')
    setProperty('starIcon_dourada.x', barX + iconOffsetX)
    setProperty('starIcon_dourada.alpha', 0)
    addLuaSprite('starIcon_dourada', true)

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

    updateStarPower()
end

function onBeatHit()
    if starActive then batida = 1 end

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

        updateStarPower()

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

        updateStarPower()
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

    setProperty('starFill.color', activeBarColor)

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

    -- só as setas do jogador (4 a 7); as do oponente ficam normais
    for i = 4, 7 do
        coresSetas[i] = lerCores('strumLineNotes', i)
        setRGBColor('strumLineNotes', i, COR_OURO[1], COR_OURO[2], COR_OURO[3])
        setPropertyFromGroup('strumLineNotes', i, 'rgbShader.enabled', true)
        setPropertyFromGroup('strumLineNotes', i, 'blend', 'multiply')
    end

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

    setProperty('starFill.color', iconColor)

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

    -- setas do jogador: cor e lugar de antes
    for i = 4, 7 do
        local c = coresSetas[i]
        if c then
            setRGBColor('strumLineNotes', i, c[1], c[2], c[3])
            -- parada = cinza (sem shader); apertada = colorida
            local anim = getPropertyFromGroup('strumLineNotes', i, 'animation.curAnim.name')
            setPropertyFromGroup('strumLineNotes', i, 'rgbShader.enabled', anim ~= 'static')
        end
        setPropertyFromGroup('strumLineNotes', i, 'blend', 'normal')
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
            updateStarPower()
            activateStarPower()
        elseif pos >= TUT_ENCHE then
            starPower = starMax * (pos - TUT_ENCHE) / (TUT_ATIVA - TUT_ENCHE)
            updateStarPower()
        end
    end

    currentBeat = (getSongPosition() / 1000) * (bpm / 60)

    local iconWobble = math.sin(currentBeat * math.pi * 0.8) * 2

    setProperty('starIcon.angle', iconWobble)
    setProperty('starIcon_dourada.angle', iconWobble)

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

        updateStarPower()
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

        -- a engine desliga a cor da seta toda vez que ela volta a ficar parada
        for i = 4, 7 do
            if not getPropertyFromGroup('strumLineNotes', i, 'rgbShader.enabled') then
                setPropertyFromGroup('strumLineNotes', i, 'rgbShader.enabled', true)
            end
        end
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

function updateStarPower()
    local percent = starPower / starMax

    if percent < 0 then
        percent = 0
    end

    if percent > 1 then
        percent = 1
    end

    local fillH = barH * percent

    if fillH < 1 then
        fillH = 1
    end

    setGraphicSize('starFill', barW, fillH)
    updateHitbox('starFill')

    setProperty('starFill.x', barX)

    local fillTopY = barY + barH - fillH

    setProperty('starFill.y', fillTopY)

    setProperty('starIcon.x', barX + iconOffsetX)
    setProperty('starIcon.y', fillTopY + iconOffsetY)

    setProperty('starIcon_dourada.x', barX + iconOffsetX)
    setProperty('starIcon_dourada.y', fillTopY + iconOffsetY)

    setProperty('starIcon_dourada.alpha', percent)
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