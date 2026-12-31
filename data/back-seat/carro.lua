-- Back Seat: quem canta, camera, cor da barra e a bronca da Jade. O carro em si ta em stages/Meriva.lua

-- cada nota dos tres: {ms, seta (0 esquerda, 1 baixo, 2 cima, 3 direita), quanto segura em ms}
-- as notas deles no chart sao "No Animation": quem mexe os personagens e esta lista
local VOZES = {
    joao = {{7742, 0, 0}, {7863, 0, 0}, {8105, 0, 0}, {8226, 3, 0}, {8589, 2, 0}, {8710, 3, 0}, {9194, 1, 0}, {9315, 0, 0}, {9677, 1, 0}, {9798, 1, 0}, {10040, 1, 0}, {10161, 3, 0}, {10524, 2, 0}, {10645, 1, 0}, {11129, 0, 0}, {11250, 1, 0}, {11613, 0, 0}, {11734, 0, 0}, {11976, 0, 0}, {12097, 1, 0}, {12460, 0, 0}, {12581, 1, 0}, {12944, 2, 0}, {13065, 3, 0}, {13548, 3, 0}, {13669, 2, 0}, {13911, 2, 0}, {14032, 1, 0}, {14395, 0, 0}, {14516, 1, 0}, {42581, 2, 0}, {42823, 2, 0}, {42944, 1, 0}, {43065, 2, 0}, {43306, 3, 0}, {43548, 2, 0}, {44032, 1, 0}, {44274, 0, 0}, {44516, 1, 0}, {44758, 1, 0}, {44879, 0, 0}, {45000, 1, 0}, {45242, 2, 0}, {45484, 3, 0}, {45968, 2, 0}, {46210, 1, 0}, {46452, 2, 0}, {46694, 2, 0}, {46815, 1, 0}, {46935, 2, 0}, {47177, 3, 0}, {47419, 2, 0}, {47903, 1, 0}, {48145, 0, 0}, {48387, 0, 0}, {48629, 0, 0}, {48750, 1, 0}, {48871, 2, 0}, {49113, 0, 0}, {49355, 3, 365}, {58065, 1, 0}, {58185, 1, 0}, {58306, 2, 0}, {58427, 1, 0}, {58548, 3, 0}, {58669, 2, 0}, {61935, 0, 0}, {62056, 0, 0}, {62177, 1, 0}, {62298, 2, 0}, {62419, 3, 0}, {62540, 2, 0}, {78387, 0, 0}, {78508, 0, 0}, {78750, 1, 0}, {78871, 2, 0}, {79113, 3, 0}, {79355, 3, 0}, {79476, 3, 0}, {79718, 3, 0}, {79839, 2, 0}, {80202, 1, 0}, {80323, 2, 0}, {80685, 0, 0}, {80806, 1, 0}, {81290, 0, 0}, {81411, 0, 0}, {81653, 0, 0}, {81774, 3, 0}, {83226, 2, 0}, {83468, 2, 0}, {83589, 1, 0}, {83710, 2, 0}, {83952, 3, 0}, {84194, 2, 0}, {84677, 1, 0}, {84919, 0, 0}, {85161, 1, 0}, {85403, 1, 0}, {85524, 0, 0}, {85645, 1, 0}, {85887, 2, 0}, {86129, 3, 0}, {86613, 2, 0}, {86855, 1, 0}, {87097, 2, 0}, {87339, 2, 0}, {87460, 1, 0}, {87581, 2, 0}, {87823, 3, 0}, {88065, 2, 0}, {88548, 1, 0}, {88790, 0, 0}, {89032, 0, 0}, {89274, 0, 0}, {89395, 1, 0}, {89516, 2, 0}, {89758, 0, 0}, {90000, 3, 365}, {90968, 0, 0}, {91210, 0, 0}, {91331, 1, 0}, {91452, 0, 0}, {91694, 1, 0}, {91935, 3, 0}, {92419, 2, 0}, {92661, 1, 0}, {92903, 2, 0}, {93145, 2, 0}, {93266, 1, 0}, {93387, 2, 0}, {93629, 3, 0}, {93871, 2, 0}, {94355, 1, 0}, {94597, 0, 0}, {94839, 1, 0}, {95081, 0, 0}, {95202, 1, 0}, {95323, 2, 0}, {95565, 3, 0}, {95806, 2, 0}, {96048, 1, 0}, {96532, 0, 0}, {96774, 3, 592}, {97742, 1, 0}, {97984, 2, 0}, {98226, 3, 0}, {98710, 2, 0}, {98831, 2, 0}, {99073, 2, 0}, {99315, 1, 0}, {99435, 2, 0}, {100645, 1, 820}},
    jade = {{23226, 1, 0}, {23589, 0, 0}, {23710, 1, 0}, {24194, 2, 0}, {24435, 3, 0}, {24677, 2, 0}, {25161, 1, 0}, {25524, 2, 0}, {25645, 1, 0}, {26129, 0, 0}, {26492, 0, 0}, {26613, 1, 0}, {27097, 0, 0}, {27218, 1, 0}, {27339, 2, 0}, {27702, 2, 0}, {27823, 1, 0}, {28065, 2, 0}, {28548, 3, 0}, {29032, 1, 365}, {29516, 0, 0}, {30000, 1, 0}, {30121, 2, 0}, {30242, 1, 0}, {30363, 0, 0}, {38710, 1, 0}, {38831, 1, 0}, {38952, 2, 0}, {42581, 2, 0}, {42823, 2, 0}, {42944, 1, 0}, {43065, 2, 0}, {43306, 3, 0}, {43548, 2, 0}, {44032, 1, 0}, {44274, 0, 0}, {44516, 1, 0}, {44758, 1, 0}, {44879, 0, 0}, {45000, 1, 0}, {45242, 2, 0}, {45484, 3, 0}, {45968, 2, 0}, {46210, 1, 0}, {46452, 2, 0}, {46694, 2, 0}, {46815, 1, 0}, {46935, 2, 0}, {47177, 3, 0}, {47419, 2, 0}, {47903, 1, 0}, {48145, 0, 0}, {48387, 0, 0}, {48629, 0, 0}, {48750, 1, 0}, {48871, 2, 0}, {49113, 0, 0}, {49355, 3, 365}, {60000, 0, 0}, {60121, 0, 0}, {60242, 1, 0}, {60363, 0, 0}, {60484, 2, 0}, {60605, 1, 0}, {63871, 1, 0}, {63992, 0, 0}, {64113, 1, 0}, {64234, 2, 0}, {64355, 3, 0}, {83226, 2, 0}, {83468, 2, 0}, {83589, 1, 0}, {83710, 2, 0}, {83952, 3, 0}, {84194, 2, 0}, {84677, 1, 0}, {84919, 0, 0}, {85161, 1, 0}, {85403, 1, 0}, {85524, 0, 0}, {85645, 1, 0}, {85887, 2, 0}, {86129, 3, 0}, {86613, 2, 0}, {86855, 1, 0}, {87097, 2, 0}, {87339, 2, 0}, {87460, 1, 0}, {87581, 2, 0}, {87823, 3, 0}, {88065, 2, 0}, {88548, 1, 0}, {88790, 0, 0}, {89032, 0, 0}, {89274, 0, 0}, {89395, 1, 0}, {89516, 2, 0}, {89758, 0, 0}, {90000, 3, 365}, {90968, 0, 0}, {91210, 0, 0}, {91331, 1, 0}, {91452, 0, 0}, {91694, 1, 0}, {91935, 3, 0}, {92419, 2, 0}, {92661, 1, 0}, {92903, 2, 0}, {93145, 2, 0}, {93266, 1, 0}, {93387, 2, 0}, {93629, 3, 0}, {93871, 2, 0}, {94355, 1, 0}, {94597, 0, 0}, {94839, 1, 0}, {95081, 0, 0}, {95202, 1, 0}, {95323, 2, 0}, {95565, 3, 0}, {95806, 2, 0}, {96048, 1, 0}, {96532, 0, 0}, {96774, 3, 592}, {97742, 1, 0}, {97984, 2, 0}, {98226, 3, 0}, {98710, 2, 0}, {98831, 2, 0}, {99073, 2, 0}, {99315, 1, 0}, {99435, 2, 0}, {100645, 1, 0}, {100766, 2, 0}, {100887, 3, 0}, {101008, 2, 479}},
    kin = {{39919, 1, 0}, {45968, 2, 0}, {49839, 0, 0}, {65806, 2, 0}, {66169, 1, 0}, {66290, 0, 365}, {67016, 0, 0}, {67137, 1, 0}, {67258, 2, 0}, {67742, 2, 0}, {68105, 1, 0}, {68226, 0, 365}, {68952, 0, 0}, {69073, 1, 0}, {69194, 2, 0}, {69677, 2, 0}, {70040, 1, 0}, {70161, 0, 0}, {70645, 0, 0}, {70766, 1, 0}, {70887, 2, 0}, {71129, 3, 365}, {71613, 3, 0}, {71855, 2, 0}, {72097, 1, 0}, {72339, 0, 592}, {83226, 2, 0}, {83468, 2, 0}, {83589, 1, 0}, {83710, 2, 0}, {83952, 3, 0}, {84194, 2, 0}, {84677, 1, 0}, {84919, 0, 0}, {85161, 1, 0}, {85403, 1, 0}, {85524, 0, 0}, {85645, 1, 0}, {85887, 2, 0}, {86129, 3, 0}, {86613, 2, 0}, {86855, 1, 0}, {87097, 2, 0}, {87339, 2, 0}, {87460, 1, 0}, {87581, 2, 0}, {87823, 3, 0}, {88065, 2, 0}, {88548, 1, 0}, {88790, 0, 0}, {89032, 0, 0}, {89274, 0, 0}, {89395, 1, 0}, {89516, 2, 0}, {89758, 0, 0}, {90000, 3, 365}, {90968, 0, 0}, {91210, 0, 0}, {91331, 1, 0}, {91452, 0, 0}, {91694, 1, 0}, {91935, 3, 0}, {92419, 2, 0}, {92661, 1, 0}, {92903, 2, 0}, {93145, 2, 0}, {93266, 1, 0}, {93387, 2, 0}, {93629, 3, 0}, {93871, 2, 0}, {94355, 1, 0}, {94597, 0, 0}, {94839, 1, 0}, {95081, 0, 0}, {95202, 1, 0}, {95323, 2, 0}, {95565, 3, 0}, {95806, 2, 0}, {96048, 1, 0}, {96532, 0, 0}, {96774, 3, 592}, {97742, 1, 0}, {97984, 2, 0}, {98226, 3, 0}, {100040, 0, 0}, {101008, 2, 479}},
}
local SPRITE = {joao = 'dad', jade = 'jadeCarro', kin = 'kinCarro'}
local LADOS = {[0] = 'singLEFT', 'singDOWN', 'singUP', 'singRIGHT'}
local SOLTA = 390               -- ms com a boca aberta depois da nota

