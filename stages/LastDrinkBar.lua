-- Corredor das barraquinhas no por do sol (Last Drink)
local P = 'LastDrinkBar/'
local LUZ = 'FFEDD6'        -- luz do sol nos personagens
local tempo = 0
-- nome, x, y, velocidade, ate onde anda (as que encostam na viga so entram pra tras dela)
local NUVENS = {
    {'nuvem1', 480, 60, -.35, 18},
    {'nuvem2', 955, 85, -1.4, 400},
    {'nuvem4', 800, 300, .6, 90},
    {'nuvem3', 1210, 65, .35, 18},
}

-- nome, folha, x, y, tamanho, animacao
local LUGARES = {
    {'kinMesa', 'characters/NewKin', 206, 246, 0.56, 'idle'}
}

-- Jade: fica na frente da mesa (a mao dela passa da beirada) e atras do Danii.
-- animacao do Danii, 11 fps; o quadro 0 e o copo batendo na mesa.
-- 'idle' normal; 'star' durante o Star Power inteiro (mao no rosto)
local JADE = {x = 1133, y = 191, tam = 0.4522, fps = 11}

-- nome, x, y, ponto onde prende (x, y)
local BANDEIRAS = {
    {'band01', 148, 1, 16, 2},
    {'band02', 199, 24, 14, 2},
    {'band03', 237, 49, 14, 2},
    {'band04', 281, 80, 14, 2},
    {'band05', 317, 103, 13, 2},
    {'band06', 357, 134, 11, 2},
    {'band07', 388, 153, 15, 2},
    {'band08', 430, 183, 13, 2},
    {'band09', 468, 211, 10, 2},
    {'band10', 506, 233, 9, 2},
    {'band11', 530, 253, 12, 2},
    {'band12', 565, 277, 10, 2},
    {'band13', 594, 294, 10, 2},
    {'band14', 622, 312, 7, 2},
    {'band15', 642, 328, 5, 2},
    {'band16', 661, 339, 5, 2},
    {'band17', 679, 353, 6, 2},
    {'band18', 700, 367, 5, 2},
    {'band19', 719, 379, 5, 2},
    {'band20', 735, 388, 3, 2},
    {'band21', 764, 410, 3, 2},
    {'band22', 1149, 410, 4, 2},
    {'band23', 1190, 379, 5, 2},
    {'band24', 1210, 367, 5, 2},
    {'band25', 1230, 356, 4, 2},
    {'band26', 1247, 338, 6, 2},
    {'band27', 1267, 327, 6, 2},
    {'band28', 1286, 315, 5, 2},
    {'band29', 1304, 293, 11, 2},
    {'band30', 1334, 276, 11, 2},
    {'band31', 1366, 255, 11, 2},
    {'band32', 1394, 233, 10, 2},
    {'band33', 1429, 210, 12, 2},
    {'band34', 1465, 183, 12, 2},
    {'band35', 1501, 153, 15, 2},
    {'band36', 1543, 133, 10, 2},
    {'band37', 1577, 105, 12, 2},
    {'band38', 1610, 80, 14, 2},
    {'band39', 1654, 47, 15, 2},
    {'band40', 1693, 24, 14, 2},
    {'band41', 1739, 6, 15, 2},
}
-- cor, posicao no chao (0..1), y, tamanho, pressa, fase
local CONFETES = {
    {1, 0.151, 636, 0.65, 1.19, 0.45},
    {2, 0.366, 666, 0.81, 0.65, 3.19},
    {3, 0.434, 586, 0.4, 0.66, 0.57},
    {4, 0.827, 651, 0.73, 0.71, 1.4},
    {1, 0.948, 678, 0.87, 1.12, 2.49},
    {2, 0.047, 722, 1.09, 1.37, 1.82},
    {3, 0.118, 607, 0.51, 0.88, 5.13},
    {4, 0.582, 613, 0.54, 1.18, 2.34},
    {1, 0.063, 668, 0.81, 0.65, 1.29},
    {2, 0.428, 685, 0.9, 0.88, 3.68},
    {3, 0.3, 655, 0.75, 1.31, 4.39},
    {4, 0.574, 624, 0.59, 1.07, 5.5},
    {1, 0.288, 692, 0.93, 1.48, 0.74},
    {2, 0.757, 650, 0.72, 0.74, 3.07},
    {3, 0.668, 586, 0.41, 1.29, 3.6},
    {4, 0.314, 710, 1.02, 1.23, 3.73},
    {1, 0.456, 672, 0.83, 1.36, 5.93},
    {2, 0.664, 658, 0.76, 0.65, 4.41},
    {3, 0.993, 681, 0.88, 1.34, 1.79},
    {4, 0.669, 645, 0.7, 0.62, 2.9},
    {1, 0.117, 611, 0.53, 0.65, 4.82},
    {2, 0.248, 604, 0.5, 0.95, 5.47},
    {3, 0.449, 595, 0.45, 1.09, 5.55},
    {4, 0.864, 703, 0.99, 0.85, 2.61},
    {1, 0.884, 641, 0.68, 1.46, 0.95},
    {2, 0.232, 612, 0.54, 0.81, 3.05},
    {3, 0.263, 673, 0.84, 0.6, 2.63},
    {4, 0.566, 643, 0.69, 1.46, 4.34},
    {1, 0.618, 663, 0.79, 1.21, 0.34},
    {2, 0.78, 713, 1.04, 1.39, 5.01},
    {3, 0.399, 646, 0.7, 0.69, 3.98},
    {4, 0.067, 591, 0.43, 0.79, 1.02},
    {1, 0.053, 638, 0.67, 0.6, 0.95},
    {2, 0.364, 599, 0.47, 0.62, 5.49},
}

