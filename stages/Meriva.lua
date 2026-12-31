-- Dentro da Meriva, vista pelo para-brisa (Back Seat). A paisagem passa no vidro de tras.
-- Desenhos em images/Meriva/, todos na tela de 1920x1080. Pra trocar, e so mudar o PNG e manter o nome.
local P = 'Meriva/'
local tempo = 0
local atan2 = math.atan2 or math.atan

-- horizonte da estrada: ponto de fuga (x, y) e distancia da lente
local HX, HY, LENTE = 955.53, 348.28, 773.95
local OLHO = 1.3                -- altura da camera, em metros
local VELOCIDADE = 17           -- metros por segundo
local VOLTA = 280               -- a paisagem se repete a cada tantos metros
local LONGE = 150               -- depois disso nem desenha

-- desenho = largura, altura do PNG, e quantos pixels vale a altura em metros da lista de baixo
local DESENHO = {
    arvore1 = {566, 793, 760},
    arvore2 = {487, 820, 760},
    arvore3 = {620, 779, 760},
    poste = {214, 772, 760},
    placa1 = {276, 705, 560},
    placa2 = {276, 705, 560},
}
-- distancia inicial, lado (metros; negativo = esquerda da tela), desenho, altura em metros. Do mais longe pro mais perto
local COISAS = {
    {276.23, -26.35, 'arvore2', 4.21},
    {267.4, 10.69, 'arvore2', 3.9},
    {266.06, -18.59, 'arvore3', 6.13},
    {265.36, 10.04, 'arvore3', 4.24},
    {256.71, 10.69, 'arvore3', 4.9},
    {253.36, -21.84, 'arvore2', 5.33},
    {245, -7.6, 'poste', 7.5},
    {244.81, 12.12, 'arvore2', 4.33},
    {240.37, 17.8, 'arvore3', 5.17},
    {236.73, 28.07, 'arvore1', 4.63},
    {235.32, 28.09, 'arvore3', 4.6},
    {231.52, -28.9, 'arvore3', 5.43},
    {230, 8.8, 'placa2', 2.7},
    {225.7, 24.54, 'arvore3', 4.26},
    {224.23, 18.73, 'arvore1', 5.76},
    {223.4, 17.36, 'arvore2', 4.74},
    {214.08, 16.14, 'arvore2', 4.62},
    {212.28, 29.55, 'arvore3', 6.1},
    {210, -7.6, 'poste', 7.5},
    {207.3, 26.41, 'arvore1', 4.07},
    {202.94, -29.86, 'arvore3', 3.68},
    {197.79, 23.34, 'arvore1', 4.7},
    {190.51, 25.32, 'arvore2', 4.95},
    {185.49, 26.37, 'arvore1', 6.15},
    {184.04, 12.27, 'arvore1', 5.19},
    {177.6, -13, 'arvore2', 6.46},
    {175, -7.6, 'poste', 7.5},
    {168.64, 11.58, 'arvore2', 6.06},
    {162.37, 10.44, 'arvore2', 3.87},
    {161.82, 14.98, 'arvore3', 4.72},
    {160, 8.8, 'placa1', 2.7},
    {149.69, 29.02, 'arvore3', 5.6},
    {149.13, 22.37, 'arvore1', 5.38},
    {148.91, -27.33, 'arvore3', 5.85},
    {140, -7.6, 'poste', 7.5},
    {137.98, -29.78, 'arvore2', 5.89},
    {135.79, -14.52, 'arvore2', 3.61},
    {134.51, 10.8, 'arvore2', 3.9},
    {133.85, -18.11, 'arvore1', 5.44},
    {132.75, -10.27, 'arvore3', 5.63},
    {125.67, -11.48, 'arvore2', 4.81},
    {121.42, -14.05, 'arvore1', 5.2},
    {117.32, -10.28, 'arvore2', 5.75},
    {105, -7.6, 'poste', 7.5},
    {104.27, -20.85, 'arvore2', 5.4},
    {101.24, -25.68, 'arvore1', 5.63},
    {97.16, 16.46, 'arvore2', 5.37},
    {90.67, -17.29, 'arvore3', 3.74},
    {90, 8.8, 'placa2', 2.7},
    {86.37, -11.16, 'arvore1', 5.26},
    {77.79, -26.2, 'arvore2', 6.11},
    {72.57, 18.39, 'arvore2', 6.32},
    {70, -7.6, 'poste', 7.5},
    {59.58, -25.04, 'arvore3', 4.55},
    {57.46, 12.08, 'arvore1', 5.18},
    {55.08, -19.14, 'arvore3', 6.46},
    {45.44, 21.62, 'arvore3', 3.9},
    {42.56, 17.86, 'arvore1', 6.39},
    {42.35, -28.93, 'arvore1', 5.38},
    {42.26, -12.18, 'arvore1', 5.51},
    {35, -7.6, 'poste', 7.5},
    {26.36, -28.1, 'arvore1', 4.22},
    {23.74, -28.11, 'arvore1', 5.87},
    {22.92, 20.03, 'arvore3', 6.14},
    {20, 8.8, 'placa1', 2.7},
    {16.51, 11.72, 'arvore2', 4.32},
    {3.99, -20.06, 'arvore2', 6.31},
    {0, -7.6, 'poste', 7.5},
}
local FAIXAS = 14               -- riscos amarelos da pista
local POSTE_X, FIO_Y, BRACO = -7.6, 7, 0.85
local FIOS = 5

