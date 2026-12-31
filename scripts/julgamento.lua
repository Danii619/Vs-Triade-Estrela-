-- Classificacao das notas numa maquina de poker torta, no canto direito (images/julgamento/).
-- Cada letra gira na janelinha dela e para, da esquerda pra direita. O combo gira em cima.
local PASTA = 'julgamento/'
local ORDEM = {sick = 0, good = 1, bad = 2, shit = 3, miss = 4}

-- os desenhos sao 1.5x maiores que na tela
local LETRAS_X, LETRAS_Y, LETRAS_W, LETRAS_H = 14, 34, 423, 213
local NUM = {{34.667, 19.333}, {62.667, 16}, {94, 11.333}}
local NUM_W, NUM_H = 49, 72

-- placar inclinado embaixo da maquina: 7 numeros de score, 3 de erros e 3 da porcentagem
-- quadros de cada numero: 0 a 9, e o 10 e o zero apagado da frente
local PLACA_H = 238
local PLACAR = {{116.00, 159.33}, {138.67, 161.33}, {161.33, 163.33}, {185.33, 166.00}, {210.00, 168.00}, {236.00, 170.67}, {262.67, 172.67}, {86.00, 184.67}, {107.33, 187.33}, {128.67, 189.33}, {185.33, 195.33}, {210.67, 198.00}, {236.67, 200.67}}
local PLACAR_W, PLACAR_H = 39, 45
local mostrado = {}

-- musica em que o placar tampa alguem: ele encolhe pro canto
local TAMANHO = {['back-seat'] = 0.68}
local ESC = 1

-- quadros de cada palavra: 0 vazia, 1 a 10 girando, 11 parada, 12 parada e branca
local QUADROS, PARADA, BRANCA = 13, 11, 12
local GIRO_FPS = 40                    -- velocidade dos rolos
local NUM_FPS = 28
local FICA = 0.9                       -- segundos ate a palavra girar pra fora

local ligado = false
local painelX, painelY = 0, 0
local entrada = 0
local tempoNota = 99
local palavra = -1                     -- qual ta na maquina (-1 = nenhuma)
local quadro = 0
local estado = 'vazia'                 -- vazia, gira, parada, sai
local clarao = 0
local digito = {0, 0, 0}
local giroNum = {3, 3, 3}
local ouro = 0                         -- 0 = cinza, 1 = dourado (Star Power)

-- folha de quadros sem animacao: o script escolhe o quadro direto em animation.frameIndex.
-- (o addAnimation desta engine nao funciona com folha de quadros, so com xml)
local function folha1(tag, img, w, h)
    makeLuaSprite(tag, nil, 0, 0)
    loadGraphic(tag, PASTA .. img, w, h)
    setGraphicSize(tag, w / 1.5 * ESC, h / 1.5 * ESC)
    updateHitbox(tag)
    setObjectCamera(tag, 'hud')
    addLuaSprite(tag, false)           -- atras das notas
end

-- cada folha tem uma copia dourada por cima, que aparece no Star Power
local function folha(tag, img, w, h)
    folha1(tag, img, w, h)
    folha1(tag .. 'Ouro', img .. '_ouro', w, h)
    setProperty(tag .. 'Ouro.alpha', 0)
end

local function mostrar(tag, n)
    setProperty(tag .. '.animation.frameIndex', n)
    setProperty(tag .. 'Ouro.animation.frameIndex', n)
end

local function mostrarLetras(f)
    mostrar('julgaLetras', math.max(0, palavra) * QUADROS + f)
end

local function posicionar()
    local e = 1 - entrada              -- entra deslizando pela direita
    local x = painelX + 320 * e * e * e
    for _, s in ipairs({'', 'Ouro'}) do
        setProperty('julgaPlaca' .. s .. '.x', x)
        setProperty('julgaLetras' .. s .. '.x', x + LETRAS_X)
        for i = 1, 3 do setProperty('julgaNum' .. i .. s .. '.x', x + NUM[i][1]) end
        for i = 1, #PLACAR do setProperty('julgaPlacar' .. i .. s .. '.x', x + PLACAR[i][1]) end
    end
end

-- escreve um numero nas casas 'de' ate 'ate' do placar, com os zeros da frente apagados
local function escrever(de, ate, n)
    n = math.max(0, math.floor(n))
    for i = ate, de, -1 do
        local d = n % 10
        if n == 0 and i < ate then d = 10 end
        n = math.floor(n / 10)
        if mostrado[i] ~= d then
            mostrado[i] = d
            mostrar('julgaPlacar' .. i, (i - 1) * 11 + d)
        end
    end
end

local function atualizarPlacar()
    escrever(1, 7, math.min(getProperty('songScore'), 9999999))
    escrever(8, 10, math.min(getProperty('songMisses'), 999))
    escrever(11, 13, getProperty('ratingPercent') * 100 + 0.0001)
end

