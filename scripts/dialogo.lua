-- Diálogos / cutscenes - Vs Tríade Estrela
-- Lê as falas de mods/SEUMOD/data/falas.lua

-- CONFIG
local ARQUIVO_FALAS = 'data/falas.lua'
local PASTA         = 'dialogo/'          -- images/dialogo/
local FONTE         = 'New Super Mario Font Galaxy.ttf'
local SOM_FALA      = 'clickText'                  -- '' pra desligar
local VELOCIDADE    = 0.03                -- usado quando a fala não tem "d"
local PODE_PULAR    = true                -- ESC pula a sequência inteira

-- imagem de cada personagem (dentro de images/, sem .png). O Kin ainda não tem.
local ARTES = {
    danii = 'characters/danii-dialogue',
    joao  = 'dialogue/joao-dialogue',
    jade  = 'dialogue/jade-dialogue',
}
-- expressoes dos retratos novos. A primeira e a normal; na fala: exp = "zoando".
-- quem nao ta aqui ainda usa o retrato antigo, com uma animacao so ('idle')
local EXPRESSOES = {
    joao = {'serio', 'indignado', 'zoando'},
}
local FPS_EXPRESSAO = 8
local PERSONAGENS       = {'danii', 'joao', 'jade'}
local ESCALA_PERSONAGEM = 0.5
local POSICOES = {
    danii = {x = 60,  y = -200},
    joao  = {x = 635, y = -200},
    jade  = {x = 660, y = -200},
}

-- true = a seção anda sozinha pelo tempo (t/d); false = avança com Enter/Espaço
local AUTO = {cutscene = true, dialogo = false}

local INCLUIR_OPCIONAIS     = true
local FINAL_NO_FIM_DA_FESTA = true
local SFX_INTERVALO         = 1.2
local PAUSA_MINIMA_ESCONDER = 0.25

local june = {img = PASTA .. 'caixa2_june', corTexto = '5A3C14'}
local CAIXAS = {
    casa       = {img = PASTA .. 'caixa2_casa',    corTexto = '33422F'},
    june       = june,
    june_party = june,
    carro      = {img = PASTA .. 'caixa2_carro',   corTexto = '213650'},
    varanda    = {img = PASTA .. 'caixa2_varanda', corTexto = '5E2E26'},
}

-- plaquinha do nome: cor de cada um (Danii na esquerda, o resto na direita)
local PLACAS = {
    danii = {img = PASTA .. 'placa_danii', corNome = '17210A', x = 150},
    kin   = {img = PASTA .. 'placa_kin',   corNome = 'FFFFFF', x = 150},
    joao  = {img = PASTA .. 'placa_joao',  corNome = 'FFFFFF', x = 150},
    jade  = {img = PASTA .. 'placa_jade',  corNome = '10202C', x = 150},
}

-- posições da interface (tela 1280x720)
local CAIXA_Y, PLACA_Y, NOME_Y, TEXTO_Y, BOTAO_X, BOTAO_Y = 440, 418, 437, 506, 1055, 618