-- cenario vivo: vento, lampadas, confete e a mesa tremendo na batida
local VENTO_A_CADA = 9          -- segundos entre as rajadas
local ACENDE = 136              -- batida do ultimo refrao: as lampadas acendem do fundo pra frente
local andado = 0                -- quanto o vento ja empurrou o confete
local tremeu = -9               -- hora da ultima batida

local function rajada(t)
    if t < 0 then return 0 end
    return math.max(0, math.sin(t * 2 * math.pi / VENTO_A_CADA)) ^ 6
end

local function cenarioVivo(elapsed)
    for i, f in ipairs(BANDEIRAS) do
        local g = rajada(tempo - math.abs(f[2] - 40) / 1400)      -- a rajada corre pelo corredor
        local a = 4 * math.sin(tempo * 2.6 + i * 1.7) + g * (10 + 9 * math.sin(tempo * 11 + i))
        setProperty(f[1] .. '.angle', a)
    end
    local g = rajada(tempo - .7)
    setProperty('balaoVerde.angle', 2.2 * math.sin(tempo * 1.4 + 1) + 4 * g)
    andado = andado + elapsed * (4 + 190 * rajada(tempo))
    for i, c in ipairs(CONFETES) do
        local y = c[3]
        local meia = 55 + (y - 565) * 2.9                          -- largura do chao nessa altura
        local u = (c[2] + andado * c[5] / 900) % 1
        local voa = rajada(tempo) * math.abs(math.sin(tempo * 7 + c[6])) * 22 * c[4]
        setProperty('confete' .. i .. '.x', 960 - meia + u * meia * 2)
        setProperty('confete' .. i .. '.y', y - voa)
        setProperty('confete' .. i .. '.angle', math.deg(c[6]) + andado * c[5] * 1.5)
    end
    local k = math.max(0, 1 - (tempo - tremeu) / 0.14)
    setProperty('mesa.y', 742 - 4 * k)
end

local function poe(tag, x, y)
    makeLuaSprite(tag, P .. tag, x, y)
    addLuaSprite(tag, false)
end

function onCreate()
    poe('ceu', 0, 0)
    for i = 1, #NUVENS do poe(NUVENS[i][1], NUVENS[i][2], NUVENS[i][3]) end
    poe('corredor', 0, 0)
    for i, c in ipairs(CONFETES) do
        local tag = 'confete' .. i
        makeLuaSprite(tag, P .. 'confete' .. c[1], -50, c[3])
        scaleObject(tag, c[4], c[4])
        addLuaSprite(tag, false)
    end
    poe('balaoVerde', 1081, 469)
    setProperty('balaoVerde.origin.x', 19)
    setProperty('balaoVerde.origin.y', 112)
    for _, f in ipairs(BANDEIRAS) do
        poe(f[1], f[2], f[3])
        setProperty(f[1] .. '.origin.x', f[4])
        setProperty(f[1] .. '.origin.y', f[5])
    end
    for i = 1, 4 do
        poe('varal' .. i, 0, 0)
        poe('luz' .. i, 0, 0)
        setProperty('luz' .. i .. '.alpha', 0)
    end
    poe('balao', 0, 0)
    setProperty('balao.origin.x', 178)      -- balanca presa na ponta do barbante
    setProperty('balao.origin.y', 770)
    -- Kin provisorio, so pra guardar o lugar dele na mesa
    for _, q in ipairs(LUGARES) do
        makeAnimatedLuaSprite(q[1], q[2], q[3], q[4])
        addAnimationByPrefix(q[1], 'idle', q[6], 12, false)
        scaleObject(q[1], q[5], q[5])
        setProperty(q[1] .. '.color', getColorFromHex(LUZ))
        addLuaSprite(q[1], false)
    end
