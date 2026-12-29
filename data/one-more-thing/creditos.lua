-- =========================================
-- CREDITOS DO FIM - so no modo historia, depois do dialogo final
-- Passa sozinho. Enter ou toque: proximo. Setas: anda. ESC ou PULAR: termina.
-- A lista vem do data/creditos_tela.lua (gerado do data/credits.txt)
-- =========================================
local P = 'creditos/'
local TEMPO = 2.7                -- segundos em cada pessoa
local LARG = 1280

local T = nil                    -- equipes
local feito, ligado, saindo = false, false, false
local te, s, u, tempo = 1, 1, 0, 0
local antes = nil                -- equipe que esta saindo da tela
local letras, nLetras = {}, 0
local cor = {90, 80, 110}

local function pula(k) k = k - 1; return 1 + 2.4 * k * k * k + 1.4 * k * k end
local function misto(hex)        -- cor da pessoa, puxada pro roxo
    local r = {tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)}
    return {r[1] * .57 + 34, r[2] * .57 + 25, r[3] * .57 + 46}
end

local function peca(tag, img, x, y)
    makeLuaSprite(tag, img, x, y)
    setObjectCamera(tag, 'other')
    setScrollFactor(tag, 0, 0)
    addLuaSprite(tag, true)
end

local function carta(t, i, z) return 'cred_' .. t .. '_' .. i .. '_' .. z end

local function monta()
    makeLuaSprite('credFundo', 'menuDesat', 0, 0)
    setGraphicSize('credFundo', 1504)
    updateHitbox('credFundo')
    setProperty('credFundo.x', (LARG - getProperty('credFundo.width')) / 2)
    setProperty('credFundo.y', (720 - getProperty('credFundo.height')) / 2)
    setObjectCamera('credFundo', 'other')
    addLuaSprite('credFundo', true)
    for t, e in ipairs(T) do
        for z = 0, 1 do
            for i, g in ipairs(e.gente) do
                peca(carta(t, i, z), P .. 'c' .. t .. '_' .. i .. '_' .. z, 0, 0)
                setProperty(carta(t, i, z) .. '.visible', false)
            end
        end
    end
    peca('credCima', P .. 'faixa_cima', 0, 0)
    peca('credBaixo', P .. 'faixa_baixo', 0, 554)
    for t = 1, #T do
        peca('credTit' .. t, P .. 'titulo' .. t, 240, -3)
        peca('credAba' .. t, P .. 'aba' .. t, 0, 0)
        setProperty('credTit' .. t .. '.visible', false)
        setProperty('credAba' .. t .. '.visible', false)
    end
    peca('credSetaE', P .. 'seta', 0, 302)
    setProperty('credSetaE.flipX', true)
    peca('credSetaD', P .. 'seta', 0, 302)
    makeLuaText('credTxt', '', 1140, 70, 612)
    setTextSize('credTxt', 28)
    setTextAlignment('credTxt', 'center')
    setTextBorder('credTxt', 0, '000000')
    setObjectCamera('credTxt', 'other')
    addLuaText('credTxt')
    makeLuaText('credPula', 'PULAR >>', 160, 1110, 688)
    setTextSize('credPula', 18)
    setTextColor('credPula', '8B80A8')
    setTextBorder('credPula', 0, '000000')
    setObjectCamera('credPula', 'other')
    addLuaText('credPula')
    makeLuaSprite('credPreto', nil, 0, 0)
    makeGraphic('credPreto', LARG, 720, '000000')
    setObjectCamera('credPreto', 'other')
    addLuaSprite('credPreto', true)
end

