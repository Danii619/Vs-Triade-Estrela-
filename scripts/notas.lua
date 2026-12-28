-- Notas novas (images/noteSkins/NOTE_assets): cores de cada seta
-- ordem: esquerda, baixo, cima, direita | {cor da nota, linha e brilho, lado escuro}
local CORES = {
    {'9B30FF', 'FFFFFF', '5F12B0'},
    {'2FA8F5', 'FFFFFF', '1468AD'},
    {'9FE000', 'FFFFFF', '5C8A00'},
    {'FF4757', 'FFFFFF', 'B01C34'},
}
local CANAL = {'r', 'g', 'b'}
local cor = {}
local ligado = false

-- luz no vidro: os quadros vao, param, voltam e param (images/noteSkins/NOTE_assets.xml)
local QUADROS = 90
local LUZ_BATIDAS = 4          -- a luz vai e volta uma vez a cada 4 batidas
local luzFps = 35
local luzAntes = -1

-- pulso: cada seta e uma molinha, e o pulso corre da esquerda pra direita
local PULSO_BATIDAS = 4        -- normal: a cada 4 batidas
local PULSO_MIN = 0.07         -- parte calma
local PULSO_MAX = 0.12         -- parte cheia de nota
local PULSO_STAR = 0.13        -- Star Power
local PULSO_ATRASO = 0.035     -- de uma seta pra outra
local PULSO_FIM = 1.0
local pulsoTempo = 9
local pulsoForca = 0
local acertos = 0

local base = {}                -- tamanho normal de cada seta parada

local function pintar(grupo, i, d)
    for c = 1, 3 do
        setPropertyFromGroup(grupo, i, 'rgbShader.' .. CANAL[c], cor[d][c])
    end
end

function onCreatePost()
    -- se a pessoa escolheu outra skin nas opções, não mexe
    ligado = getPropertyFromClass('backend.ClientPrefs', 'data.noteSkin') == 'Default'
    if not ligado then return end

    for d = 1, 4 do
        cor[d] = {}
        for c = 1, 3 do
            cor[d][c] = getColorFromHex(CORES[d][c])
            setPropertyFromClass('objects.Note', 'globalRgbShaders[' .. (d - 1) .. '].' .. CANAL[c], cor[d][c])
        end
    end

    -- em musica rapida a luz leva o dobro de batidas, pra nao virar pisca-pisca
    local volta = crochet / 1000 * LUZ_BATIDAS
    while volta < 1.9 do volta = volta * 2 end
    luzFps = QUADROS / volta

    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') ~= 'Hurt Note' then
            pintar('unspawnNotes', i, getPropertyFromGroup('unspawnNotes', i, 'noteData') % 4 + 1)
        end
        if getPropertyFromGroup('unspawnNotes', i, 'isSustainNote') then
            setPropertyFromGroup('unspawnNotes', i, 'multAlpha', 1)   -- nota segurada sem transparência
        end
    end
end

function onCountdownStarted()
    for i = 0, 7 do
        base[i] = getPropertyFromGroup('strumLineNotes', i, 'scale.x')
        if ligado then pintar('strumLineNotes', i, i % 4 + 1) end
    end
end

local function quadroDaLuz()
    return math.floor(getSongPosition() / 1000 * luzFps) % QUADROS
end

-- toda nota nasce com a luz no mesmo ponto das outras
function onSpawnNote(id, direcao, tipo, segurada)
    if not ligado or segurada then return end
    setPropertyFromGroup('notes', id, 'animation.curAnim.frameRate', luzFps)
    setPropertyFromGroup('notes', id, 'animation.curAnim.curFrame', quadroDaLuz())
    -- as lascas do Sick sao desenho chapado: o 0.6 padrao da engine vira opaco (0 continua desligado)
    setPropertyFromGroup('notes', id, 'noteSplashData.a', math.min(1, getPropertyFromGroup('notes', id, 'noteSplashData.a') / 0.6))
end

function goodNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

function opponentNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

function onBeatHit()
    if getVar('starPowerLigado') == 1 then
        -- musica rapida pulsa de 2 em 2, senao vira tremedeira
        if curBeat % (crochet >= 380 and 1 or 2) ~= 0 then return end
        pulsoForca = PULSO_STAR
        pulsoTempo = 0
    elseif curBeat % PULSO_BATIDAS == 0 then
        pulsoForca = PULSO_MIN + (PULSO_MAX - PULSO_MIN) * math.min(1, acertos / 14)
        pulsoTempo = 0
        acertos = 0
    end
end

-- cresce, passa do ponto e balanca ate parar
local function mola(t)
    if t <= 0 then return 0 end
    if t < 0.07 then
        local k = 1 - t / 0.07
        return 1 - k * k
    end
    t = t - 0.07
    return math.exp(-t * 6.5) * math.cos(t * 13)
end

-- estica primeiro pra cima e depois pros lados, que nem gelatina
local function tamanho(d)
    local t = pulsoTempo - d * PULSO_ATRASO
    return 1 + pulsoForca * mola(t - 0.045), 1 + pulsoForca * mola(t)
end

function onUpdate(elapsed)
    if not base[0] or pulsoTempo >= PULSO_FIM then return end

    -- volta ao tamanho normal antes da engine posicionar as notas; o pulso entra em onUpdatePost
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'scale.x', base[i])
        setPropertyFromGroup('strumLineNotes', i, 'scale.y', base[i])
    end
    pulsoTempo = pulsoTempo + elapsed
end

function onUpdatePost(elapsed)
    if not base[0] then return end
    local pulsa = pulsoTempo < PULSO_FIM
    local luz = ligado and quadroDaLuz() or luzAntes
    local mudou = luz ~= luzAntes
    luzAntes = luz
    if not pulsa and not mudou then return end

    local sx, sy = {}, {}
    if pulsa then
        for d = 0, 3 do sx[d], sy[d] = tamanho(d) end
    end

    for i = 0, 7 do
        if getPropertyFromGroup('strumLineNotes', i, 'animation.curAnim.name') == 'static' then
            if mudou then setPropertyFromGroup('strumLineNotes', i, 'animation.curAnim.curFrame', luz) end
            if pulsa then
                setPropertyFromGroup('strumLineNotes', i, 'scale.x', base[i] * sx[i % 4])
                setPropertyFromGroup('strumLineNotes', i, 'scale.y', base[i] * sy[i % 4])
            end
        end
    end

    if not pulsa then return end
    for i = 0, getProperty('notes.length') - 1 do
        if not getPropertyFromGroup('notes', i, 'isSustainNote') then
            local d = getPropertyFromGroup('notes', i, 'noteData') % 4
            setPropertyFromGroup('notes', i, 'scale.x', base[0] * sx[d])
            setPropertyFromGroup('notes', i, 'scale.y', base[0] * sy[d])
        end
    end
end
