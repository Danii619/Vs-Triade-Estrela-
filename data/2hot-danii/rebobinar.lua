-- DESLIGADO: usava mouseX, setSongTime, pauseMusic e resumeMusic, que a engine nao tem,
-- entao cada clique dava erro. E o R ja e a tecla de reiniciar. Pra religar, apague a linha abaixo.
do return end

local teclaRebobinar = 'R'
local tempoRebobinar = 5
local duracaoEfeito = 5

local podeRebobinar = true
local rebobinando = false

local btnRewind = 'btnRewind'
local btnPlay = 'btnPlay'

function onCreate()
    -- Overlay
    makeLuaSprite('rewindOverlay', nil, 0, 0)
    makeGraphic('rewindOverlay', screenWidth, screenHeight, '000000')
    setObjectCamera('rewindOverlay', 'other')
    setProperty('rewindOverlay.alpha', 0)
    addLuaSprite('rewindOverlay', true)

    -- Texto
    makeLuaText('rewindText', 'REWIND', 0, 0, 0)
    setTextSize('rewindText', 48)
    setTextAlignment('rewindText', 'center')
    setObjectCamera('rewindText', 'other')
    screenCenter('rewindText', 'xy')
    setProperty('rewindText.alpha', 0)
    addLuaText('rewindText')

    -- Botão REWIND
    makeLuaSprite(btnRewind, nil, screenWidth - 180, screenHeight - 150)
    makeGraphic(btnRewind, 70, 70, 'FFFFFF')
    setObjectCamera(btnRewind, 'other')
    setProperty(btnRewind .. '.alpha', 0.75)
    addLuaSprite(btnRewind, true)

    makeLuaText('rewindIcon', '<<', 70, screenWidth - 180, screenHeight - 145)
    setTextSize('rewindIcon', 30)
    setTextAlignment('rewindIcon', 'center')
    setObjectCamera('rewindIcon', 'other')
    addLuaText('rewindIcon')

    -- Botão PLAY
    makeLuaSprite(btnPlay, nil, screenWidth - 100, screenHeight - 150)
    makeGraphic(btnPlay, 70, 70, 'FFFFFF')
    setObjectCamera(btnPlay, 'other')
    setProperty(btnPlay .. '.alpha', 0.75)
    addLuaSprite(btnPlay, true)

    makeLuaText('playIcon', '>', 70, screenWidth - 100, screenHeight - 145)
    setTextSize('playIcon', 30)
    setTextAlignment('playIcon', 'center')
    setObjectCamera('playIcon', 'other')
    addLuaText('playIcon')

    -- Os botões começam escondidos
    setProperty(btnRewind .. '.visible', false)
    setProperty('rewindIcon.visible', false)
    setProperty(btnPlay .. '.visible', false)
    setProperty('playIcon.visible', false)
end

function onUpdate()
    -- Tecla R
    if keyboardJustPressed(teclaRebobinar) and podeRebobinar and not rebobinando then
        rebobinar()
    end

    -- Clique no botão REWIND
    if mouseClicked('left') and podeRebobinar and not rebobinando then
        if mouseX >= screenWidth - 180 and mouseX <= screenWidth - 110
        and mouseY >= screenHeight - 150 and mouseY <= screenHeight - 80 then
            rebobinar()
        end
    end
end

function onPause()
    mostrarBotoes()
end

function onResume()
    esconderBotoes()
end

function mostrarBotoes()
    setProperty(btnRewind .. '.visible', true)
    setProperty('rewindIcon.visible', true)
    setProperty(btnPlay .. '.visible', true)
    setProperty('playIcon.visible', true)
end

function esconderBotoes()
    setProperty(btnRewind .. '.visible', false)
    setProperty('rewindIcon.visible', false)
    setProperty(btnPlay .. '.visible', false)
    setProperty('playIcon.visible', false)
end

function rebobinar()
    rebobinando = true
    podeRebobinar = false

    -- Pausa
    setProperty('paused', true)
    pauseMusic()

    -- Efeito
    setProperty('rewindOverlay.alpha', 0.75)
    setProperty('rewindText.alpha', 1)

    -- Volta no chart
    runTimer('voltarChart', 0.1)

    -- Duração do efeito
    runTimer('terminarRewind', duracaoEfeito)
end

function onTimerCompleted(tag)
    if tag == 'voltarChart' then
        local posicaoAtual = getSongPosition()
        local novaPosicao = math.max(0, posicaoAtual - (tempoRebobinar * 1000))

        setSongTime(novaPosicao)
        setProperty('songTime', novaPosicao)

        setProperty('paused', false)
        resumeMusic()
    end

    if tag == 'terminarRewind' then
        doTweenAlpha('rewindFade', 'rewindOverlay', 0, 0.5, 'linear')
        doTweenAlpha('rewindTextFade', 'rewindText', 0, 0.5, 'linear')

        runTimer('liberarRewind', 0.5)
    end

    if tag == 'liberarRewind' then
        rebobinando = false
        podeRebobinar = true
    end
end