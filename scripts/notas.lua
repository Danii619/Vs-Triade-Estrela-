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
local QUADROS = 60
local LUZ_BATIDAS = 4          -- a luz vai e volta uma vez a cada 4 batidas
local luzFps = 24

-- pulso
local PULSO_BATIDAS = 4        -- normal: a cada 4 batidas
local PULSO_MIN = 0.045        -- parte calma
local PULSO_MAX = 0.085        -- parte cheia de nota
local PULSO_STAR = 0.11        -- Star Power
local pulsoTempo = 9
local pulsoForca = 0
local acertos = 0

-- danca do Star Power: as quatro juntas, um passo por pulso
local PASSO_X = 30
local PASSO_TEMPO = 0.2
local lado = 1
local xDe, xPara, xAgora = 0, 0, 0
local passoTempo = 9
local estavaStar = false

local base = {}                -- tamanho normal de cada seta parada

local function noStar()
    return getVar('starPowerLigado') == true
end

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

-- toda nota nasce com a luz no mesmo ponto das outras
function onSpawnNote(id, direcao, tipo, segurada)
    if not ligado or segurada then return end
    setPropertyFromGroup('notes', id, 'animation.curAnim.frameRate', luzFps)
    setPropertyFromGroup('notes', id, 'animation.curAnim.curFrame', math.floor(getSongPosition() / 1000 * luzFps) % QUADROS)
end

function goodNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

function opponentNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

local function passo(x)
    xDe, xPara, passoTempo = xAgora, x, 0
end

function onBeatHit()
    if noStar() then
        -- musica rapida pulsa de 2 em 2, senao vira tremedeira
        if curBeat % (crochet >= 440 and 1 or 2) ~= 0 then return end
        pulsoForca = PULSO_STAR
        pulsoTempo = 0
        lado = -lado
        passo(lado * PASSO_X)
    elseif curBeat % PULSO_BATIDAS == 0 then
        pulsoForca = PULSO_MIN + (PULSO_MAX - PULSO_MIN) * math.min(1, acertos / 14)
        pulsoTempo = 0
        acertos = 0
    end
end

-- sobe rapido, desce macio e passa um tiquinho do ponto antes de parar
local function curvaPulso(t)
    if t < 0.05 then return t / 0.05 end
    t = t - 0.05
    return math.exp(-t * 9) * math.cos(t * 9)
end

local function curvaPasso(p)
    p = p - 1
    return 1 + 2.4 * p * p * p + 1.4 * p * p
end

function onUpdate(elapsed)
    if not base[0] then return end

    -- volta ao tamanho normal antes da engine posicionar as notas; o pulso entra em onUpdatePost
    if pulsoTempo < 0.6 then
        for i = 0, 7 do
            setPropertyFromGroup('strumLineNotes', i, 'scale.x', base[i])
            setPropertyFromGroup('strumLineNotes', i, 'scale.y', base[i])
        end
        pulsoTempo = pulsoTempo + elapsed
    end

    local star = noStar()
    if estavaStar and not star then passo(0) end      -- acabou: volta pro lugar
    estavaStar = star

    if passoTempo < PASSO_TEMPO then
        passoTempo = math.min(PASSO_TEMPO, passoTempo + elapsed)
        xAgora = xDe + (xPara - xDe) * curvaPasso(passoTempo / PASSO_TEMPO)
        for i = 0, 3 do
            setPropertyFromGroup('strumLineNotes', i + 4, 'x', _G['defaultPlayerStrumX' .. i] + xAgora)
        end
    end
end

function onUpdatePost(elapsed)
    if not base[0] or pulsoTempo >= 0.6 then return end
    local k = 1 + pulsoForca * curvaPulso(pulsoTempo)

    for i = 0, 7 do
        if getPropertyFromGroup('strumLineNotes', i, 'animation.curAnim.name') == 'static' then
            setPropertyFromGroup('strumLineNotes', i, 'scale.x', base[i] * k)
            setPropertyFromGroup('strumLineNotes', i, 'scale.y', base[i] * k)
        end
    end
    for i = 0, getProperty('notes.length') - 1 do
        if not getPropertyFromGroup('notes', i, 'isSustainNote') then
            setPropertyFromGroup('notes', i, 'scale.x', base[0] * k)
            setPropertyFromGroup('notes', i, 'scale.y', base[0] * k)
        end
    end
end
