-- =========================================
-- BARULHO NA CABECA - o "Star Power" do Kin
-- So carrega quando o jogador e o Kin (semana Late Night).
-- A barra enche com a voz de dentro e com os erros, e esvazia com os acertos.
-- Lotou: Overthinking. Aguentou: silencio.
-- O visual e so tinta e rabisco: a casa em preto e roxo, e riscos fechando a tela.
-- =========================================

-- ajuste de cada musica. voz = quanto sobe por nota da voz, acerto = quanto desce por nota tua
-- acalma = segundos pra voz perder a forca (0 = nunca)
-- pico = segundo em que o Overthinking comeca (na parte pesada); dura = quanto ele dura
-- calma = segundos de silencio depois; erros = quantos erros ele aguenta
local MUSICAS = {
    ['stopped clock']  = {voz = 2.2, acerto = 1.2, erro = 6, acalma = 0,  pico = 71.11, dura = 17.7, calma = 8,  erros = 7},
    ['3 am coffee']    = {voz = 2.6, acerto = 1.1, erro = 7, acalma = 0,  pico = 54.0,  dura = 12.0, calma = 7,  erros = 6},
    ['almost morning'] = {voz = 2.4, acerto = 1.0, erro = 5, acalma = 0,  pico = 49.09, dura = 10.9, calma = 60, erros = 6}
}
local PADRAO = {voz = 6, acerto = 2.5, erro = 8, acalma = 0}

local DURACAO = 10             -- segundos de Overthinking (muda por musica)
local SOBE = 3                 -- antes do pico, a barra enche sozinha nesse tempo
local ERROS_MAX = 4            -- com 4 erros ou mais ele nao acalma
local CALMA = 7                -- segundos de silencio
local TEXTO_FIM = 1.9         -- quando o texto some
local FALSA_ERRO = 9           -- apertar nota falsa
local FALSA_JANELA = 0.11      -- segundos

local PASTA = 'barulho/'
local CAB = 200                -- tamanho de cada quadro da cabeca
local CAB_ESCALA = 0.95
local CAB_X, CAB_Y = 92, 618     -- mesmo lugar da cabeca do Star Power
local CAB_GIRO = -6
local PLACA_Y = 586             -- mesma plaquinha torta, com a linha na cor do Kin
local NIVEIS = 28              -- alturas da agua na folha da cabeca, 8 quadros em loop cada
local ESTRANHA = 24            -- quadros da cara estranha
local BOIL = 8                 -- quadros por segundo do tremido

local cfg = PADRAO
local barulho, mostrado = 0, 0
local estado = 'normal'        -- normal, over, calma
local tempoEstado, errosOver = 0, 0
local tempo, tremida, entrada = 0, 0, 0
local textoT = -1
local falsas, nFalsas, livres = {}, 0, {}
local notasBF = {}
local dadX, dadAlpha, perto = 0, 0.72, 0
local painelY = 0
local jaFoi = false             -- o Overthinking da parte pesada ja aconteceu
local alphaSetas = nil          -- transparencia original das setas da voz
local SING = {'singLEFT', 'singDOWN', 'singUP', 'singRIGHT'}
local MAX_FALSAS = 6
local over = 0                  -- 0 a 1: o quanto o mundo ta roxo
local batida = 0
local REDE = 2.0                -- tamanho do rabisco

-- poe a camada logo atras do alvo. Se ela ja vem antes na lista, tirar ela puxa o alvo uma casa pra tras
local function logoAtras(tag, alvo)
    local a, t = getObjectOrder(alvo), getObjectOrder(tag)
    if a < 0 or t < 0 then return end
    setObjectOrder(tag, t < a and a - 1 or a)
end

local function limita(v, a, b) return math.max(a, math.min(b, v)) end
local function chega(v, alvo, vel, dt) return v + (alvo - v) * limita(dt * vel, 0, 1) end

local function desligar()
    for _, f in ipairs({'goodNoteHit', 'opponentNoteHit', 'noteMiss', 'noteMissPress', 'onKeyPress', 'onUpdatePost', 'onBeatHit'}) do
        _G[f] = nil
    end
end

local function folha(tag, img, w, h, escala, frente)
    makeLuaSprite(tag, nil, 0, 0)
    loadGraphic(tag, PASTA .. img, w, h)
    scaleObject(tag, escala, escala)
    setObjectCamera(tag, 'hud')
    addLuaSprite(tag, frente or false)
