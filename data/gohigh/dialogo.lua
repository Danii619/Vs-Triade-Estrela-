-- Diálogos / cutscenes - Vs Tríade Estrela
-- Lê as falas de mods/SEUMOD/data/falas.lua

-- CONFIG
local ARQUIVO_FALAS = 'data/falas.lua'
local PASTA         = 'dialogo/'          -- images/dialogo/
local FONTE         = 'DejaVuSans-Bold.ttf'
local SOM_FALA      = ''                  -- '' pra desligar
local VELOCIDADE    = 0.03                -- usado quando a fala não tem "d"
local PODE_PULAR    = true                -- ESC pula a sequência inteira

local PASTA_PERSONAGENS = 'dialogo/personagens/'   -- images/dialogo/personagens/
local SUFIXO_PERSONAGEM = '-dialogue'              -- danii-dialogue.png / .xml
local PERSONAGENS       = {'danii', 'kin', 'joao', 'jade'}
local ESCALA_PERSONAGEM = 1
local POSICOES = {
    danii = {x = 60,  y = 40},
    kin   = {x = 360, y = 40},
    joao  = {x = 660, y = 40},
    jade  = {x = 960, y = 40},
}

-- true = a seção anda sozinha pelo tempo (t/d); false = avança com Enter/Espaço
local AUTO = {cutscene = true, dialogo = false}

local INCLUIR_OPCIONAIS     = true
local FINAL_NO_FIM_DA_FESTA = true
local SFX_INTERVALO         = 1.2
local PAUSA_MINIMA_ESCONDER = 0.25

local june = {img = PASTA .. 'caixa_june', corNome = '5A3C14', corTexto = '5A3C14', corSeta = 'DCAA46'}
local CAIXAS = {
    casa       = {img = PASTA .. 'caixa_casa',    corNome = 'FFFFFF', corTexto = '3A4A38', corSeta = '78A076'},
    june       = june,
    june_party = june,
    carro      = {img = PASTA .. 'caixa_carro',   corNome = 'FFFFFF', corTexto = '2E4560', corSeta = '6496C8'},
    varanda    = {img = PASTA .. 'caixa_varanda', corNome = 'FFFFFF', corTexto = '6E3C32', corSeta = 'E18C73'},
}

-- Quais seções tocam em qual música (nome da pasta da música, minúsculo).
-- 'inicio' = antes da contagem | 'fim' = depois da música
local SEQUENCIAS = {
    ['gohigh'] = {
        inicio = {'casa', 'saida'},
        fim = {'carro1', 'carro2', 'estrada', 'chegada', 'final'},
    },
}

-- Coisas que rodam quando a seção começa (shake, sons, etc.)
local EVENTOS = {
    estrada = function() cameraShake('camGame', 0.01, 0.5) end,
}

-- LAYOUT (caixa de 1000x240)
local LARGURA_CAIXA, ALTURA_CAIXA = 1000, 240
local BX, BY = 0, 0

-- ESTADO
local FALAS = nil
local seq, secaoIdx, fase = {}, 0, 'inicio'
local feitoInicio, feitoFim = false, false
local ativo, fechando = false, false
local sec, entradas, indice, caixaSecao = nil, {}, 0, 'casa'
local chars, nChars, acc, vel = {}, 0, 0, VELOCIDADE
local digitando, escondido, modoAuto = false, false, false
local tempo, abriuEm, relogio = 0, 0, 0
local sfxFila = {}
local linhaAtual = nil
local personagemAtivo, animAtiva = nil, nil
local esperandoA, esperaDesde = false, 0

local TAGS = {'dlgCaixa', 'dlgNome', 'dlgTexto', 'dlgSeta'}

