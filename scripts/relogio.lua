-- =========================================
-- RELOGIO DA MADRUGADA - no lugar da barra de tempo, so na semana do Kin
-- Vai da 1:00 (comeco da Stopped Clock) ate as 6:00 (fim da Almost Morning).
-- No Overthinking ele pira, depois volta pra hora certa.
-- =========================================

-- hora em que cada musica comeca e termina, em minutos
local HORAS = {
    ['stopped clock']  = {60, 179},
    ['3 am coffee']    = {180, 269},
    ['almost morning'] = {270, 360}
}

local ESCALA = 0.84
local LARGURA, ALTURA = 196, 84
local CENTROS = {34, 66, 116, 148, 91}   -- os quatro numeros e os dois pontos, dentro do relogio
local TOPO = 20

local hora = nil
local ligado = false
local antes = ''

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

    local x = screenWidth / 2 - LARGURA * ESCALA / 2
    local y = downscroll and screenHeight - ALTURA * ESCALA - TOPO or TOPO
    makeLuaSprite('relogio', 'barulho/relogio', x, y)
    scaleObject('relogio', ESCALA, ESCALA)
    setObjectCamera('relogio', 'hud')
    addLuaSprite('relogio', false)
    for i, cx in ipairs(CENTROS) do
        local tag = 'relogioN' .. i
        makeLuaSprite(tag, nil, x + (cx - 25) * ESCALA, y + (42 - 34) * ESCALA)
        loadGraphic(tag, 'barulho/digitos', 50, 68)
        scaleObject(tag, ESCALA, ESCALA)
        setObjectCamera(tag, 'hud')
        addLuaSprite(tag, false)
    end
    setProperty('relogioN5.animation.frameIndex', 10)
end

function onUpdatePost()
    if not ligado then return end
    local agora = math.max(0, getSongPosition())
    local total = getProperty('songLength') or 0
    local k = total > 0 and math.min(1, agora / (total - 1500)) or 0
    local m = math.floor(hora[1] + (hora[2] - hora[1]) * k)
    local h, min = math.floor(m / 60), m % 60

    if getVar('kinOver') == 1 then           -- pirou: numero qualquer, umas 10 vezes por segundo
        local n = math.floor(agora / 95)
        h, min = (n * 7) % 12 + 1, (n * 37) % 60
    end

    local texto = string.format('%2d%02d', h, min)
    if texto ~= antes then
        antes = texto
        for i = 1, 4 do
            local n = tonumber(string.sub(texto, i, i))
            setProperty('relogioN' .. i .. '.visible', n ~= nil)
            if n then setProperty('relogioN' .. i .. '.animation.frameIndex', n) end
        end
    end
    setProperty('relogioN5.visible', math.floor(agora / crochet) % 2 == 0)
end
