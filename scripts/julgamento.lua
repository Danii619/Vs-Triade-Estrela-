-- Classificacao das notas numa plaquinha no canto direito (images/julgamento/):
-- a setinha muda de carinha, a palavra pula e o combo fica do lado
local PASTA = 'julgamento/'
local ORDEM = {sick = 0, good = 1, bad = 2, shit = 3, miss = 4}
local MAX_NUM = 4                      -- quantos algarismos de combo cabem

-- posicoes dentro da plaquinha
local CARA_X, CARA_Y, CARA = 102, -39, 150
local PALAVRA_X, PALAVRA_Y, PALAVRA_W, PALAVRA_H = 40, 50, 210, 95
local NUM_X, NUM_Y, NUM_W, NUM_H, NUM_PASSO = 42, 21, 42, 52, 28

local PALAVRA_FICA = 0.75              -- quanto tempo a palavra fica depois da nota

local ligado = false
local painelX, painelY = 0, 0
local entrada = 0
local tempoNota = 9                    -- desde a ultima nota
local tempoBatida = 9
local lado = 1
local triste = false
local qtdNum = 0

local function quadros(tag, img, w, h, n)
    makeLuaSprite(tag, nil, 0, 0)
    loadGraphic(tag, PASTA .. img, w, h)
    for i = 0, n - 1 do addAnimation(tag, 'q' .. i, {i}, 1, true) end
    playAnim(tag, 'q0', true)
    setGraphicSize(tag, w / 2, h / 2)
    updateHitbox(tag)
    setObjectCamera(tag, 'hud')
    addLuaSprite(tag, false)           -- atras das notas
end

function onCreatePost()
    if getPropertyFromClass('backend.ClientPrefs', 'data.hideHud') then return end
    ligado = true

    -- desliga as classificacoes padrao da engine
    setProperty('showRating', false)
    setProperty('showCombo', false)
    setProperty('showComboNum', false)

    painelX = screenWidth - 264
    painelY = downscroll and 56 or 586

    makeLuaSprite('julgaPlaca', PASTA .. 'placa', 0, 0)
    setGraphicSize('julgaPlaca', 264, 140)
    updateHitbox('julgaPlaca')
    setObjectCamera('julgaPlaca', 'hud')
    addLuaSprite('julgaPlaca', false)

    quadros('julgaCara', 'carinhas', 300, 300, 5)
    for i = 1, MAX_NUM + 1 do quadros('julgaNum' .. i, 'numeros', 84, 104, 11) end
    quadros('julgaPalavra', 'palavras', 420, 190, 5)

    playAnim('julgaCara', 'q1', true)
    setProperty('julgaPalavra.alpha', 0)
    for i = 1, MAX_NUM + 1 do setProperty('julgaNum' .. i .. '.visible', false) end
    arrumar()
end

local function mostrarCombo(n)
    local texto = tostring(math.max(0, math.min(n, 9999)))
    qtdNum = #texto + 1
    for i = 1, MAX_NUM + 1 do
        local tag = 'julgaNum' .. i
        setProperty(tag .. '.visible', i <= qtdNum)
        if i <= qtdNum then
            playAnim(tag, 'q' .. (i == 1 and 10 or string.sub(texto, i - 1, i - 1)), true)
        end
    end
end

local function julgar(nome, combo)
    local q = ORDEM[nome]
    if not ligado or not q then return end
    playAnim('julgaCara', 'q' .. q, true)
    playAnim('julgaPalavra', 'q' .. q, true)
    triste = q >= 2
    tempoNota = 0
    lado = -lado
    mostrarCombo(combo)
end

function goodNoteHit(id, direcao, tipo, segurada)
    if segurada then return end
    julgar(getPropertyFromGroup('notes', id, 'rating'), getProperty('combo'))
end

function noteMiss(id, direcao, tipo, segurada)
    if not segurada then julgar('miss', 0) end
end

function onBeatHit()
    tempoBatida = 0
end

-- vai alem do ponto e balanca ate parar
local function mola(t, forca)
    return math.exp(-t * 9) * math.cos(t * 20) * forca
end

local function por(tag, x, y, sx, sy, giro)
    setProperty(tag .. '.x', x)
    setProperty(tag .. '.y', y)
    setProperty(tag .. '.scale.x', sx * 0.5)     -- os desenhos tem o dobro do tamanho da tela
    setProperty(tag .. '.scale.y', sy * 0.5)
    setProperty(tag .. '.angle', giro)
end

function arrumar()
    -- entra pulando pela direita
    local e = entrada - 1
    local x = painelX + 300 * (1 - (1 + 2.7 * e * e * e + 1.7 * e * e))
    setProperty('julgaPlaca.x', x)
    setProperty('julgaPlaca.y', painelY)

    -- carinha: respira na batida e da um pulinho em cada nota (ou treme, se foi mal)
    local bate = math.exp(-tempoBatida * 7) * 0.05
    local pulo = tempoNota < 0.28 and math.sin(tempoNota / 0.28 * math.pi) or 0
    local estica = mola(tempoNota, 0.16)
    local treme = triste and math.sin(tempoNota * 55) * math.exp(-tempoNota * 7) * 6 or 0
    por('julgaCara', x + CARA_X + treme, painelY + CARA_Y - (triste and 0 or pulo * 16) + bate * 40,
        1 + bate - estica * 0.7, 1 - bate + estica, 3 + (triste and 0 or mola(tempoNota, 7) * lado))

    -- palavra: estoura, assenta e some
    local some = math.max(0, math.min(1, (tempoNota - PALAVRA_FICA) / 0.18))
    local tam = (tempoNota < 0.06 and 0.65 + tempoNota / 0.06 * 0.35 or 1 + mola(tempoNota - 0.06, 0.20)) * (1 - some * 0.35)
    setProperty('julgaPalavra.alpha', 1 - some)
    por('julgaPalavra', x + PALAVRA_X + treme * 0.6, painelY + PALAVRA_Y + some * 10, tam, tam, -3 + mola(tempoNota, 5) * lado)

    -- combo: com tres algarismos ou mais fica mais juntinho
    local k = qtdNum > 3 and 0.78 or 1
    for i = 1, qtdNum do
        local n = mola(math.max(0, tempoNota - i * 0.02), 0.22)
        por('julgaNum' .. i, x + NUM_X + (i - 1) * NUM_PASSO * k - (1 - k) * NUM_W / 2, painelY + NUM_Y - n * 18, k * (1 + n * 0.6), k * (1 + n), -4)
    end
end

function onUpdatePost(elapsed)
    if not ligado then return end
    if getSongPosition() >= 0 and entrada < 1 then entrada = math.min(1, entrada + elapsed / 0.5) end
    tempoNota = tempoNota + elapsed
    tempoBatida = tempoBatida + elapsed
    arrumar()
end
