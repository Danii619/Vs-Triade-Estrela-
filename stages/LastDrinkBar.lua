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

local function poe(tag, x, y)
    makeLuaSprite(tag, P .. tag, x, y)
    addLuaSprite(tag, false)
end

local function sombra(tag, x, y, tam)
    makeLuaSprite(tag, P .. 'sombra', x, y)
    scaleObject(tag, tam, tam)
    addLuaSprite(tag, false)
end

function onCreate()
    poe('ceu', 0, 0)
    for i = 1, #NUVENS do poe(NUVENS[i][1], NUVENS[i][2], NUVENS[i][3]) end
    poe('corredor', 0, 0)
    poe('balao', 0, 0)
    setProperty('balao.origin.x', 178)      -- balanca presa na ponta do barbante
    setProperty('balao.origin.y', 770)
    sombra('sombraMesa', 300, 822, 1)
    setGraphicSize('sombraMesa', 1070, 56)
    updateHitbox('sombraMesa')
    -- bancada na frente dos dois
    makeLuaSprite('bancada', P .. 'bancada', 352, 662)
    setGraphicSize('bancada', 960, 188)
    updateHitbox('bancada')
    addLuaSprite('bancada', true)
end

function onCreatePost()
    for _, c in ipairs({'boyfriend', 'dad'}) do
        if c == 'dad' or boyfriendName ~= 'DaniiBar' then      -- o Danii do bar ja vem no tamanho certo
            setProperty(c .. '.scale.x', 0.4)
            setProperty(c .. '.scale.y', 0.4)
        end
        setProperty(c .. '.color', getColorFromHex(LUZ))
    end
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
end

-- o Star Power afasta a camera; aqui ela para antes de aparecer a beirada
local ZOOM_MIN = .68
function onUpdatePost(elapsed)
    if getProperty('camGame.zoom') < ZOOM_MIN then setProperty('camGame.zoom', ZOOM_MIN) end
end
