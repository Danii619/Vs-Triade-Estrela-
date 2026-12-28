-- Variável para controlar se o vinil deve rodar ou não
local rodarVinil = false

function onCreate()
    local currentSong = string.lower(songName)
    local tituloManual = ""
    local criadorManual = ""

    -- -------------------------------------------------------------
    -- CONFIGURAÇÃO DAS SUAS 5 MÚSICAS ENVIADAS
    -- -------------------------------------------------------------
    if currentSong == 'gohigh' then
        tituloManual = 'High: Toby Fox MIX'
        criadorManual = 'Dislamp'

    elseif currentSong == 'junkyard' then
        tituloManual = 'Junkyard'
        criadorManual = 'BAnims'

    elseif currentSong == '2hot-danii' then
        tituloManual = '2hot: BF MIX'
        criadorManual = 'RixFX'

    elseif currentSong == 'daniibattle' then
        tituloManual = 'Dadbattle: 2025 REMIX'
        criadorManual = 'Sonnah'

    elseif currentSong == 'starmess' then
        tituloManual = 'STARMESS'
        criadorManual = 'Sleepless'
        
    elseif currentSong == 'tutorialdanii' then
        tituloManual = 'Tutorial: Danii Mix'
        criadorManual = 'Creator Danii'

    elseif currentSong == 'two left feet' or currentSong == 'last drink' or currentSong == 'little flag' or currentSong == 'bopeebo danii mix' or currentSong == 'one more thing'
        or currentSong == 'relogio parado' or currentSong == 'cafe das tres' or currentSong == 'quase manha' then
        criadorManual = 'Creator Danii'
        tituloManual = songName

    else
        tituloManual = songName
        criadorManual = 'Autor Desconhecido'
    end

    -- -------------------------------------------------------------
    -- PARTE VISUAL (VINIL 120x120)
    -- -------------------------------------------------------------
    
    -- 1. DISCO DE VINIL
    makeLuaSprite('nowPlayingVinyl', 'vinil', -500, 445)
    setGraphicSize('nowPlayingVinyl', 120, 120)
    updateHitbox('nowPlayingVinyl')
    setObjectCamera('nowPlayingVinyl', 'hud')
    addLuaSprite('nowPlayingVinyl', true)

    -- 2. CAIXINHA PRETA DE FUNDO
    makeLuaSprite('nowPlayingBg', '', -450, 460)
    makeGraphic('nowPlayingBg', 350, 90, '000000')
    setObjectCamera('nowPlayingBg', 'hud')
    setProperty('nowPlayingBg.alpha', 0.6)
    addLuaSprite('nowPlayingBg', true)

    -- 3. TEXTO
    local textoExibido = "Tocando Agora:\n" .. tituloManual .. "\nPor: " .. criadorManual
    makeLuaText('nowPlayingText', textoExibido, 350, -450, 470)
    setTextSize('nowPlayingText', 18)
    setObjectCamera('nowPlayingText', 'hud')
    setTextAlignment('nowPlayingText', 'center')
    addLuaText('nowPlayingText')
end

-- FUNÇÃO QUE RODA A CADA FRAME DO JOGO
function onUpdate(elapsed)
    if rodarVinil then
        -- Gira o vinil continuamente baseando-se no tempo real (velocidade: 150)
        local anguloAtual = getProperty('nowPlayingVinyl.angle')
        setProperty('nowPlayingVinyl.angle', anguloAtual + (elapsed * 150))
    end
end

-- ANIMAR PARA ENTRAR NA TELA
function onSongStart()
    doTweenX('vinylIn', 'nowPlayingVinyl', 20, 0.5, 'cubeOut')
    doTweenX('bgIn', 'nowPlayingBg', 90, 0.5, 'cubeOut')
    doTweenX('textIn', 'nowPlayingText', 90, 0.5, 'cubeOut')

    -- Ativa o movimento de rotação assim que o painel entra
    rodarVinil = true

    runTimer('hideNowPlaying', 4.0)
end

-- ANIMAR PARA SUMIR DA TELA
function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'hideNowPlaying' then
        -- Desativa a rotação contínua
        rodarVinil = false
        
        -- Faz o vinil voltar suavemente ao ângulo reto (0) enquanto desliza para fora
        doTweenAngle('vinylResetAngle', 'nowPlayingVinyl', 0, 0.5, 'cubeIn')
        
        doTweenX('vinylOut', 'nowPlayingVinyl', -500, 0.5, 'cubeIn')
        doTweenX('bgOut', 'nowPlayingBg', -450, 0.5, 'cubeIn')
        doTweenX('textOut', 'nowPlayingText', -450, 0.5, 'cubeIn')
    end
end