-- UTIL
local function quebrarUtf8(s)
    local t = {}
    for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
        t[#t + 1] = c
    end
    return t
end

local function carregarFalas()
    local txt = getTextFromFile(ARQUIVO_FALAS)
    if not txt or txt == '' then
        debugPrint('[dialogo] não achei ' .. ARQUIVO_FALAS)
        return nil
    end
    local f, err = loadstring(txt)
    if not f then
        debugPrint('[dialogo] erro de sintaxe no falas.lua: ' .. tostring(err))
        return nil
    end
    local ok, res = pcall(f)
    if not ok or type(res) ~= 'table' then
        debugPrint('[dialogo] falas.lua precisa terminar com "return falas"')
        return nil
    end
    return res
end

local function normalizarNome(s)
    return (string.lower(s):gsub('[^%w]', ''))
end

local function pegarSequencia(qual)
    local alvo = normalizarNome(songName)
    for chave, s in pairs(SEQUENCIAS) do
        if normalizarNome(chave) == alvo and s[qual] and #s[qual] > 0 then
            return s[qual]
        end
    end
    return nil
end

-- Monta a linha do tempo da seção. Os vãos entre falas vêm dos "t" do áudio;
-- falas sem "t" (gravar) entram em sequência, usando só o "d".
local function montarEntradas(s)
    local lista, cursor = {}, 0
    local tPrev, dPrev = nil, nil
    for _, l in ipairs(s.linhas or {}) do
        local entra = true
        if l.opc and not INCLUIR_OPCIONAIS then entra = false end
        if l.cond and not FINAL_NO_FIM_DA_FESTA then entra = false end
        if entra then
            local d = l.d or 2
            if l.t and tPrev then
                local pausa = l.t - (tPrev + dPrev)
                if pausa > 0 then cursor = cursor + pausa end
            end
            lista[#lista + 1] = {linha = l, ini = cursor, fim = cursor + d}
            cursor = cursor + d
            if l.t then tPrev, dPrev = l.t, d end
        end
    end
    return lista
end

local function configurarTexto(tag, tamanho, alinhamento)
    setTextFont(tag, FONTE)
    setTextSize(tag, tamanho)
    setTextBorder(tag, 0, '000000')
    setTextAlignment(tag, alinhamento)
    setObjectCamera(tag, 'camOther')
    setProperty(tag .. '.alpha', 0)
end

-- PERSONAGENS (sprites atrás da caixa, na frente do palco)
local function criarPersonagens()
    for _, nome in ipairs(PERSONAGENS) do
        local tag = 'dlgPers_' .. nome
        local pos = POSICOES[nome]
        makeAnimatedLuaSprite(tag, PASTA_PERSONAGENS .. nome .. SUFIXO_PERSONAGEM, pos.x, pos.y)
        addAnimationByPrefix(tag, 'idle', 'idle', 24, true)
        addAnimationByPrefix(tag, 'talking', 'talking', 24, true)
        addAnimationByPrefix(tag, 'angry', 'angry', 24, true)
        scaleObject(tag, ESCALA_PERSONAGEM, ESCALA_PERSONAGEM)
        setObjectCamera(tag, 'camOther')
        setProperty(tag .. '.alpha', 0)
        setProperty(tag .. '.visible', false)
        addLuaSprite(tag, true)
    end
end

local function removerPersonagens()
    for _, nome in ipairs(PERSONAGENS) do
        removeLuaSprite('dlgPers_' .. nome, true)
    end
end

local function esconderPersonagens()
    for _, nome in ipairs(PERSONAGENS) do
        setProperty('dlgPers_' .. nome .. '.visible', false)
    end
    personagemAtivo, animAtiva = nil, nil
end

local function mostrarPersonagem(nome)
    if nome == personagemAtivo then return end
    esconderPersonagens()
    if not nome then return end
    local tag = 'dlgPers_' .. nome
    if not getProperty(tag .. '.exists') then return end
    setProperty(tag .. '.visible', true)
    setProperty(tag .. '.alpha', 1)
    personagemAtivo = nome
end

-- idle/talking/angry. Com l.anim = 'angry' ou 'idle' a animação fica fixa;
-- senão fala enquanto digita e volta pra idle quando termina.
local function atualizarAnimacao()
    if not personagemAtivo or not linhaAtual then return end
    local anim
    if linhaAtual.anim == 'angry' or linhaAtual.anim == 'idle' then
        anim = linhaAtual.anim
    else
        anim = digitando and 'talking' or 'idle'
    end
    if anim ~= animAtiva then
        objectPlayAnimation('dlgPers_' .. personagemAtivo, anim, true)
        animAtiva = anim
    end
end

local function criarUI()
    BX = (screenWidth - LARGURA_CAIXA) / 2
    BY = screenHeight - ALTURA_CAIXA - 10

    criarPersonagens()

    makeLuaSprite('dlgCaixa', CAIXAS.casa.img, BX, BY)
    setObjectCamera('dlgCaixa', 'camOther')
    setProperty('dlgCaixa.alpha', 0)
    addLuaSprite('dlgCaixa', true)

    makeLuaText('dlgNome', '', 264, BX + 56, BY + 14)
    configurarTexto('dlgNome', 28, 'center')
    addLuaText('dlgNome')

    makeLuaText('dlgTexto', '', 810, BX + 80, BY + 78)
    configurarTexto('dlgTexto', 28, 'left')
    addLuaText('dlgTexto')

    makeLuaText('dlgSeta', '▼', 40, BX + 900, BY + 158)
    configurarTexto('dlgSeta', 24, 'center')
    setProperty('dlgSeta.visible', false)
    addLuaText('dlgSeta')

    makeLuaSprite('dlgBtnA', '', screenWidth - 170, 40)
    makeGraphic('dlgBtnA', 120, 120, 'FFFFFF')
    setObjectCamera('dlgBtnA', 'camOther')
    setProperty('dlgBtnA.alpha', 0.5)
    addLuaSprite('dlgBtnA', true)

    makeLuaText('dlgBtnATxt', 'A', 120, screenWidth - 170, 40 + 20)
    configurarTexto('dlgBtnATxt', 56, 'center')
    setProperty('dlgBtnATxt.alpha', 1)
    addLuaText('dlgBtnATxt')
end

local function apertouA()
    return keyJustPressed('accept') or mouseClicked('dlgBtnA')
end

local function setVisivel(v)
    setProperty('dlgCaixa.visible', v)
    setProperty('dlgNome.visible', v)
    setProperty('dlgTexto.visible', v)
    if not v then
        setProperty('dlgSeta.visible', false)
        esconderPersonagens()
    end
    escondido = not v
end

local function mostrarLinha(i)
    local l = entradas[i].linha
    local cfg = CAIXAS[l.caixa or caixaSecao] or CAIXAS.casa

    setVisivel(true)
    loadGraphic('dlgCaixa', cfg.img)
    setTextString('dlgNome', l.nome or '')
    setTextColor('dlgNome', cfg.corNome)
    setTextColor('dlgTexto', cfg.corTexto)
    setTextColor('dlgSeta', cfg.corSeta)

    linhaAtual = l
    mostrarPersonagem(l.quem)
    animAtiva = nil

    stopSound('dlgVoz')
    if l.audio then playSound(l.audio, 1, 'dlgVoz') end

    chars = quebrarUtf8(l.txt or '')
    nChars = 0
    acc = 0
    vel = VELOCIDADE
    if l.d and #chars > 0 then
        vel = math.min(0.06, math.max(0.015, (l.d * 0.8) / #chars))
    end
    digitando = true
    setTextString('dlgTexto', '')
    setProperty('dlgSeta.visible', false)
end

local function terminarLinhaAgora()
    nChars = #chars
    setTextString('dlgTexto', table.concat(chars))
    digitando = false
    if not modoAuto then setProperty('dlgSeta.visible', true) end
end

local function fecharDialogo()
    fechando = true
    for _, t in ipairs(TAGS) do
        doTweenAlpha('dlgSaida_' .. t, t, 0, 0.25, 'linear')
    end
end

local iniciarSecao, terminarSecao

terminarSecao = function()
    if secaoIdx >= #seq then
        fecharDialogo()
    else
        iniciarSecao(secaoIdx + 1)
    end
end

iniciarSecao = function(n)
    secaoIdx = n
    sec = FALAS[seq[n]]
    if not sec then
        debugPrint('[dialogo] seção não encontrada: ' .. tostring(seq[n]))
        return terminarSecao()
    end

    entradas = montarEntradas(sec)
    modoAuto = AUTO[sec.tipo] == true
    if #entradas == 0 and not (modoAuto and sec.duracao) then
        return terminarSecao()
    end

    caixaSecao = sec.caixa or 'casa'
    relogio = 0
    indice = 0
    abriuEm = tempo

    sfxFila = {}
    for i, s in ipairs(sec.sfx or {}) do
        if type(s) == 'table' then
            sfxFila[#sfxFila + 1] = {nome = s.nome, em = s.t or 0, feito = false}
        else
            sfxFila[#sfxFila + 1] = {nome = s, em = (i - 1) * SFX_INTERVALO, feito = false}
        end
    end

    if sec.audio then playSound(sec.audio, 1, 'dlgAudio') end
    local ev = EVENTOS[seq[n]]
    if ev then ev() end

    if modoAuto then
        setVisivel(false)
    else
        indice = 1
        mostrarLinha(1)
    end
end

local function comecarDialogo()
    esperandoA = false
    iniciarSecao(1)

    doTweenAlpha('dlgEntradaCaixa', 'dlgCaixa', 1, 0.25, 'linear')
    doTweenAlpha('dlgEntradaNome',  'dlgNome',  1, 0.25, 'linear')
    doTweenAlpha('dlgEntradaTexto', 'dlgTexto', 1, 0.25, 'linear')
end

local function iniciarDialogo(qual)
    fase = qual
    seq = pegarSequencia(qual)
    ativo = true
    fechando = false
    personagemAtivo, animAtiva, linhaAtual = nil, nil, nil

    criarUI()
    esperandoA = true
    esperaDesde = tempo
end

-- CALLBACKS DO PSYCH
function onCreate()
    FALAS = carregarFalas()
end

function onStartCountdown()
    if FALAS and not feitoInicio and pegarSequencia('inicio') then
        feitoInicio = true
        iniciarDialogo('inicio')
        return Function_Stop
    end
    return Function_Continue
end

function onEndSong()
    if FALAS and not feitoFim and pegarSequencia('fim') then
        feitoFim = true
        iniciarDialogo('fim')
        return Function_Stop
    end
    return Function_Continue
end

function onUpdate(elapsed)
    tempo = tempo + elapsed
    if not ativo or fechando then return end
    relogio = relogio + elapsed

    -- pular tudo
    if PODE_PULAR and tempo - abriuEm > 0.35 and keyJustPressed('back') then
        stopSound('dlgVoz')
        stopSound('dlgAudio')
        fecharDialogo()
        return
    end

    -- espera A pra começar
    if esperandoA then
        if tempo - esperaDesde > 0.25 and apertouA() then
            comecarDialogo()
        end
        return
    end

    -- sfx agendados
    for _, s in ipairs(sfxFila) do
        if not s.feito and relogio >= s.em then
            s.feito = true
            playSound(s.nome, 1)
        end
    end

    -- efeito de digitação
    if digitando then
        acc = acc + elapsed
        local mudou = false
        while acc >= vel and nChars < #chars do
            acc = acc - vel
            nChars = nChars + 1
            mudou = true
            if SOM_FALA ~= '' and nChars % 2 == 0 and chars[nChars] ~= ' ' then
                playSound(SOM_FALA, 0.4)
            end
        end
        if mudou then
            setTextString('dlgTexto', table.concat(chars, '', 1, nChars))
        end
        if nChars >= #chars then
            digitando = false
            if not modoAuto then setProperty('dlgSeta.visible', true) end
        end
    end

    atualizarAnimacao()

    if modoAuto then
        -- anda sozinho pelos tempos
        local atual, prox = entradas[indice], entradas[indice + 1]
        if prox and relogio >= prox.ini then
            indice = indice + 1
            mostrarLinha(indice)
        elseif atual and not escondido and relogio >= atual.fim
               and (not prox or prox.ini - atual.fim > PAUSA_MINIMA_ESCONDER) then
            setVisivel(false)
        end
        if not prox then
            local fim = math.max(atual and atual.fim or 0, sec.duracao or 0)
            if relogio >= fim then terminarSecao() end
        end
    else
        -- avança com Enter/Espaço
        if not digitando then
            setProperty('dlgSeta.alpha', 0.55 + 0.45 * math.sin(tempo * 6))
        end
        if tempo - abriuEm > 0.25 and apertouA() then
            if digitando then
                terminarLinhaAgora()
            else
                indice = indice + 1
                if indice > #entradas then
                    terminarSecao()
                else
                    mostrarLinha(indice)
                end
            end
        end
    end
end

function onTweenCompleted(tag)
    if tag == 'dlgSaida_dlgCaixa' then
        removeLuaSprite('dlgCaixa', true)
        removeLuaText('dlgNome', true)
        removeLuaText('dlgTexto', true)
        removeLuaText('dlgSeta', true)
        removeLuaSprite('dlgBtnA', true)
        removeLuaText('dlgBtnATxt', true)
        removerPersonagens()
        ativo = false
        fechando = false
        if fase == 'inicio' then
            startCountdown()
        else
            endSong()
        end
    end
end