end

function onCreatePost()
    for _, c in ipairs({'boyfriend', 'dad'}) do
        local nome = c == 'dad' and dadName or boyfriendName
        if nome ~= 'DaniiBar' and nome ~= 'JoaoBar' then      -- os do bar ja vem no tamanho certo
            setProperty(c .. '.scale.x', 0.54)
            setProperty(c .. '.scale.y', 0.54)
        end
        setProperty(c .. '.color', getColorFromHex(LUZ))
    end
    -- a mesa ocupa a tela de ponta a ponta: na frente de todo mundo, mas o copo do Danii apoia nela
    makeLuaSprite('mesa', P .. 'mesa', 0, 742)
    setGraphicSize('mesa', 1920, 346)
    updateHitbox('mesa')
    addLuaSprite('mesa', false)
    local doBar = dadName == 'JoaoBar'
    -- o -1 e porque tirar o sprite da lista puxa os personagens uma casa pra tras
    local grupo = doBar and 'dadGroup' or 'boyfriendGroup'
    setObjectOrder('mesa', getObjectOrder(grupo) - 1)   -- os copos apoiam em cima dela
    makeAnimatedLuaSprite('jadeMesa', 'characters/JadeBar', JADE.x, JADE.y)
    addAnimationByPrefix('jadeMesa', 'idle', 'idle', JADE.fps, false)
    addAnimationByPrefix('jadeMesa', 'star', 'star', JADE.fps, false)
    scaleObject('jadeMesa', JADE.tam, JADE.tam)
    setProperty('jadeMesa.color', getColorFromHex(LUZ))
    addLuaSprite('jadeMesa', false)
    setObjectOrder('jadeMesa', getObjectOrder(grupo) - 1)
    playAnim('jadeMesa', 'idle', true)
    if doBar then setProperty('dad.danceEveryNumBeats', 1) end
    if boyfriendName == 'DaniiBar' then setProperty('boyfriend.danceEveryNumBeats', 1) end   -- bate o copo em toda batida
    setProperty('gfGroup.visible', false)
    -- a camera nao passa da borda do desenho
    setProperty('camGame.minScrollX', 0)
    setProperty('camGame.maxScrollX', 1920)
    setProperty('camGame.minScrollY', 0)
    setProperty('camGame.maxScrollY', 1080)
end

function onUpdate(elapsed)
    tempo = tempo + elapsed
    setProperty('balao.angle', math.sin(tempo * 1.1) * 1.1)
    for i = 1, #NUVENS do
        local n = NUVENS[i]
        local anda = math.min(tempo * math.abs(n[4]), n[5])
        setProperty(n[1] .. '.x', n[2] + (n[4] < 0 and -anda or anda))
    end
    cenarioVivo(elapsed)
end

local jadeStar = false

local function jadeDanca()
    playAnim('jadeMesa', jadeStar and 'star' or 'idle', true)
end

-- ligou ou desligou no meio da batida: troca na hora, ja no quadro parado (3), e segue na proxima
local function jadeOlhaStar()
    local star = getVar('starPowerLigado') == 1
    if star == jadeStar then return end
    jadeStar = star
    playAnim('jadeMesa', star and 'star' or 'idle', true, false, 3)
end

-- o Star Power afasta a camera; aqui ela para antes de aparecer a beirada
local ZOOM_MIN = .74
function onUpdatePost(elapsed)
    jadeOlhaStar()
    if getProperty('camGame.zoom') < ZOOM_MIN then setProperty('camGame.zoom', ZOOM_MIN) end
end

-- na vez do Joao ela abre pro lado do Kin; na do Danii, pro lado da Jade
function onMoveCamera(quem)
    setProperty('camFollow.x', quem == 'boyfriend' and 1000 or 832)
    setProperty('camFollow.y', 548)
end

function onCountdownTick() jadeDanca() end

function onBeatHit()
    jadeDanca()
    tremeu = tempo
    for i = 1, 4 do
        if curBeat >= ACENDE + i - 1 then setProperty('luz' .. i .. '.alpha', 1) end
    end
    if curBeat % 2 == 0 then
        for _, q in ipairs(LUGARES) do playAnim(q[1], 'idle', true) end
    end
end
