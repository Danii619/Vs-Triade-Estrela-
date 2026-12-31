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

-- silhueta de cada lugar, no canto da caixa: images/dialogo/lugar_<nome>.png (branca, pintada na cor de quem fala)
-- x, y e quanto balanca (graus); a bandeirinha balanca presa em cima
local june = {img = 'lugar_june', x = 1046, y = 461, balanca = 3, presa = true}
local CAIXAS = {
    casa       = {img = 'lugar_casa',    x = 1038, y = 483, balanca = 0},
    june       = june,
    june_party = june,
    carro      = {img = 'lugar_carro',   x = 1041, y = 478, balanca = 1.5},
    varanda    = {img = 'lugar_varanda', x = 1029, y = 473, balanca = 0},
}

-- quem fala: caixa_<nome>, nome_<nome> e seta_<nome>. cor = a da silhueta; x, y = onde fica o nome
local PLACAS = {
    danii = {cor = 'A98FFF', x = 162, y = 418},
    kin   = {cor = '86C95A', x = 162, y = 418},
    joao  = {cor = 'B9D85A', x = 161, y = 400},
    jade  = {cor = '8FD0FF', x = 161, y = 418},
}
local COR_TEXTO = 'F6F3FB'
local ESCURO = 0.42                    -- quanto o fundo escurece na conversa

-- posições da interface (tela 1280x720)
local CAIXA_X, CAIXA_Y = 124, 438
local TEXTO_X, TEXTO_Y, TEXTO_LARGURA = 206, 516, 810
local BOTAO_X, BOTAO_Y = 1076, 619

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

local TAGS = {'dlgFundo', 'dlgCaixa', 'dlgLugar', 'dlgNome', 'dlgTexto', 'dlgBtn'}
local lugarAtual = CAIXAS.casa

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
    lugarAtual = CAIXAS.casa
    makeLuaSprite('dlgFundo', nil, 0, 0)
    makeGraphic('dlgFundo', screenWidth, screenHeight, '0B0913')
    setObjectCamera('dlgFundo', 'camOther')
    setProperty('dlgFundo.alpha', 0)
    addLuaSprite('dlgFundo', true)

    criarPersonagens()

    for _, t in ipairs({
        {'dlgCaixa', 'caixa_danii', CAIXA_X, CAIXA_Y},
        {'dlgLugar', CAIXAS.casa.img, CAIXAS.casa.x, CAIXAS.casa.y},
        {'dlgNome', 'nome_danii', PLACAS.danii.x, PLACAS.danii.y},
        {'dlgBtn', 'seta_danii', BOTAO_X, BOTAO_Y},
    }) do
        makeLuaSprite(t[1], PASTA .. t[2], t[3], t[4])
        setObjectCamera(t[1], 'camOther')
        setProperty(t[1] .. '.alpha', 0)
        addLuaSprite(t[1], true)
    end

    makeLuaText('dlgTexto', '', TEXTO_LARGURA, TEXTO_X, TEXTO_Y)
    configurarTexto('dlgTexto', 32, 'left')
    setTextColor('dlgTexto', COR_TEXTO)
    addLuaText('dlgTexto')
end

local function apertouA()
    return keyJustPressed('accept') or mouseClicked('left')
end

local function setVisivel(v)
    setProperty('dlgCaixa.visible', v)
    setProperty('dlgLugar.visible', v)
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
    local quem = PLACAS[l.quem] and l.quem or 'danii'
    local placa = PLACAS[quem]
    loadGraphic('dlgCaixa', PASTA .. 'caixa_' .. quem)
    loadGraphic('dlgNome', PASTA .. 'nome_' .. quem)
    loadGraphic('dlgBtn', PASTA .. 'seta_' .. quem)
    setProperty('dlgNome.x', placa.x)
    if cfg ~= lugarAtual then
        lugarAtual = cfg
        loadGraphic('dlgLugar', PASTA .. cfg.img)
        setProperty('dlgLugar.x', cfg.x)
        setProperty('dlgLugar.y', cfg.y)
        setProperty('dlgLugar.angle', 0)
        setProperty('dlgLugar.origin.x', getProperty('dlgLugar.width') / 2)
        setProperty('dlgLugar.origin.y', cfg.presa and 0 or getProperty('dlgLugar.height') / 2)
    end
    setProperty('dlgLugar.color', getColorFromHex(placa.cor))

    -- quem começa a falar dá um pulinho (retrato e nome)
    if l.quem ~= personagemAtivo then
        setProperty('dlgNome.y', placa.y + 16)
        doTweenY('dlgPulaNome', 'dlgNome', placa.y, 0.2, 'backOut')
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
    doTweenAlpha('dlgEntradaLugar', 'dlgLugar', 1, 0.25, 'linear')
    doTweenAlpha('dlgEntradaBtn',   'dlgBtn',   1, 0.25, 'linear')
    doTweenAlpha('dlgEntradaFundo', 'dlgFundo', ESCURO, 0.25, 'linear')

    -- a caixa entra pulando
    setProperty('dlgCaixa.y', CAIXA_Y + 70)
    doTweenY('dlgSobeCaixa', 'dlgCaixa', CAIXA_Y, 0.3, 'backOut')
    setProperty('dlgLugar.y', lugarAtual.y + 70)
    doTweenY('dlgSobeLugar', 'dlgLugar', lugarAtual.y, 0.3, 'backOut')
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
    setProperty('dlgLugar.angle', lugarAtual.balanca * math.sin(tempo * 2.4))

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
        removeLuaSprite('dlgNome', true)
        removeLuaSprite('dlgFundo', true)
        removeLuaText('dlgTexto', true)
        removeLuaSprite('dlgLugar', true)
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