end

function onCreatePost()
    if not string.find(string.lower(boyfriendName or ''), 'kin', 1, true) then
        desligar()
        return
    end
    cfg = MUSICAS[string.lower(songName)] or PADRAO
    DURACAO, CALMA, ERROS_MAX = cfg.dura or DURACAO, cfg.calma or CALMA, cfg.erros or ERROS_MAX
    painelY = downscroll and -530 or 0
    dadX = getProperty('dad.x')

    -- luz do silencio: clareia o cenario de leve
    makeLuaSprite('barulhoCalma', nil, -400, -300)
    makeGraphic('barulhoCalma', screenWidth + 800, screenHeight + 600, '5F84FF')
    setScrollFactor('barulhoCalma', 0, 0)
    setBlendMode('barulhoCalma', 'add')
    setProperty('barulhoCalma.alpha', 0)
    addLuaSprite('barulhoCalma', true)

    -- atras dos personagens: a casa em tinta (duas copias que se alternam) e os rabiscos
    for i = 1, 2 do
        makeLuaSprite('barulhoCasa' .. i, PASTA .. 'casa' .. i, getProperty('daniiHouseBG.x'), getProperty('daniiHouseBG.y'))
    end
    makeLuaSprite('barulhoRede', nil, 0, 0)
    loadGraphic('barulhoRede', PASTA .. 'redemoinho', 760, 620)
    scaleObject('barulhoRede', REDE, REDE)
    setProperty('barulhoRede.x', 640 - 760 * REDE / 2)
    setProperty('barulhoRede.y', 350 - 620 * REDE / 2)
    local fundo = {'barulhoCasa1', 'barulhoCasa2', 'barulhoRede'}
    for _, tag in ipairs(fundo) do
        if not string.find(tag, 'Casa', 1, true) then setScrollFactor(tag, 0, 0) end
        setProperty(tag .. '.alpha', 0)
        addLuaSprite(tag, false)
        logoAtras(tag, 'dadGroup')
    end

    makeLuaSprite('barulhoClarao', nil, -50, -50)
    makeGraphic('barulhoClarao', screenWidth + 100, screenHeight + 100, 'D9C2FF')
    setObjectCamera('barulhoClarao', 'hud')
    setProperty('barulhoClarao.alpha', 0)
    addLuaSprite('barulhoClarao', false)

    folha('barulhoBorda', 'borda', 960, 540, 1.36)
    setProperty('barulhoBorda.x', -13)
    setProperty('barulhoBorda.y', -7)
    setProperty('barulhoBorda.alpha', 0)
    setObjectOrder('barulhoBorda', 0)  -- atras do placar, do relogio e da barra

    folha('barulhoTexto', 'texto', 720, 330, 1)
    setProperty('barulhoTexto.alpha', 0)

    for i = 1, MAX_FALSAS do
        folha('falsa' .. i, 'nota_falsa', 150, 150, 1, true)
        setProperty('falsa' .. i .. '.alpha', 0)
        livres[i] = i
    end

    -- a cabeca dele enchendo de agua, e a cara estranha que fica no Overthinking (desenhos do Danii)
    for _, p in ipairs({'placa', 'placa_over'}) do
        makeLuaSprite('barulho_' .. p, PASTA .. p, 0, 0)
        setGraphicSize('barulho_' .. p, 264, 140)
        updateHitbox('barulho_' .. p)
        setObjectCamera('barulho_' .. p, 'hud')
        addLuaSprite('barulho_' .. p, false)
    end
    setProperty('barulho_placa_over.alpha', 0)
    folha('barulho_cabeca', 'cabeca', CAB, CAB, CAB_ESCALA)
    folha('barulho_estranha', 'cabeca_estranha', CAB, CAB, CAB_ESCALA)
    setProperty('barulho_estranha.visible', false)

    -- guarda as notas do jogador, pra nota falsa nunca cair em cima de uma de verdade
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'mustPress') then
            notasBF[#notasBF + 1] = {
                getPropertyFromGroup('unspawnNotes', i, 'strumTime') / 1000,
                getPropertyFromGroup('unspawnNotes', i, 'noteData')
            }
        end
    end
end