function onCreatePost()
    if getPropertyFromClass('backend.ClientPrefs', 'data.hideHud') then return end
    ligado = true

    -- desliga as classificacoes padrao da engine
    setProperty('showRating', false)
    setProperty('showCombo', false)
    setProperty('showComboNum', false)

    ESC = TAMANHO[songPath] or 1
    PLACA_H, LETRAS_X, LETRAS_Y = PLACA_H * ESC, LETRAS_X * ESC, LETRAS_Y * ESC
    for _, lista in ipairs({NUM, PLACAR}) do
        for _, q in ipairs(lista) do q[1], q[2] = q[1] * ESC, q[2] * ESC end
    end

    painelX = screenWidth - 296 * ESC
    painelY = downscroll and 8 or screenHeight - PLACA_H + 4

    makeLuaSprite('julgaPlaca', PASTA .. 'placa', 0, painelY)
    setGraphicSize('julgaPlaca', 296 * ESC, PLACA_H)
    updateHitbox('julgaPlaca')
    setObjectCamera('julgaPlaca', 'hud')
    addLuaSprite('julgaPlaca', false)
    makeLuaSprite('julgaPlacaOuro', PASTA .. 'placa_ouro', 0, painelY)
    setGraphicSize('julgaPlacaOuro', 296 * ESC, PLACA_H)
    updateHitbox('julgaPlacaOuro')
    setObjectCamera('julgaPlacaOuro', 'hud')
    addLuaSprite('julgaPlacaOuro', false)
    setProperty('julgaPlacaOuro.alpha', 0)

    folha('julgaLetras', 'letras', LETRAS_W, LETRAS_H)
    setProperty('julgaLetras.y', painelY + LETRAS_Y)
    setProperty('julgaLetrasOuro.y', painelY + LETRAS_Y)
    mostrarLetras(0)

    for i = 1, 3 do
        folha('julgaNum' .. i, 'numeros', NUM_W, NUM_H)
        setProperty('julgaNum' .. i .. '.y', painelY + NUM[i][2])
        setProperty('julgaNum' .. i .. 'Ouro.y', painelY + NUM[i][2])
        mostrar('julgaNum' .. i, (i - 1) * 40 + 3)
    end
    for i = 1, #PLACAR do
        folha('julgaPlacar' .. i, 'placar', PLACAR_W, PLACAR_H)
        setProperty('julgaPlacar' .. i .. '.y', painelY + PLACAR[i][2])
        setProperty('julgaPlacar' .. i .. 'Ouro.y', painelY + PLACAR[i][2])
    end
    atualizarPlacar()
    setProperty('scoreTxt.visible', false)      -- o texto antigo embaixo da barra
    posicionar()
end

local function girarCombo(n)
    n = math.max(0, math.min(n, 999))
    local d = {math.floor(n / 100), math.floor(n / 10) % 10, n % 10}
    for i = 1, 3 do
        if d[i] ~= digito[i] then
            digito[i] = d[i]
            giroNum[i] = 0
        end
    end
end

local function julgar(nome, combo)
    local q = ORDEM[nome]
    if not ligado or not q then return end
    tempoNota = 0
    girarCombo(combo)

    if q == palavra and (estado == 'gira' or estado == 'parada') then
        -- mesma palavra de novo: se ja parou, so acende
        if estado == 'parada' then clarao = 0.07 end
        return
    end
    palavra = q
    quadro = 1
    estado = 'gira'
    clarao = 0
end

function goodNoteHit(id, direcao, tipo, segurada)
    if segurada then return end
    julgar(getPropertyFromGroup('notes', id, 'rating'), getProperty('combo'))
end

function noteMiss(id, direcao, tipo, segurada)
    if not segurada then julgar('miss', 0) end
end

function onUpdatePost(elapsed)
    if not ligado then return end

    if getSongPosition() >= 0 and entrada < 1 then
        entrada = math.min(1, entrada + elapsed / 0.45)
        posicionar()
    end

    tempoNota = tempoNota + elapsed
    atualizarPlacar()

    -- doura quando o Star Power liga e volta pro cinza quando acaba
    local alvo = getVar('starPowerLigado') == 1 and 1 or 0
    if ouro ~= alvo then
        local passo = elapsed / 0.3
        ouro = alvo > ouro and math.min(alvo, ouro + passo) or math.max(alvo, ouro - passo)
        setProperty('julgaPlacaOuro.alpha', ouro)
        setProperty('julgaLetrasOuro.alpha', ouro)
        for i = 1, 3 do setProperty('julgaNum' .. i .. 'Ouro.alpha', ouro) end
        for i = 1, #PLACAR do setProperty('julgaPlacar' .. i .. 'Ouro.alpha', ouro) end
    end

    if estado == 'gira' then
        quadro = quadro + GIRO_FPS * elapsed
        if quadro >= PARADA then
            quadro = PARADA
            estado = 'parada'
        end
        mostrarLetras(math.floor(quadro))
    elseif estado == 'parada' then
        clarao = clarao - elapsed
        mostrarLetras(clarao > 0 and BRANCA or PARADA)
        if tempoNota > FICA then
            estado = 'sai'
            quadro = 3.9
        end
    elseif estado == 'sai' then
        quadro = math.max(0, quadro - GIRO_FPS * 0.6 * elapsed)
        mostrarLetras(math.floor(quadro))
        if quadro < 1 then
            estado = 'vazia'
            mostrarLetras(0)
        end
    end

    for i = 1, 3 do
        if giroNum[i] < 3 then
            giroNum[i] = math.min(3, giroNum[i] + NUM_FPS * elapsed)
            mostrar('julgaNum' .. i, (i - 1) * 40 + digito[i] * 4 + math.floor(giroNum[i]))
        end
    end
end
