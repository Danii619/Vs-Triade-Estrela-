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
    {'kinMesa', 'characters/NewKin', 206, 246, 0.56, 'idle'},
    {'jadeMesa', 'characters/car-jade', 1118, 337, 0.55, 'idle'}
}

local function poe(tag, x, y)
    makeLuaSprite(tag, P .. tag, x, y)
    addLuaSprite(tag, false)
end

function onCreate()
    poe('ceu', 0, 0)
    for i = 1, #NUVENS do poe(NUVENS[i][1], NUVENS[i][2], NUVENS[i][3]) end
    poe('corredor', 0, 0)
    poe('balao', 0, 0)
    setProperty('balao.origin.x', 178)      -- balanca presa na ponta do barbante
    setProperty('balao.origin.y', 770)
    -- Kin e Jade provisorios, so pra guardar o lugar deles na mesa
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
    setObjectOrder('mesa', getObjectOrder(doBar and 'dadGroup' or 'boyfriendGroup'))   -- os copos apoiam em cima dela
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
end

-- o Star Power afasta a camera; aqui ela para antes de aparecer a beirada
local ZOOM_MIN = .74
function onUpdatePost(elapsed)
    if getProperty('camGame.zoom') < ZOOM_MIN then setProperty('camGame.zoom', ZOOM_MIN) end
end

-- na vez do Joao ela abre pro lado do Kin; na do Danii fica no meio
function onMoveCamera(quem)
    setProperty('camFollow.x', quem == 'boyfriend' and 922 or 832)
    setProperty('camFollow.y', 548)
end

function onBeatHit()
    if curBeat % 2 == 0 then
        for _, q in ipairs(LUGARES) do playAnim(q[1], 'idle', true) end
    end
end