-- camera: ponto da tela de 1920x1080 e zoom (0.6667 = carro inteiro)
local ALVOS = {
    M = {960, 540, 0.6667},
    J = {702.5, 586.4, 0.78},
    A = {360.2, 590.9, 0.78},
    D = {1565.8, 590.9, 0.78},
    K = {1163.9, 586.4, 0.78},
    BRAVA = {293.2, 657.9, 1.0333},
    SUOR = {1588.1, 628.1, 1},
}
-- compasso em que ela muda
local CAMERA = {{0, 'M'}, {4, 'J'}, {8, 'D'}, {12, 'A'}, {16, 'D'}, {20, 'A'}, {20.4, 'K'}, {21.25, 'M'}, {26, 'D'}, {30, 'J'}, {30.5, 'D'}, {31, 'A'}, {31.5, 'D'}, {32, 'J'}, {32.5, 'D'}, {33, 'A'}, {33.5, 'D'}, {34, 'K'}, {37.79, 'BRAVA'}, {38.02, 'M'}, {38.72, 'BRAVA'}, {40.17, 'SUOR'}, {40.5, 'J'}, {42, 'M'}, {42.45, 'D'}, {43, 'M'}, {51.55, 'K'}, {52, 'M'}}
-- de quem e o lado esquerdo da barra (ms); 'trio' = os tres juntos
local BARRA = {{0, 'joao'}, {23226, 'jade'}, {39871, 'kin'}, {42581, 'trio'}, {58065, 'joao'}, {60000, 'jade'}, {61935, 'joao'}, {63871, 'jade'}, {65806, 'kin'}, {73137, 'jade'}, {78387, 'joao'}, {83226, 'trio'}}
local FORTES = {{88, 120}, {172, 204}}      -- batidas dos refroes, com pulso na camera