-- Quais seções tocam em qual música (nome da pasta da música, minúsculo).
-- 'inicio' = antes da contagem | 'fim' = depois da música
local SEQUENCIAS = {
    ['tutorialdanii'] = {               -- em casa, antes de sair
        inicio = {'casa'},
        fim = {'saida'},
    },
    ['back-seat'] = {                   -- no carro, ate chegar na festa ('estrada' virou a bronca no meio da musica)
        inicio = {'carro1', 'carro2'},
        fim = {'chegada'},
    },
    ['last-drink'] = {                  -- o Joao chama o Danii pra mesa
        inicio = {'bar'},
    },
    ['one-more-thing'] = {              -- fim da festa
        fim = {'final'},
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

local TAGS = {'dlgCaixa', 'dlgPlaca', 'dlgNome', 'dlgTexto', 'dlgBtn'}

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
        makeAnimatedLuaSprite(tag, ARTES[nome], pos.x, pos.y)
        if EXPRESSOES[nome] then
            for _, e in ipairs(EXPRESSOES[nome]) do addAnimationByPrefix(tag, e, e, FPS_EXPRESSAO, true) end
        else
            addAnimationByPrefix(tag, 'idle', 'idle', 24, true)
        end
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
    if not ARTES[nome] then return end
    local tag = 'dlgPers_' .. nome
    if not getProperty(tag .. '.exists') then return end
    setProperty(tag .. '.visible', true)
    setProperty(tag .. '.alpha', 1)
    setProperty(tag .. '.y', POSICOES[nome].y + 40)
    doTweenY('dlgPulaPers', tag, POSICOES[nome].y, 0.25, 'backOut')
    personagemAtivo = nome
end

local function expressao(l)
    local lista = EXPRESSOES[l.quem]
    if not lista then return 'idle' end
    for _, e in ipairs(lista) do
        if e == l.exp then return e end
    end
    return lista[1]
end

-- mexe enquanto fala, para quando termina
local function atualizarAnimacao()
    if not personagemAtivo or not linhaAtual then return end
    local anim = digitando and 'fala' or 'para'
    if anim == animAtiva then return end
    animAtiva = anim
    local tag = 'dlgPers_' .. personagemAtivo
    if digitando then
        playAnim(tag, expressao(linhaAtual), true)
    else
        setProperty(tag .. '.animation.curAnim.paused', true)
    end
end

local function criarUI()
    BX = (screenWidth - LARGURA_CAIXA) / 2
    BY = screenHeight - ALTURA_CAIXA - 10

    criarPersonagens()

    makeLuaSprite('dlgCaixa', CAIXAS.casa.img, BX - 20, CAIXA_Y)
    setObjectCamera('dlgCaixa', 'camOther')
    setProperty('dlgCaixa.alpha', 0)
    addLuaSprite('dlgCaixa', true)

    makeLuaSprite('dlgPlaca', PLACAS.danii.img, PLACAS.danii.x, PLACA_Y)
    setObjectCamera('dlgPlaca', 'camOther')
    setProperty('dlgPlaca.alpha', 0)
    addLuaSprite('dlgPlaca', true)

    makeLuaText('dlgNome', '', 264, PLACAS.danii.x + 14, NOME_Y)
    configurarTexto('dlgNome', 42, 'center')
    addLuaText('dlgNome')

    makeLuaText('dlgTexto', '', 850, BX + 60, TEXTO_Y)
    configurarTexto('dlgTexto', 32, 'left')
    addLuaText('dlgTexto')

    makeLuaSprite('dlgBtn', PASTA .. 'btn_a', BOTAO_X, BOTAO_Y)
    setObjectCamera('dlgBtn', 'camOther')
    addLuaSprite('dlgBtn', true)
end

local function apertouA()
    return keyJustPressed('accept') or mouseClicked('left')
end

local function setVisivel(v)
    setProperty('dlgCaixa.visible', v)
    setProperty('dlgPlaca.visible', v)
    setProperty('dlgNome.visible', v)
    setProperty('dlgTexto.visible', v)
    if not v then
        setProperty('dlgBtn.visible', false)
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
    setTextColor('dlgTexto', cfg.corTexto)

    local placa = PLACAS[l.quem] or PLACAS.danii
    loadGraphic('dlgPlaca', placa.img)
    setProperty('dlgPlaca.x', placa.x)
    setProperty('dlgNome.x', placa.x + 14)
    setTextColor('dlgNome', placa.corNome)

    -- quem começa a falar dá um pulinho (retrato e plaquinha)
    if l.quem ~= personagemAtivo then
        setProperty('dlgPlaca.y', PLACA_Y + 16)
        doTweenY('dlgPulaPlaca', 'dlgPlaca', PLACA_Y, 0.2, 'backOut')
        setProperty('dlgNome.y', NOME_Y + 16)
        doTweenY('dlgPulaNome', 'dlgNome', NOME_Y, 0.2, 'backOut')
    end
    if l.grito then cameraShake('camOther', 0.012, 0.35) end

    linhaAtual = l
    mostrarPersonagem(l.quem)
    if personagemAtivo then playAnim('dlgPers_' .. personagemAtivo, expressao(l), true) end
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
    setProperty('dlgBtn.visible', false)
end

local function terminarLinhaAgora()
    nChars = #chars
    setTextString('dlgTexto', table.concat(chars))
    digitando = false
    if not modoAuto then setProperty('dlgBtn.visible', true) end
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
    doTweenAlpha('dlgEntradaPlaca', 'dlgPlaca', 1, 0.25, 'linear')

    -- a caixa entra pulando
    setProperty('dlgCaixa.y', CAIXA_Y + 70)
    doTweenY('dlgSobeCaixa', 'dlgCaixa', CAIXA_Y, 0.3, 'backOut')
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
    -- so no modo historia; no freeplay a musica comeca direto
    if not isStoryMode or not (pegarSequencia('inicio') or pegarSequencia('fim')) then return end
    FALAS = carregarFalas()
    if not FALAS then setVar('dialogoFim', 1) end
end

function onStartCountdown()
    if FALAS and not feitoInicio and not seenCutscene and pegarSequencia('inicio') then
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
            if checkFileExists('sounds/' .. s.nome .. '.ogg') then playSound(s.nome, 1) end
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
            if not modoAuto then setProperty('dlgBtn.visible', true) end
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
            setProperty('dlgBtn.y', BOTAO_Y + 4 * math.sin(tempo * 7))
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
        removeLuaSprite('dlgPlaca', true)
        removeLuaSprite('dlgBtn', true)
        removerPersonagens()
        ativo = false
        fechando = false
        if fase == 'inicio' then
            startCountdown()
        else
            setVar('dialogoFim', 1)       -- libera os creditos (data/one-more-thing/creditos.lua)
            endSong()
        end
    end
end