local function soma(v)
    if estado ~= 'normal' then return end
    -- antes do pico ela chega perto, mas nao lota
    local teto = (cfg.pico and getSongPosition() / 1000 < cfg.pico) and 88 or 100
    barulho = limita(barulho + v, 0, teto)
end

local function cabeAqui(t, lado)
    for _, n in ipairs(notasBF) do
        local d = math.abs(n[1] - t)
        if d < 0.13 or (d < 0.34 and n[2] == lado) then return false end
    end
    return true
end

local function clarao(forca)
    if flashingLights == false then return end
    setProperty('barulhoClarao.alpha', forca)
    doTweenAlpha('barulhoClaraoT', 'barulhoClarao', 0, 0.45, 'quadOut')
end

local function comecaOver()
    clarao(0.8)
    setProperty('camGame.zoom', getProperty('camGame.zoom') + 0.09)
    setProperty('dad.color', getColorFromHex('A77BFF'))
    -- garante que a casa fica logo atras dos personagens
    for _, tag in ipairs({'barulhoCasa1', 'barulhoCasa2', 'barulhoRede'}) do logoAtras(tag, 'dadGroup') end
    estado, tempoEstado, errosOver, textoT, tremida = 'over', 0, 0, 0, 1
    setVar('kinOver', 1)               -- o relogio pira junto (scripts/relogio.lua)
    local agora = getSongPosition() / 1000
    local passo = 60 / curBpm / 2
    local t = math.ceil((agora + 1.2) / passo) * passo
    local ultimo = -1
    local dif = string.lower(difficultyName or '')
    local respiro = dif == 'easy' and 4 or dif == 'normal' and 2 or 1
    falsas = {}
    while t < agora + DURACAO - 0.3 do
        local lado = getRandomInt(0, 3)
        for k = 0, 3 do
            local l = (lado + k) % 4
            if l ~= ultimo and cabeAqui(t, l) then
                falsas[#falsas + 1] = {t = t, lado = l}
                ultimo = l
                t = t + passo * respiro      -- respiro entre uma e outra
                break
            end
        end
        t = t + passo
    end
end

local function acabaOver()
    setVar('kinOver', 0)
    tempoEstado = 0
    clarao(errosOver < ERROS_MAX and 0.6 or 0.25)
    setProperty('dad.color', getColorFromHex('6E7CD8'))
    if errosOver < ERROS_MAX then
        estado, barulho = 'calma', 0
    else
        estado, barulho = 'normal', 45
    end
end

local function soltaFalsa(f)
    if f.spr then
        setProperty('falsa' .. f.spr .. '.alpha', 0)
        livres[#livres + 1] = f.spr
        f.spr = nil
    end
    f.fim = true
end

function goodNoteHit(id, lado, tipo, segurada)
    if segurada then return end
    soma(-cfg.acerto)
    if estado == 'over' then
        playAnim('dad', SING[lado + 1], true)      -- a voz canta por cima
        setProperty('dad.holdTimer', 0)
    end
end

function opponentNoteHit(id, lado, tipo, segurada)
    if segurada then return end
    local forca = 1
    if cfg.acalma > 0 then forca = limita(1 - getSongPosition() / 1000 / cfg.acalma, 0.15, 1) end
    soma(cfg.voz * forca)
    tremida = math.max(tremida, 0.25)
end

local function errou(v)
    soma(v)
    errosOver = errosOver + 1
    tremida = 1
end

function noteMiss(id, lado, tipo, segurada)
    if not segurada then errou(cfg.erro) end
end

function noteMissPress(lado)
    errou(cfg.erro)
end

function onKeyPress(lado)
    if estado ~= 'over' then return end
    local agora = getSongPosition() / 1000
    for _, f in ipairs(falsas) do
        if not f.fim and f.lado == lado and math.abs(f.t - agora) < FALSA_JANELA then
            soltaFalsa(f)
            errou(FALSA_ERRO)
            return
        end
    end
end

local function moveFalsas(agora, quadro)
    local vel = 450 * getProperty('songSpeed') * (downscroll and -1 or 1)
    for _, f in ipairs(falsas) do
        local falta = f.t - agora
        if not f.fim and math.abs(falta * vel) < 700 then
            if not f.spr and #livres > 0 then f.spr = table.remove(livres) end
            if f.spr then
                local tag = 'falsa' .. f.spr
                local g = f.lado + 4
                local cx = getPropertyFromGroup('strumLineNotes', g, 'x') + getPropertyFromGroup('strumLineNotes', g, 'width') / 2
                local cy = getPropertyFromGroup('strumLineNotes', g, 'y') + getPropertyFromGroup('strumLineNotes', g, 'height') / 2
                setProperty(tag .. '.x', cx - 75 + math.sin(tempo * 9 + f.t * 5) * 5)
                setProperty(tag .. '.y', cy - 75 + falta * vel)
                setProperty(tag .. '.animation.frameIndex', f.lado + 4 * (quadro % 2))
                -- meio apagada, e some ao passar da seta
                setProperty(tag .. '.alpha', 0.96 * limita(1 + falta * 6, 0, 1))
            end
        end
        if not f.fim and falta < -0.17 then soltaFalsa(f) end
    end
end

function onUpdatePost(elapsed)
    tempo = tempo + elapsed
    tempoEstado = tempoEstado + elapsed
    tremida = tremida * math.exp(-elapsed * 5)
    local agora = getSongPosition() / 1000
    local quadro = math.floor(tempo * BOIL)

    if estado == 'normal' and cfg.pico and agora < cfg.pico and agora > cfg.pico - SOBE then
        barulho = math.max(barulho, 100 * (1 - (cfg.pico - agora) / SOBE))
    elseif estado == 'normal' and cfg.pico and agora >= cfg.pico and not jaFoi then
        barulho = 100
    end
    if estado == 'normal' and barulho >= 100 and (not cfg.pico or agora >= cfg.pico) then
        jaFoi = true
        comecaOver()
    end
    if estado == 'over' and tempoEstado >= DURACAO then
        for _, f in ipairs(falsas) do if not f.fim then soltaFalsa(f) end end
        acabaOver()
    end
    if estado == 'calma' and tempoEstado >= CALMA then estado = 'normal' end

    -- no Overthinking ele fica submerso; quando aguenta, a agua escorre rapido
    local alvo = estado == 'over' and 100 or barulho
    mostrado = chega(mostrado, alvo, estado == 'calma' and 5 or 6, elapsed)
    local u = mostrado / 100

    -- cabeca
    if agora > (downscroll and 0 or 4.6) then entrada = math.min(1, entrada + elapsed / 0.5) end
    local e = entrada - 1               -- entra pulando pela esquerda, igual a do Danii
    local fora = -280 + 280 * (1 + 2.7 * e * e * e + 1.7 * e * e)
    local sac = (estado == 'over' and 3 or 0) + tremida * 7 + math.max(0, u - 0.6) * 4
    local hx = CAB_X + fora + math.sin(tempo * 47) * sac
    local hy = CAB_Y + painelY + math.cos(tempo * 39) * sac * 0.7
    -- antes de lotar a cara estranha pisca por um instante
    local estranha = estado == 'over' or (estado == 'normal' and u > 0.72 and tempo % 1.35 < 0.09)
    setProperty('barulho_cabeca.visible', not estranha)
    setProperty('barulho_estranha.visible', estranha)
    local tam = CAB_ESCALA * (1 + 0.08 * u + (estado == 'over' and 0.22 * math.exp(-tempoEstado * 7) + batida * 0.03 or 0))
    for _, tag in ipairs({'barulho_cabeca', 'barulho_estranha'}) do
        setProperty(tag .. '.x', hx - CAB * CAB_ESCALA / 2)
        setProperty(tag .. '.y', hy - CAB * CAB_ESCALA / 2)
        setProperty(tag .. '.angle', CAB_GIRO + math.sin(tempo * 1.3) * 1.5)
        setProperty(tag .. '.scale.x', tam)
        setProperty(tag .. '.scale.y', tam)
    end
    for _, p in ipairs({'barulho_placa', 'barulho_placa_over'}) do
        setProperty(p .. '.x', fora)
        setProperty(p .. '.y', PLACA_Y + painelY)
    end
    setProperty('barulho_placa_over.alpha', over)
    local nivel = limita(math.floor(u * (NIVEIS - 1) + 0.5), 0, NIVEIS - 1)
    setProperty('barulho_cabeca.animation.frameIndex', nivel * 8 + math.floor(tempo * 9) % 8)
    setProperty('barulho_estranha.animation.frameIndex', math.floor(tempo * 11) % ESTRANHA)

    -- casa em tinta: entra rapido, e quando ele aguenta o rabisco abre e some
    over = chega(over, estado == 'over' and 1 or 0, estado == 'over' and 9 or 2.6, elapsed)
    batida = batida * math.exp(-elapsed * 6)
    local some = estado == 'over' and 0 or 1 - over
    local copia = math.floor(tempo * 6) % 2
    setProperty('barulhoCasa1.alpha', over)
    setProperty('barulhoCasa2.alpha', copia == 1 and over or 0)
    setProperty('barulhoRede.alpha', over * 0.9)
    setProperty('barulhoRede.animation.frameIndex', math.floor(tempo * 7) % 4)
    setProperty('barulhoRede.scale.x', REDE * (1 + batida * 0.05 + some * 0.5))
    setProperty('barulhoRede.scale.y', REDE * (1 + batida * 0.05 + some * 0.5))

    -- borda, setas tremendo e a voz ficando mais nitida
    setProperty('barulhoBorda.animation.frameIndex', math.floor(tempo * 8) % 3)
    setProperty('barulhoBorda.alpha', math.max(over, limita((u - 0.45) / 0.55, 0, 1) * 0.75))
    local bs = 1.36 * (1.16 - 0.16 * math.max(over, u) - batida * 0.025)
    setProperty('barulhoBorda.scale.x', bs)
    setProperty('barulhoBorda.scale.y', bs)
    local tr = limita((u - 0.45) / 0.55, 0, 1) * (estado == 'over' and 4.5 or 2.5)
    for i = 0, 3 do
        setPropertyFromGroup('strumLineNotes', i + 4, 'x', _G['defaultPlayerStrumX' .. i] + math.sin(tempo * 31 + i * 1.9) * tr)
    end

    local calma = estado == 'calma' and limita(math.min(tempoEstado, CALMA - tempoEstado) / 1.2, 0, 1) or 0
    dadAlpha = chega(dadAlpha, estado == 'over' and 1 or (estado == 'calma' and tempoEstado < CALMA - 1) and 0 or 0.42 + 0.45 * u, 3, elapsed)
    perto = chega(perto, estado == 'over' and 1 or 0, 2.5, elapsed)
    setProperty('dad.alpha', dadAlpha)
    setProperty('dad.x', dadX + perto * 175 + math.sin(tempo * 43) * perto * 3)
    setProperty('barulhoCalma.alpha', calma * 0.24)
    if estado == 'calma' then
        if not alphaSetas then
            alphaSetas = {}
            for i = 0, 3 do alphaSetas[i] = getPropertyFromGroup('strumLineNotes', i, 'alpha') end
        end
        for i = 0, 3 do setPropertyFromGroup('strumLineNotes', i, 'alpha', alphaSetas[i] * (1 - calma * 0.8)) end
    elseif alphaSetas then
        for i = 0, 3 do setPropertyFromGroup('strumLineNotes', i, 'alpha', alphaSetas[i]) end
        alphaSetas = nil
    end

    if estado == 'over' then moveFalsas(agora, quadro) end

    -- texto: as letras batem uma atras da outra, treme um pouco e cai
    if textoT >= 0 then
        textoT = textoT + elapsed
        local k = limita((textoT - 1.4) / 0.5, 0, 1)
        k = k * k
        local s = 0.94 + batida * 0.05 + 0.22 * math.exp(-math.max(0, textoT - 0.24) * 11)
        local treme = textoT < 0.3 and 0 or (1 - k)
        setProperty('barulhoTexto.scale.x', s)
        setProperty('barulhoTexto.scale.y', s)
        setProperty('barulhoTexto.x', 280 + math.sin(tempo * 51) * 3 * treme)
        setProperty('barulhoTexto.y', 195 + 480 * k + math.cos(tempo * 44) * 2.5 * treme)
        setProperty('barulhoTexto.angle', -9 * k)
        setProperty('barulhoTexto.animation.frameIndex', textoT < 0.30 and math.min(5, math.floor(textoT / 0.05)) or 6 + quadro % 3)
        setProperty('barulhoTexto.alpha', limita((TEXTO_FIM - textoT) / 0.3, 0, 1))
        if textoT > TEXTO_FIM then textoT = -1 end
    end
end

function onBeatHit()
    if estado == 'over' then batida = 1 end
end
