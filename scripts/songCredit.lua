-- Variável para controlar se o vinil deve rodar ou não
local rodarVinil = false
local temTexto = false

local DENTRO, FORA = 14, -520      -- posicao x da placa na tela e escondida
local PLACA_Y = 424
local ESCALA = 0.7
local DISCO = 133
local DISCO_X, DISCO_Y = 4, 17     -- onde o disco fica na placa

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
    -- PARTE VISUAL: placa desenhada de cada musica (images/tocandoAgora/<pasta da musica>.png)
    -- com o disco girando por cima. Musica sem placa usa a caixinha com texto.
    -- -------------------------------------------------------------
    local placa = 'tocandoAgora/' .. songPath
    if checkFileExists('images/' .. placa .. '.png') then
        makeLuaSprite('nowPlayingBg', placa, FORA, PLACA_Y)
        scaleObject('nowPlayingBg', ESCALA, ESCALA)
    else
        makeLuaSprite('nowPlayingBg', nil, FORA, PLACA_Y + 38)
        makeGraphic('nowPlayingBg', 380, 100, '14111F')
        temTexto = true
        makeLuaText('nowPlayingText', "Tocando Agora:\n" .. tituloManual .. "\nPor: " .. criadorManual, 260, FORA, PLACA_Y + 58)
        setTextSize('nowPlayingText', 18)
        setObjectCamera('nowPlayingText', 'hud')
        setTextAlignment('nowPlayingText', 'center')
    end
    setObjectCamera('nowPlayingBg', 'hud')
    addLuaSprite('nowPlayingBg', true)
    if temTexto then addLuaText('nowPlayingText') end

    makeLuaSprite('nowPlayingVinyl', 'vinil', FORA + DISCO_X, PLACA_Y + DISCO_Y)
    setGraphicSize('nowPlayingVinyl', DISCO, DISCO)
    updateHitbox('nowPlayingVinyl')
    setObjectCamera('nowPlayingVinyl', 'hud')
    addLuaSprite('nowPlayingVinyl', true)
end

-- FUNÇÃO QUE RODA A CADA FRAME DO JOGO
function onUpdate(elapsed)
    if rodarVinil then
        -- Gira o vinil continuamente baseando-se no tempo real (velocidade: 150)
        setProperty('nowPlayingVinyl.angle', getProperty('nowPlayingVinyl.angle') + elapsed * 150)
    end
end

local function deslizar(x, curva)
    doTweenX('vinylMove', 'nowPlayingVinyl', x + DISCO_X, 0.5, curva)
    doTweenX('bgMove', 'nowPlayingBg', x, 0.5, curva)
    if temTexto then doTweenX('textMove', 'nowPlayingText', x + 125, 0.5, curva) end
end

-- ANIMAR PARA ENTRAR NA TELA
function onSongStart()
    deslizar(DENTRO, 'cubeOut')
    rodarVinil = true
    runTimer('hideNowPlaying', 4.0)
end

-- ANIMAR PARA SUMIR DA TELA (o disco continua girando enquanto sai)
function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'hideNowPlaying' then deslizar(FORA, 'cubeIn') end
end

function onTweenCompleted(tag)
    if tag == 'bgMove' and getProperty('nowPlayingBg.x') < 0 then rodarVinil = false end
end
