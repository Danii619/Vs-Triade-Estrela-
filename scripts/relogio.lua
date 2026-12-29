-- =========================================
-- RELOGIO DA MADRUGADA - no lugar da barra de tempo, so na semana do Kin
-- Vai da 1:00 (comeco da Stopped Clock) ate as 6:00 (fim da Almost Morning).
-- No Overthinking os rolos nao param de girar, depois ele volta pra hora certa.
-- =========================================

-- hora em que cada musica comeca e termina, em minutos
local HORAS = {
    ['stopped clock']  = {60, 179},
    ['3 am coffee']    = {180, 269},
    ['almost morning'] = {270, 360}
}

-- mesma familia da maquina do SICK (scripts/julgamento.lua): janelinhas e numeros que giram
-- os desenhos sao 1.5x maiores que na tela
local LARGURA, ALTURA = 186, 88
local NUM = {{16.0, 22.0}, {45.333, 19.333}, {92.667, 15.333}, {126.667, 12.0}}
local NUM_W, NUM_H = 64, 81
local POR_CASA = 60                    -- quadros de cada casa na folha: 10 numeros x 4, o resto vazio
local VAZIO = 40
local GIRO_FPS = 22
local TOPO = 10

local hora = nil
local ligado = false
local numero = {-1, -1, -1, -1}        -- -1 = janela vazia
local giro = {3, 3, 3, 3}              -- 0 a 2 girando, 3 parado
local mostrado = {}

local function peca(tag, img, x, y, w, h)
    makeLuaSprite(tag, nil, x, y)
    loadGraphic(tag, 'barulho/' .. img, w, h)
    setGraphicSize(tag, w / 1.5, h / 1.5)
    updateHitbox(tag)
    setObjectCamera(tag, 'hud')
    addLuaSprite(tag, false)           -- atras das notas
end

function onCreatePost()
    hora = HORAS[string.lower(songName)]
    local kin = string.find(string.lower(boyfriendName or ''), 'kin', 1, true)
    if not kin or not hora
        or getPropertyFromClass('backend.ClientPrefs', 'data.hideHud')
        or getPropertyFromClass('backend.ClientPrefs', 'data.timeBarType') == 'Disabled' then
        onUpdatePost = nil
        return
    end
    ligado = true
    setProperty('timeBar.visible', false)
    setProperty('timeTxt.visible', false)

    local x = screenWidth / 2 - LARGURA / 2
    local y = downscroll and screenHeight - ALTURA - TOPO or TOPO
    peca('relogio', 'relogio', x, y, 279, 132)
    peca('relogioPontos', 'relogio_pontos', x, y, 279, 132)
    for i = 1, 4 do
        peca('relogioN' .. i, 'digitos', x + NUM[i][1], y + NUM[i][2], NUM_W, NUM_H)
        setProperty('relogioN' .. i .. '.animation.frameIndex', (i - 1) * POR_CASA + VAZIO)
    end
end

function onUpdatePost(elapsed)
    if not ligado then return end
    local agora = math.max(0, getSongPosition())
    local pirou = getVar('kinOver') == 1

    local total = getProperty('songLength') or 0
    local k = total > 0 and math.min(1, agora / (total - 1500)) or 0
    local m = math.floor(hora[1] + (hora[2] - hora[1]) * k)
    local certo = {-1, math.floor(m / 60), math.floor(m % 60 / 10), m % 10}

    for i = 1, 4 do
        if giro[i] < 3 then
            giro[i] = math.min(3, giro[i] + GIRO_FPS * (pirou and 1.5 or 1) * elapsed)
        elseif pirou then              -- no Overthinking os rolos nao param
            numero[i] = (numero[i] + 1) % 10
            giro[i] = 0
        elseif numero[i] ~= certo[i] then
            numero[i] = certo[i]
            giro[i] = 0
        end
        local q = numero[i] < 0 and VAZIO or numero[i] * 4 + math.floor(giro[i])
        if q ~= mostrado[i] then
            mostrado[i] = q
            setProperty('relogioN' .. i .. '.animation.frameIndex', (i - 1) * POR_CASA + q)
        end
    end
    setProperty('relogioPontos.visible', math.floor(agora / crochet) % 2 == 0)
end
