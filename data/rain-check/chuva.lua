-- A chuva cresce junto com a musica (Rain Check). Usa shaders/chuvaRealista.frag;
-- com os shaders desligados nas opcoes, entra a chuva desenhada (images/chuva).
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
local ATRAS, FRENTE = 20, 7               -- quantos fios atras e na frente dos personagens
local TROVAO = 124
local FORTE = {{16, 112}, {128, 219}}     -- onde a camera pulsa
local VENTO = 0.14                        -- mesma inclinacao do desenho
-- gotas na tela no Star Power: so nas beiradas, longe das notas {x, y, desenho}
local LUGAR = {{26, 150, 1}, {92, 330, 3}, {40, 470, 2}, {1190, 120, 2}, {1130, 300, 3}, {1206, 400, 1}, {610, 26, 3}, {330, 60, 2}, {930, 44, 3}}

local forca, alvo, parte = 0, 0, 0
local fio, gota = {}, {}
local estrela = false
local real, tempo, molhado, clarao = false, 0, 0, 0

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

    if shadersEnabled and checkFileExists('shaders/chuvaRealista.frag') then
        real = true
        runHaxeCode([[
            var chuvaSh = null;
            function chuvaLiga() {
                chuvaSh = game.createRuntimeShader('chuvaRealista');
                game.camGame.setFilters([new ShaderFilter(chuvaSh)]);
            }
            function chuvaAtualiza(t, f, g, c) {
                if (chuvaSh == null) return;
                chuvaSh.setFloat('iTime', t);
                chuvaSh.setFloat('uForca', f);
                chuvaSh.setFloat('uGotas', g);
                chuvaSh.setFloat('uClarao', c);
            }
            function chuvaDesliga() {
                game.camGame.setFilters([]);
                chuvaSh = null;
            }
        ]])
        runHaxeFunction('chuvaLiga')
        runHaxeFunction('chuvaAtualiza', {0, 0, 0, 0})
        return
    end

    for i = 1, ATRAS + FRENTE do
        local tag, frente = 'chuvaFio' .. i, i > ATRAS
        makeLuaSprite(tag, 'chuva/fio' .. (frente and 3 or i % 2 + 1), -500, -500)
        setScrollFactor(tag, 0, 0)
        setProperty(tag .. '.alpha', 0)
        addLuaSprite(tag, frente)
        fio[i] = {x = 0, y = 9999, v = (frente and 1250 or 850) + (i % 5) * 60, on = false, a = frente and 0.30 or 0.42}
    end

    for i, l in ipairs(LUGAR) do
        local tag = 'chuvaGota' .. i
        makeLuaSprite(tag, 'chuva/gota' .. l[3], l[1], l[2])
        setScrollFactor(tag, 0, 0)
        setProperty(tag .. '.alpha', 0)
        addLuaSprite(tag, true)
        gota[i] = {fase = 'fora', t = 0}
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
            clarao = 1
            setProperty('chuvaFlash.alpha', 0.75)
            doTweenAlpha('chuvaFlashT', 'chuvaFlash', 0, 0.5, 'quadOut')
        end
    end
    for _, f in ipairs(FORTE) do
        if curBeat >= f[1] and curBeat < f[2] and curBeat % 2 == 0 then
            triggerEvent('Add Camera Zoom', '0.015', '0.02')
        end
    end
end

local function cai(elapsed)
    for i = 1, ATRAS + FRENTE do
        local p, tag = fio[i], 'chuvaFio' .. i
        local ordem = i > ATRAS and (i - ATRAS) / FRENTE or i / ATRAS
        if p.y > 760 then
            if ordem <= forca + 0.01 then
                p.x = getRandomInt(0, 1400)
                p.y = p.on and getRandomInt(-420, -140) or getRandomInt(-900, -140)
                p.on = true
                setProperty(tag .. '.alpha', p.a)
            elseif p.on then
                p.on = false
                setProperty(tag .. '.alpha', 0)
            end
        end
        if p.on then
            p.y = p.y + p.v * elapsed
            p.x = p.x - p.v * VENTO * elapsed
            setProperty(tag .. '.x', p.x)
            setProperty(tag .. '.y', p.y)
        end
    end
end

-- cada gota: bate na tela (cresce), fica um tempo, escorre devagar e some
local function pinga(elapsed)
    local liga = getVar('starPowerLigado') == 1
    if liga and not estrela then
        for i = 1, #gota do
            if gota[i].fase == 'fora' then gota[i] = {fase = 'espera', t = (i * 4 % #gota) * 0.16} end
        end
    end
    estrela = liga
    for i = 1, #gota do
        local g, tag, l = gota[i], 'chuvaGota' .. i, LUGAR[i]
        if g.fase ~= 'fora' then
            g.t = g.t - elapsed
            if g.fase == 'espera' and g.t <= 0 then
                g.fase, g.t, g.y, g.v = 'bate', 0.22, l[2], 0
                setProperty(tag .. '.y', l[2])
                setProperty(tag .. '.alpha', 0.85)
            elseif g.fase == 'bate' then
                local k = 1 - math.max(0, g.t) / 0.22
                local e = k + math.sin(k * math.pi) * 0.35     -- passa um pouco do tamanho e volta
                setProperty(tag .. '.scale.x', math.max(0.01, e))
                setProperty(tag .. '.scale.y', math.max(0.01, k))
                if g.t <= 0 then g.fase, g.t = 'fica', 1.2 + (i % 4) * 0.6 end
            elseif g.fase == 'fica' and (g.t <= 0 or not liga) then
                g.fase, g.t = 'desce', 1.1
            elseif g.fase == 'desce' then
                g.v = math.min(230, g.v + 260 * elapsed)
                g.y = g.y + g.v * elapsed
                setProperty(tag .. '.y', g.y)
                setProperty(tag .. '.scale.x', 0.88)
                setProperty(tag .. '.scale.y', 1 + g.v / 900)
                setProperty(tag .. '.alpha', 0.85 * math.max(0, math.min(1, g.t / 0.5)))
                if g.t <= 0 then
                    setProperty(tag .. '.alpha', 0)
                    if liga then g.fase, g.t = 'espera', 0.3 + (i % 3) * 0.4 else g.fase = 'fora' end
                end
            end
        end
    end
end

function onUpdate(elapsed)
    forca = forca + (alvo - forca) * math.min(1, elapsed * 1.5)
    if real then
        tempo = tempo + elapsed
        clarao = math.max(0, clarao - elapsed * 1.2)
        -- no Star Power a agua bate na tela; quando acaba, vai secando
        local quer = getVar('starPowerLigado') == 1 and 1 or 0
        if molhado < quer then molhado = math.min(quer, molhado + elapsed * 1.1)
        elseif molhado > quer then molhado = math.max(quer, molhado - elapsed * 0.5) end
        runHaxeFunction('chuvaAtualiza', {tempo, forca, molhado, clarao})
        return
    end
    cai(elapsed)
    pinga(elapsed)
end

function onGameOver()
    if real then
        real = false
        runHaxeFunction('chuvaDesliga')
    end
end
