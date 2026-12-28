-- A chuva cresce junto com a musica (Rain Check)
-- {batida, forca da chuva 0 a 1, quanto escurece}
local PARTES = {
    {0,   0.30, 0.30},   -- comeco: chuvisco
    {16,  0.12, 0.22},   -- verso
    {48,  0.25, 0.24},   -- segunda parte
    {80,  0.40, 0.26},   -- refrao
    {112, 0.70, 0.42},   -- parte lenta
    {124, 1.00, 0.46},   -- trovao (o som ja vem no instrumental)
    {128, 0.65, 0.26},   -- volta pesada
    {160, 0.80, 0.28},   -- refrao final
    {208, 0.45, 0.34}    -- riff final
}
local MAX_PINGOS = 36
local TROVAO = 124
local FORTE = {{16, 112}, {128, 219}}     -- onde a camera pulsa
local forca, alvo, parte = 0, 0, 0
local pingo = {}

function onCreatePost()
    makeLuaSprite('chuvaFiltro', '', -600, -300)
    makeGraphic('chuvaFiltro', 3000, 2000, '1A1C38')
    setScrollFactor('chuvaFiltro', 0, 0)
    setBlendMode('chuvaFiltro', 'multiply')
    setProperty('chuvaFiltro.alpha', 0)
    addLuaSprite('chuvaFiltro', true)

    makeLuaSprite('chuvaFlash', '', -600, -300)
    makeGraphic('chuvaFlash', 3000, 2000, 'FFFFFF')
    setScrollFactor('chuvaFlash', 0, 0)
    setProperty('chuvaFlash.alpha', 0)
    addLuaSprite('chuvaFlash', true)

    for i = 1, MAX_PINGOS do
        local tag = 'chuvaPingo' .. i
        makeLuaSprite(tag, '', 0, 0)
        makeGraphic(tag, 2, 50 + (i % 4) * 14, 'AACCFF')
        setProperty(tag .. '.angle', 8)
        setProperty(tag .. '.alpha', 0)
        setScrollFactor(tag, 0, 0)
        addLuaSprite(tag, true)
        pingo[i] = {x = 0, y = 9999, v = 1300 + (i % 5) * 110, on = false}
    end
end

local function muda()
    local p = PARTES[parte]
    alvo = p[2]
    cancelTween('chuvaFiltroT')
    doTweenAlpha('chuvaFiltroT', 'chuvaFiltro', p[3], 1.2, 'quadOut')
end

function onSongStart()
    if parte == 0 then
        parte = 1
        muda()
    end
end

function onBeatHit()
    while parte < #PARTES and curBeat >= PARTES[parte + 1][1] do
        parte = parte + 1
        muda()
        if PARTES[parte][1] == TROVAO and flashingLights then
            setProperty('chuvaFlash.alpha', 0.9)
            doTweenAlpha('chuvaFlashT', 'chuvaFlash', 0, 0.5, 'quadOut')
        end
    end
    for _, f in ipairs(FORTE) do
        if curBeat >= f[1] and curBeat < f[2] and curBeat % 2 == 0 then
            triggerEvent('Add Camera Zoom', '0.015', '0.02')
        end
    end
end

function onUpdate(elapsed)
    forca = forca + (alvo - forca) * math.min(1, elapsed * 1.5)
    local ativos = math.floor(MAX_PINGOS * forca + 0.5)
    for i = 1, MAX_PINGOS do
        local p, tag = pingo[i], 'chuvaPingo' .. i
        if p.y > 740 then
            if i <= ativos then
                p.x = getRandomInt(0, 1440)
                p.y = getRandomInt(-700, -80)
                p.on = true
                setProperty(tag .. '.alpha', getRandomFloat(0.18, 0.38))
            elseif p.on then
                p.on = false
                setProperty(tag .. '.alpha', 0)
            end
        end
        if p.on then
            p.y = p.y + p.v * elapsed
            p.x = p.x - p.v * 0.14 * elapsed
            setProperty(tag .. '.x', p.x)
            setProperty(tag .. '.y', p.y)
        end
    end
end