-- a bronca (ms)
local GRITO, VOLTA = 73137, 79355    -- "DANII!" e a volta da banda
local JADE_PARA = 78050
local ESCAPA = 70600            -- o carro comeca a sair da pista
local SUSTO = 73550             -- "olha pra estrada": ele corrige o volante
local BOCA = '02222020022222122011011110122221221002222110000121212221012122121010210122111122202212211000000'             -- abertura da boca a cada 50 ms: 0 fechada, 1 meio aberta, 2 gritando
local GOTA_X, GOTA_Y = 1737, 402

local vez = {joao = 0, jade = 0, kin = 0}
local fim = {joao = -1, jade = -1, kin = -1}
local vezCam, vezBarra = 0, 0
local bfX, bfY, jadeX = 0, 0, 0
local parado, boca, star = false, -1, false

local function corte(t) return t >= GRITO - 100 and t < VOLTA - 600 end

local function olhar(nome, seco)
    local a = ALVOS[nome]
    setProperty('isCameraOnForcedPos', true)
    setProperty('camFollow.x', a[1])
    setProperty('camFollow.y', a[2])
    setProperty('defaultCamZoom', a[3])
    if seco then
        setProperty('camGame.zoom', a[3] + 0.03)
        callMethod('camGame.snapToTarget', {})
    end