-- sprites da Jade e do Kin (o Joao e o dad, o Danii e o boyfriend)
local JADE = {x = -25.72, y = 309.4, tam = 1.1107}
local BRAVA = {x = -92.22, y = 319.89, tam = 1.1107}
local KIN = {x = 978.09, y = 370.03, tam = 1.1107}
local BANCO = {{'jadeCarro', 'characters/JadeCarro', JADE}, {'kinCarro', 'characters/KinCarro', KIN}}
local LADOS = {'LEFT', 'DOWN', 'UP', 'RIGHT'}

local postes = {}
local volante = 0               -- angulo do volante
local virada, viradaResta = 0, 0

local function poe(tag, img, x, y, sx, sy)
    makeLuaSprite(tag, P .. img, x, y)
    if sx then
        scaleObject(tag, sx, sy or sx)
    end
    addLuaSprite(tag, false)
end

-- estica um quadrado de 64x64 entre dois pontos da tela
local function risco(tag, x0, y0, x1, y1, grossura)
    local dx, dy = x1 - x0, y1 - y0
    setProperty(tag .. '.x', (x0 + x1) / 2 - 32)
    setProperty(tag .. '.y', (y0 + y1) / 2 - 32)
    setProperty(tag .. '.scale.x', math.sqrt(dx * dx + dy * dy) / 64)
    setProperty(tag .. '.scale.y', grossura / 64)
    setProperty(tag .. '.angle', math.deg(atan2(dy, dx)))
end

