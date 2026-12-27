local qtdRiscos = 130
local opacidadeEscuro = 0.50
local opacidadeAzul = 0.32
local freqRelampago = 12
local volumeTrovao = 0.6
local opacidadeTempestade = 0.42

function onCreatePost()
    setProperty('npcs.visible', false)
    setProperty('npcs.alpha', 0)

    setProperty('JunePartyNew/npcs.visible', false)
    setProperty('JunePartyNew_npcs.visible', false)

    makeLuaSprite('filtroEscuro', nil, -300, -300)
    makeGraphic('filtroEscuro', screenWidth + 600, screenHeight + 600, '000000')
    setScrollFactor('filtroEscuro', 0, 0)
    setProperty('filtroEscuro.alpha', opacidadeEscuro)
    setObjectCamera('filtroEscuro', 'camGame')
    addLuaSprite('filtroEscuro', false)

    makeLuaSprite('tomChuva', nil, -300, -300)
    makeGraphic('tomChuva', screenWidth + 600, screenHeight + 600, '4A5B6D')
    setScrollFactor('tomChuva', 0, 0)
    setProperty('tomChuva.alpha', opacidadeAzul)
    setBlendMode('tomChuva', 'multiply')
    setObjectCamera('tomChuva', 'camGame')
    addLuaSprite('tomChuva', true)

    makeLuaSprite('filtroTempestade', nil, -300, -300)
    makeGraphic('filtroTempestade', screenWidth + 600, screenHeight + 600, '1A1C38')
    setScrollFactor('filtroTempestade', 0, 0)
    setProperty('filtroTempestade.alpha', opacidadeTempestade)
    setBlendMode('filtroTempestade', 'multiply')
    setObjectCamera('filtroTempestade', 'camGame')
    addLuaSprite('filtroTempestade', true)

    makeLuaSprite('telaPretaApagao', nil, -300, -300)
    makeGraphic('telaPretaApagao', screenWidth + 600, screenHeight + 600, '000000')
    setScrollFactor('telaPretaApagao', 0, 0)
    setProperty('telaPretaApagao.alpha', 0)
    setObjectCamera('telaPretaApagao', 'camGame')
    addLuaSprite('telaPretaApagao', true)

    -- Cria a morte falsa (sem isso ela nunca aparecia)
    makeAnimatedLuaSprite('newdaniidies', 'characters/newdaniidies', getProperty('boyfriendGroup.x'), getProperty('boyfriendGroup.y') + 300)
    scaleObject('newdaniidies', 0.46, 0.46)
    addAnimationByPrefix('newdaniidies', 'deathStart', 'firstDeath', 8, false)
    addAnimationByPrefix('newdaniidies', 'deathLoop', 'loop', 8, true)
    addOffset('newdaniidies', 'deathStart', 280, 841)
    addOffset('newdaniidies', 'deathLoop', 280, 841)
    addLuaSprite('newdaniidies', true)

    -- A morte fica ACIMA da tela preta
    setProperty('newdaniidies.visible', false)
    setProperty('newdaniidies.alpha', 1)
    setObjectCamera('newdaniidies', 'camGame')
    setObjectOrder('newdaniidies', getObjectOrder('telaPretaApagao') + 1)

    for i = 1, qtdRiscos do
        local tag = 'risco_chuva' .. i

        makeLuaSprite(tag, nil, math.random(-200, 1500), math.random(-800, 0))
        makeGraphic(tag, 2, math.random(15, 40), 'B4C8DF')

        setProperty(tag .. '.velocity.y', math.random(1300, 1900))
        setProperty(tag .. '.velocity.x', -150)
        setProperty(tag .. '.angle', -6)

        setProperty(tag .. '.alpha', math.random() * 0.4 + 0.15)
        setObjectCamera(tag, 'camGame')
        addLuaSprite(tag, true)
    end

    runTimer('avisoRelampago', math.random(5, freqRelampago))
end

function onUpdatePost(elapsed)
    for i = 1, qtdRiscos do
        local tag = 'risco_chuva' .. i

        if getProperty(tag .. '.y') > 850 then
            setProperty(tag .. '.y', math.random(-200, -50))
            setProperty(tag .. '.x', math.random(-200, 1500))
        end
    end

    if getProperty('newdaniidies.animation.curAnim.name') == 'deathStart' then
        if getProperty('newdaniidies.animation.curAnim.finished') then
            playAnim('newdaniidies', 'deathLoop', true)
        end
    end
end

function onStepHit()
    -- STEP 1584: Trovão e apagão
    if curStep == 1584 then
        cancelTimer('avisoRelampago')

        playSound('trovao', 1)
        playSound('trovao', 1)

        cameraFlash('camGame', 'FFFFFF', 0.15, true)
        setProperty('telaPretaApagao.alpha', 1.0)

        for i = 1, qtdRiscos do
            setProperty('risco_chuva' .. i .. '.visible', false)
        end
    end

    -- STEP 1659: Morte fake
    if curStep == 1659 then
        setProperty('newdaniidies.visible', true)
        setProperty('newdaniidies.alpha', 1)
        playAnim('newdaniidies', 'deathStart', true)

        setObjectOrder('newdaniidies', getObjectOrder('telaPretaApagao') + 1)
    end

    -- STEP 1743: Tudo começa a clarear
    if curStep == 1743 then
        doTweenAlpha('reacenderTela', 'telaPretaApagao', 0, 3.5, 'linear')

        doTweenAlpha('clarearEscuro', 'filtroEscuro', 0.10, 3.5, 'linear')
        doTweenAlpha('clarearChuva', 'tomChuva', 0.05, 3.5, 'linear')
        doTweenAlpha('clarearTempestade', 'filtroTempestade', 0.08, 3.5, 'linear')

        -- Morte fake desaparece junto com o fade
        doTweenAlpha('sumirMorteFake', 'newdaniidies', 0, 3.5, 'linear')

        opacidadeEscuro = 0.10
        opacidadeTempestade = 0.08

        for i = 1, 43 do
            setProperty('risco_chuva' .. i .. '.visible', true)
        end

        runTimer('avisoRelampago', math.random(6, freqRelampago))
    end

    -- STEP 1891: Garante que a morte esteja apagada
    if curStep == 1891 then
        setProperty('newdaniidies.visible', false)
        setProperty('newdaniidies.alpha', 1)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'avisoRelampago' then
        playSound('trovao', volumeTrovao)

        setProperty('filtroEscuro.alpha', 0)
        setProperty('filtroTempestade.alpha', 0)

        cameraFlash('camGame', 'FFFFFF', 0.2, true)

        doTweenAlpha('voltaEscuro', 'filtroEscuro', opacidadeEscuro, 0.6, 'linear')
        doTweenAlpha('voltaTempestade', 'filtroTempestade', opacidadeTempestade, 0.6, 'linear')

        runTimer('avisoRelampago', math.random(5, freqRelampago))
    end
end