end

function onCreatePost()
    bfX, bfY = getProperty('boyfriend.x'), getProperty('boyfriend.y')
    jadeX = getProperty('jadeBrava.x')
    setProperty('camZooming', true)
    olhar('M', true)
end

-- no refrao final e na bronca ninguem danca sozinho por cima da pose
local function dancar()
    if parado then return end
    if fim.jade < 0 then playAnim('jadeCarro', star and 'star' or 'idle', true) end
    if fim.kin < 0 then playAnim('kinCarro', star and 'star' or 'idle', true) end
end

function onCountdownTick() dancar() end

function onBeatHit()
    star = getVar('starPowerLigado') == 1
    dancar()
    for _, r in ipairs(FORTES) do
        if curBeat >= r[1] and curBeat < r[2] then triggerEvent('Add Camera Zoom', '0.011', '0.02') end
    end
end

local function cantar(t)
    for nome, lista in pairs(VOZES) do
        local novo = nil
        while vez[nome] < #lista and t >= lista[vez[nome] + 1][1] do
            vez[nome] = vez[nome] + 1
            novo = lista[vez[nome]]
        end
        if novo then
            playAnim(SPRITE[nome], LADOS[novo[2]], true)
            fim[nome] = novo[1] + novo[3] + SOLTA
            if nome == 'joao' then setProperty('dad.holdTimer', 0) end
        end
        if fim[nome] >= 0 then
            if nome == 'joao' and t < fim[nome] - SOLTA then setProperty('dad.holdTimer', 0) end   -- segura a pose
            if t >= fim[nome] then
                fim[nome] = -1
                if nome ~= 'joao' and not parado then playAnim(SPRITE[nome], star and 'star' or 'idle', true, false, 3) end
            end
        end
    end
end