local function mostra(nt, ns)
    if nt ~= te or u < 0 then
        antes = u < 0 and nil or te
        for t = 1, #T do
            setProperty('credTit' .. t .. '.visible', t == nt)
            local esq, dir = (nt - 2) % #T + 1, nt % #T + 1
            setProperty('credAba' .. t .. '.visible', t == esq or t == dir)
            if t == esq then setProperty('credAba' .. t .. '.x', 18); setProperty('credAba' .. t .. '.y', 35) end
            if t == dir then setProperty('credAba' .. t .. '.x', LARG - 218); setProperty('credAba' .. t .. '.y', 23) end
        end
    else
        antes = nil
    end
    te, s, u = nt, ns, 0
    letras = {}
    for c in string.gmatch(T[te].gente[s].txt, '[%z\1-\127\194-\244][\128-\191]*') do letras[#letras + 1] = c end
    nLetras = 0
    setTextString('credTxt', '')
    playSound('scrollMenu', 0.35)
end

local function acaba()
    if saindo then return end
    saindo = true
    soundFadeOut('credSom', 0.7, 0)
    doTweenAlpha('credFim', 'credPreto', 1, 0.7, 'linear')
end

local function anda(d)
    if d > 0 then
        if s < #T[te].gente then mostra(te, s + 1)
        elseif te < #T then mostra(te + 1, 1)
        else acaba() end
    elseif s > 1 then mostra(te, s - 1)
    elseif te > 1 then mostra(te - 1, #T[te - 1].gente) end
end

function onEndSong()
    if not isStoryMode or feito or getVar('dialogoFim') ~= 1 then return Function_Continue end
    feito = true
    local f = loadstring(getTextFromFile('data/creditos_tela.lua') or '')
    local ok, r = pcall(f)
    if not ok or type(r) ~= 'table' or #r == 0 then return Function_Continue end
    T = r
    monta()
    cor = misto(T[1].gente[1].cor)
    u = -1
    mostra(1, 1)
    playSound('creditos', 0.85, 'credSom', true)
    doTweenAlpha('credEntra', 'credPreto', 0, 0.6, 'linear')
    ligado = true
    return Function_Stop
end

-- poe as cartas de uma equipe; dx = quanto a pagina ta deslocada, sel = escolhida (0 = nenhuma)
local function pagina(t, dx, sel)
    local g = T[t].gente
    local passo = math.min(250, 1120 / #g)
    for i, q in ipairs(g) do
        local x = LARG / 2 + (i - 1 - (#g - 1) / 2) * passo + dx
        local y = 342 + 3 * math.sin(tempo * 2.2 + i * 1.3)
        for z = 0, 1 do
            local tag = carta(t, i, z)
            local vis = (i == sel) == (z == 1)
            setProperty(tag .. '.visible', vis)
            if vis then
                local k = z == 1 and 0.8 + 0.2 * pula(math.min(1, u / 0.24)) or 1
                setProperty(tag .. '.x', x - q.w / 2)
                setProperty(tag .. '.y', y - q.h / 2)
                setProperty(tag .. '.scale.x', k)
                setProperty(tag .. '.scale.y', k)
            end
        end
    end
end

local function some(t)
    for i = 1, #T[t].gente do
        setProperty(carta(t, i, 0) .. '.visible', false)
        setProperty(carta(t, i, 1) .. '.visible', false)
    end
end

function onUpdatePost(elapsed)
    if not ligado then return end
    tempo = tempo + elapsed
    u = u + elapsed

    if not saindo then
        if keyJustPressed('back') then acaba()
        elseif keyJustPressed('left') then local a = te; anda(-1); if a ~= te then antes = nil; some(a) end
        elseif keyJustPressed('right') or keyJustPressed('accept') then if u > 0.15 then anda(1) end
        elseif mouseClicked('left') and u > 0.15 then
            local mx, my = getMouseX('other'), getMouseY('other')
            if mx > 1080 and my > 660 then acaba()
            elseif mx < 170 and my > 140 and my < 560 then local a = te; anda(-1); if a ~= te then antes = nil; some(a) end
            else anda(1) end
        elseif u > TEMPO then anda(1) end
    end

    -- paginas
    local e = 1
    if antes then
        if u < 0.42 then
            e = pula(u / 0.42)
            pagina(antes, -LARG * e, 0)
        else
            some(antes)
            antes = nil
        end
    end
    -- quem foi pulado no meio da troca nao pode ficar na tela
    for t = 1, #T do if t ~= te and t ~= antes then some(t) end end
    pagina(te, LARG * (1 - e), s)

    -- cor do fundo
    local alvo, k = misto(T[te].gente[s].cor), math.min(1, elapsed * 5)
    for i = 1, 3 do cor[i] = cor[i] + (alvo[i] - cor[i]) * k end
    setProperty('credFundo.color', getColorFromHex(string.format('%02X%02X%02X', math.floor(cor[1]), math.floor(cor[2]), math.floor(cor[3]))))

    local kt = 1 + 0.14 * math.exp(-u * 10) * (s == 1 and 1 or 0)
    setProperty('credTit' .. te .. '.scale.x', kt)
    setProperty('credTit' .. te .. '.scale.y', kt)
    local b = 4 * math.sin(tempo * 5)
    setProperty('credSetaE.x', 16 - b)
    setProperty('credSetaD.x', LARG - 76 + b)

    -- letrinha por letrinha
    local n = math.min(#letras, math.floor(u * 95))
    if n ~= nLetras then
        nLetras = n
        setTextString('credTxt', table.concat(letras, '', 1, n))
    end
    setProperty('credTxt.y', #letras > 66 and 612 or 628)
end

function onTweenCompleted(tag)
    if tag == 'credFim' then
        ligado = false
        stopSound('credSom')
        endSong()
    end
end