function onCreate()
    poe('mCeu', 'ceu', -400, -300, 350, 150)
    updateHitbox('mCeu')
    poe('mNuvem1', 'nuvem', 0, 0)
    poe('mNuvem2', 'nuvem', 0, 0)
    poe('mNuvem3', 'nuvem', 0, 0)
    poe('mMorros', 'morros', -101.21, 241.12)
    poe('mChao', 'chao', -250.05, 343.81)
    poe('mEstrada', 'estrada', -250.05, 343.81)
    for i = 1, FAIXAS do poe('mFaixa' .. i, 'faixa', 0, 0) end
    for i, c in ipairs(COISAS) do
        -- celular fraco: metade das arvores
        c.usa = not lowQuality or c[3] == 'poste' or i % 2 == 0
        c.z = c[1] % VOLTA
        if c[3] == 'poste' then postes[#postes + 1] = c end
        if c.usa then poe('mCoisa' .. i, c[3], 0, 0) end
    end
    for i = 1, FIOS * 2 do poe('mFio' .. i, 'fio', 0, 0) end
    poe('carroFundo', 'fundo', 0, 0)
end

local function animacoes(tag, q)
    addAnimationByPrefix(tag, 'idle', 'idle', 12, false)
    addAnimationByPrefix(tag, 'star', 'star', 12, false)
    for _, l in ipairs(LADOS) do addAnimationByPrefix(tag, 'sing' .. l, 'sing' .. l, 12, false) end
end

function onCreatePost()
    -- ordem, de tras pra frente: fundo, Joao, Kin, bancos da frente, Jade, Danii, painel, volante, retrovisor
    makeAnimatedLuaSprite('kinCarro', 'characters/KinCarro', KIN.x, KIN.y)
    animacoes('kinCarro')
    scaleObject('kinCarro', KIN.tam, KIN.tam)
    addLuaSprite('kinCarro', false)
    poe('carroBancos', 'bancos', 0, 0)
    makeAnimatedLuaSprite('jadeCarro', 'characters/JadeCarro', JADE.x, JADE.y)
    animacoes('jadeCarro')
    scaleObject('jadeCarro', JADE.tam, JADE.tam)
    addLuaSprite('jadeCarro', false)
    makeAnimatedLuaSprite('jadeBrava', 'characters/JadeBrava', BRAVA.x, BRAVA.y)
    for i = 0, 2 do addAnimationByPrefix('jadeBrava', 'brava' .. i, 'brava' .. i, 9, true) end
    scaleObject('jadeBrava', BRAVA.tam, BRAVA.tam)
    setProperty('jadeBrava.visible', false)
    addLuaSprite('jadeBrava', false)
    poe('carroPainel', 'painel', 0, 0)
    poe('carroVolante', 'volante', 1285.95, 762.05)
    poe('carroRetrovisor', 'retrovisor', 816.86, -1.09)
    setProperty('carroRetrovisor.origin.x', 138.67)
    setProperty('carroRetrovisor.origin.y', 33.84)
    poe('carroGota', 'gota', 0, 0)
    setProperty('carroGota.visible', false)
    -- cada um vai pro fim da fila, na ordem certa; o que e do Star Power continua por cima
    local frente = {'dadGroup', 'kinCarro', 'carroBancos', 'jadeCarro', 'jadeBrava', 'boyfriendGroup', 'carroPainel', 'carroVolante', 'carroRetrovisor', 'carroGota'}
    local fim = 0
    for _, tag in ipairs(frente) do fim = math.max(fim, getObjectOrder(tag)) end
    for _, tag in ipairs(frente) do setObjectOrder(tag, fim) end
    playAnim('kinCarro', 'idle', true)
    playAnim('jadeCarro', 'idle', true)
    setProperty('gfGroup.visible', false)
    setProperty('dad.danceEveryNumBeats', 1)
    setProperty('boyfriend.danceEveryNumBeats', 1)
    -- a camera nao passa da borda do desenho
    setProperty('camGame.minScrollX', 0)
    setProperty('camGame.maxScrollX', 1920)
    setProperty('camGame.minScrollY', 0)
    setProperty('camGame.maxScrollY', 1080)
end

local function paisagem(elapsed)
    local fora = getVar('merivaGuinada') or 0          -- quantos metros o carro saiu da pista
    local treme = 2.4 * math.sin(tempo * 7.1) + 1.6 * math.sin(tempo * 11.7)
    local desvio = -fora * 39                           -- o carro torto vira a vista toda
    local hx, hy = HX + desvio, HY + treme
    local function tela(x, z, alt)
        return hx + LENTE * (x - fora) / z, hy + LENTE * (OLHO - alt) / z
    end
    local NUVEM = {{ 360.19, 163.58, .386 }, { 1029.95, 116.49, .278 }, { 1506.23, 198.33, .348 }}
    for i, q in ipairs(NUVEM) do
        setProperty('mNuvem' .. i .. '.scale.x', q[3])
        setProperty('mNuvem' .. i .. '.scale.y', q[3])
        setProperty('mNuvem' .. i .. '.x', q[1] + desvio - tempo * .75 - 311)
        setProperty('mNuvem' .. i .. '.y', q[2] + treme - 108)
    end
    setProperty('mMorros.x', -101.21 + desvio)
    setProperty('mMorros.y', 241.12 + treme)
    setProperty('mChao.x', -250.05 + desvio)
    setProperty('mChao.y', 343.81 + treme)
    setProperty('mEstrada.x', -250.05 + desvio - fora * 90)
    setProperty('mEstrada.y', 343.81 + treme)

    local anda = (tempo * VELOCIDADE) % 9
    for i = 1, FAIXAS do
        local z = 2.4 + anda + (i - 2) * 9
        local tag = 'mFaixa' .. i
        local ve = z + 4 > 2.6
        setProperty(tag .. '.visible', ve)
        if ve then
            local perto = math.max(z, 2.4)
            local x0, y0 = tela(1.82, perto, 0)
            local x1, y1 = tela(1.82, z + 4, 0)
            risco(tag, x0, y0, x1, y1, math.max(1.2, LENTE * .25 / ((perto + z + 4) / 2)))
        end
    end

    for i, c in ipairs(COISAS) do
        local z = c.z + VELOCIDADE * elapsed
        if z >= VOLTA then                              -- sumiu no horizonte: volta colado na gente
            z = z - VOLTA
            if c.usa then setObjectOrder('mCoisa' .. i, getObjectOrder('mFio1') - 1) end
        end
        c.z = z
        if c.usa then
            local tag = 'mCoisa' .. i
            local dist = z + 3
            local ve = dist < LONGE
            if ve ~= c.ve then setProperty(tag .. '.visible', ve) c.ve = ve end
            if ve then
                local q = DESENHO[c[3]]
                local x, y = tela(c[2], dist, 0)
                local e = c[4] * LENTE / dist / q[3]
                setProperty(tag .. '.scale.x', e)
                setProperty(tag .. '.scale.y', e)
                setProperty(tag .. '.x', x - q[1] / 2)
                setProperty(tag .. '.y', y - q[2] * e / 2 - q[2] / 2)
            end
        end
    end

    -- fios de um poste pro outro
    table.sort(postes, function(a, b) return a.z < b.z end)
    for i = 1, FIOS do
        local a, b = postes[i], postes[i + 1]
        for l = 0, 1 do
            local tag = 'mFio' .. (i * 2 - l)
            local x = POSTE_X + (l == 0 and -BRACO or BRACO)
            local x0, y0 = tela(x, a.z + 3, FIO_Y)
            local x1, y1 = tela(x, b.z + 3, FIO_Y)
            risco(tag, x0, y0, x1, y1, math.max(1.2, math.min(4.5, LENTE * .05 / (a.z + 3))))
        end
    end
end

function goodNoteHit(id, lado, tipo, segurada)
    virada, viradaResta = lado == 0 and -7 or lado == 3 and 7 or 0, 0.3
end

function onUpdate(elapsed)
    tempo = tempo + elapsed
    paisagem(elapsed)

    -- volante: vira com as notas da esquerda e da direita
    viradaResta = viradaResta - elapsed
    local alvo = viradaResta > 0 and virada or 2.2 * math.sin(tempo * 1.3)
    volante = volante + (alvo - volante) * (1 - math.exp(-elapsed * 9))
    setProperty('carroVolante.angle', getVar('merivaVolante') or volante)

    local b = getSongPosition() / crochet
    setProperty('carroRetrovisor.angle', 2 * math.sin(math.pi * b) * math.exp(-(b % 1) * 1.2))
end