local function congelar(sim)
    parado = sim
    for _, q in ipairs({'boyfriend', 'dad'}) do
        setProperty(q .. '.skipDance', sim)
        if sim then
            playAnim(q, 'idle', true)
            setProperty(q .. '.animation.curAnim.paused', true)
        end
    end
    if sim then
        for _, q in ipairs({'jadeCarro', 'kinCarro'}) do
            playAnim(q, 'idle', true)
            setProperty(q .. '.animation.curAnim.paused', true)
        end
        setVar('cortaStarPower', 1)         -- o Star Power apaga junto com a musica
        star = false
    else
        setVar('cortaStarPower', 0)
        playAnim('dad', 'idle', true)
        playAnim('boyfriend', 'idle', true)
        dancar()
    end
end

local function bronca(t)
    -- o carro escapa enquanto o Danii olha pro Kin, e volta no susto
    local fora = 0
    if t >= ESCAPA and t < SUSTO then
        local u = (t - ESCAPA) / (SUSTO - ESCAPA)
        fora = 1.9 * u * u * (3 - 2 * u)
    elseif t >= SUSTO and t < SUSTO + 3000 then
        local u = (t - SUSTO) / 1000
        fora = 1.9 * math.exp(-u * 3.2) * math.cos(u * 6.5)
    end
    setVar('merivaGuinada', fora)
    if t >= 73400 and t < 75500 then
        local u = (t - 73400) / 1000
        setVar('merivaVolante', 9 * math.max(-1, math.min(1, math.sin(u * 8) * math.exp(-u * 1.6) * 1.6)))
    else
        setVar('merivaVolante', nil)
    end

    if t >= GRITO and t < VOLTA and not parado then congelar(true) end
    if t >= VOLTA and parado then congelar(false) end

    -- Danii: chega pro lado do Kin, toma o susto e fica duro
    local x, y = 0, 0
    if t >= 66500 and t < GRITO + 60 then
        x = -30 * math.min(1, (t - 66500) / 1200)
    elseif parado then
        local u = (t - GRITO - 60) / 1000
        y = u < 0.22 and -36 * math.sin(math.pi * u / 0.22) or 13
        if u < 1.2 then x = 2.4 * math.sin(t * 0.07) end
    end
    setProperty('boyfriend.x', bfX + x)
    setProperty('boyfriend.y', bfY + y)

    -- Jade brava no lugar da normal
    local brava = t >= GRITO - 50 and t < JADE_PARA
    if brava ~= getProperty('jadeBrava.visible') then
        setProperty('jadeBrava.visible', brava)
        setProperty('jadeCarro.visible', not brava)
        boca = -1
    end
    if brava then
        local i = math.floor((t - GRITO) / 50) + 1
        local n = tonumber(string.sub(BOCA, i, i)) or 0
        if n ~= boca then
            boca = n
            playAnim('jadeBrava', 'brava' .. n, true)
        end
        setProperty('jadeBrava.x', jadeX + 39 + (n == 2 and 3.5 * math.sin(t * 0.061) or 0))
    end

    local suor = t >= 75400 and t < VOLTA
    setProperty('carroGota.visible', suor)
    if suor then
        local k = math.min(1, ((t - 75400) / 1000 % 2.3) / 1.9)
        setProperty('carroGota.x', GOTA_X)
        setProperty('carroGota.y', GOTA_Y + 104 * k * k)
    end
end

function onUpdatePost(elapsed)
    local t = getSongPosition()
    while vezCam < #CAMERA and t >= CAMERA[vezCam + 1][1] * crochet * 4 do
        vezCam = vezCam + 1
        olhar(CAMERA[vezCam][2], corte(t))
    end
    while vezBarra < #BARRA and t >= BARRA[vezBarra + 1][1] do
        vezBarra = vezBarra + 1
        setVar('barraOponente', BARRA[vezBarra][2])
    end
    cantar(t)
    bronca(t)
    if getProperty('camGame.zoom') < 0.6667 then setProperty('camGame.zoom', 0.6667) end   -- senao aparece a borda
end
