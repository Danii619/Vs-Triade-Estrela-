-- ====================================================================
-- CONFIGURAÇÃO: Tamanhos atualizados para a sua nova barra de 750px
-- ====================================================================
local barWidth = 750   -- Sua largura atualizada para 750
local barHeight = 117  -- Sua altura mantida em 117

-- Vidro por cima da barra: a luz anda e volta junto com a das notas (scripts/notas.lua)
local VIDRO_X, VIDRO_Y = 95, 15        -- onde o vidro começa dentro da barra
local QUADROS = 90
local luzFps = 35
local luzAntes = -1

-- No Star Power a barra doura, e cada lado puxa pra cor do icone dele
local ouro = 0                         -- 0 = cor normal, 1 = dourada ate as pontas
local OURO_ESPERA = 0.16               -- deixa o flash preto passar primeiro
local espera = 0
local OURO_TEMPO = 0.55                -- o dourado sai dos icones e corre ate as pontas

-- pulso: a mesma molinha das setas (scripts/notas.lua), so que bem leve e so as vezes
local PULSO_BATIDAS = 16               -- normal: uma vez a cada 16 batidas
local PULSO_BATIDAS_STAR = 8           -- Star Power: uma vez a cada 8
local PULSO_FORCA, PULSO_STAR = 0.025, 0.04
local PULSO_FIM = 1.0
local pulsoTempo, pulsoForca = 9, 0

-- onda de luz que corre dos icones pras pontas a cada pulso do Star Power
local ONDA_LARGURA = 46
local ONDA_TEMPO = 0.32
local ondaTempo = 9
local OURO_DO_ICONE = {danii = 'danii', kin = 'kin', bf = 'bf', jade = 'bf', joao = 'joao'}

-- Musica com mais de um oponente: o script dela faz setVar('barraOponente', 'jade') e a cor troca.
-- 'trio' = os tres cantando juntos, dourado bem claro
local COR_OPONENTE = {joao = {107, 142, 35}, jade = {92, 178, 255}, kin = {28, 88, 0}, trio = {255, 236, 168}}
local COR_TEMPO = 0.22
local oponente, corDe, corPara, corAgora, corTempo = nil, nil, nil, nil, 9

-- os tres icones juntos: Jade na frente, Kin e Joao atras. ordem de desenho = ordem da lista
local TRIO = {{'kin', -70, 2}, {'joao', 0, 2}, {'jade', -35, -44}}
local TRIO_TAM = 0.68
local trioFeito, trioTempo, puloIcone = false, 0, 0

local function mostrarTrio(sim)
    if sim and not trioFeito then
        trioFeito = true
        for _, q in ipairs(TRIO) do
            local tag = 'iconeTrio_' .. q[1]
            makeLuaSprite(tag, nil, 0, 0)
            loadGraphic(tag, 'icons/icon-' .. q[1], 150, 150)
            setObjectCamera(tag, 'hud')
            addLuaSprite(tag, true)
            setObjectOrder(tag, getObjectOrder('uiGroup'))
        end
    end
    if trioFeito then
        for _, q in ipairs(TRIO) do setProperty('iconeTrio_' .. q[1] .. '.visible', sim) end
    end
    setProperty('iconP2.visible', not sim)
end

local function trocarOponente(elapsed)
    local novo = getVar('barraOponente')
    if novo and novo ~= oponente and COR_OPONENTE[novo] then
        oponente = novo
        corDe, corPara, corTempo = corAgora, COR_OPONENTE[novo], 0
        trioTempo, puloIcone = 0, 0.22
        mostrarTrio(novo == 'trio')
        if novo ~= 'trio' then callMethod('iconP2.changeIcon', {novo}) end
        if novo ~= 'trio' then loadGraphic('ouroEnemy', 'minhaBarraOuro_' .. (OURO_DO_ICONE[novo] or 'danii')) end
    end
    if corPara and corTempo < COR_TEMPO then
        corTempo = corTempo + elapsed
        local k = math.min(1, corTempo / COR_TEMPO)
        corAgora = {}
        for i = 1, 3 do corAgora[i] = math.floor(corDe[i] + (corPara[i] - corDe[i]) * k + 0.5) end
        setProperty('fillEnemy.color', getColorFromHex(string.format('%02x%02x%02x', corAgora[1], corAgora[2], corAgora[3])))
    end
end

local function ouroDe(personagem)
    local icone = string.lower(tostring(getProperty(personagem .. '.healthIcon')))
    return OURO_DO_ICONE[icone] or 'danii'
end

function onBeatHit()
    local star = getVar('starPowerLigado') == 1
    if curBeat % (star and PULSO_BATIDAS_STAR or PULSO_BATIDAS) ~= 0 then return end
    pulsoForca = star and PULSO_STAR or PULSO_FORCA
    pulsoTempo = 0
    if star and ouro >= 1 then ondaTempo = 0 end
end

-- cresce, passa do ponto e balanca ate parar
local function mola(t)
    if t <= 0 then return 0 end
    if t < 0.07 then
        local k = 1 - t / 0.07
        return 1 - k * k
    end
    t = t - 0.07
    return math.exp(-t * 6.5) * math.cos(t * 13)
end

local PARTES = {'barraBG', 'fillEnemy', 'fillPlayer', 'ouroEnemy', 'ouroPlayer', 'ondaEnemy', 'ondaPlayer', 'barraVidro'}

-- o corte da barra roda em Haxe. A funcao e criada uma vez so e depois e chamada a cada quadro
local CORTE = [[
    function cortar(tag, x, largura) {
        var s = game.modchartSprites.get(tag);
        if (s != null) s.clipRect = new flixel.math.FlxRect(x, 0, largura, 117);
    }
]]

local function corte(tag, x, largura)
    runHaxeFunction('cortar', {tag, x, math.max(0, largura)})
end

local ligada = false
local soKin = false                    -- semana do Kin: um icone so, e o lado esquerdo e o barulho
local riscoAntes = -1
local quadrosLuz = {}                  -- qual desenho do vidro em cada quadro da luz

function onCreatePost()
    if getPropertyFromClass('backend.ClientPrefs', 'data.hideHud') then return end
    ligada = true
    soKin = string.find(string.lower(boyfriendName or ''), 'kin', 1, true) ~= nil
    runHaxeCode(CORTE)

    -- 1. Pega as coordenadas X e Y exatas da barra original do jogo
    local originalX = getProperty('healthBar.x')
    local originalY = getProperty('healthBar.y')
    local originalWidth = getProperty('healthBar.width')
    local originalHeight = getProperty('healthBar.height')

    -- Calcula o centro perfeito para a nova barra de 750px de largura
    local targetX = originalX + (originalWidth / 2) - (barWidth / 2)
    local targetY = originalY + (originalHeight / 2) - (barHeight / 2)

    -- 2. Cria o Fundo Personalizado
    makeLuaSprite('barraBG', 'minhaBarraBG', targetX, targetY)
    setObjectCamera('barraBG', 'hud')
    addLuaSprite('barraBG', true)

    -- 3. Cria o Preenchimento do Oponente (Esquerda)
    if soKin then                      -- rabisco no lugar da cor do oponente
        makeLuaSprite('fillEnemy', nil, targetX, targetY)
        loadGraphic('fillEnemy', 'barulho/barra', barWidth, barHeight)
    else
        makeLuaSprite('fillEnemy', 'minhaBarraPreenchimento', targetX, targetY)
    end
    setObjectCamera('fillEnemy', 'hud')
    addLuaSprite('fillEnemy', true)

    -- 4. Cria o Preenchimento do Player (Direita)
    makeLuaSprite('fillPlayer', 'minhaBarraPreenchimento', targetX, targetY)
    setObjectCamera('fillPlayer', 'hud')
    addLuaSprite('fillPlayer', true)

    -- 5. Aplica as cores dos personagens na imagem branca
    local dadColor = getProperty('dad.healthColorArray')
    local bfColor = getProperty('boyfriend.healthColorArray')
    
    corAgora = {dadColor[1], dadColor[2], dadColor[3]}
    local dadHex = string.format('%02x%02x%02x', dadColor[1], dadColor[2], dadColor[3])
    local bfHex = string.format('%02x%02x%02x', bfColor[1], bfColor[2], bfColor[3])
    
    if not soKin then setProperty('fillEnemy.color', getColorFromHex(dadHex)) end
    setProperty('fillPlayer.color', getColorFromHex(bfHex))

    -- Copias douradas por cima, escondidas ate o Star Power
    local ladoE, ladoP = ouroDe('dad'), ouroDe('boyfriend')
    for tag, cor in pairs({ouroEnemy = ladoE, ouroPlayer = ladoP}) do
        makeLuaSprite(tag, 'minhaBarraOuro_' .. cor, targetX, targetY)
        setObjectCamera(tag, 'hud')
        addLuaSprite(tag, true)
        setProperty(tag .. '.visible', false)
    end
    for _, tag in ipairs({'ondaEnemy', 'ondaPlayer'}) do
        makeLuaSprite(tag, 'minhaBarraPreenchimento', targetX, targetY)
        setObjectCamera(tag, 'hud')
        addLuaSprite(tag, true)
        setProperty(tag .. '.visible', false)
    end
    if ladoE == ladoP then             -- mesma cor dos dois lados: escurece o oponente
        setProperty('ouroEnemy.color', getColorFromHex('a0a0a0'))
    end

    -- Vidro: brilho, fio de dentro e os riscos de luz
    makeLuaSprite('barraVidro', nil, targetX + VIDRO_X, targetY + VIDRO_Y)
    loadGraphic('barraVidro', 'minhaBarraVidro', 560, 92)
    for i = 0, 27 do quadrosLuz[#quadrosLuz + 1] = math.floor(i / 2) end      -- vai
    for i = 1, 10 do quadrosLuz[#quadrosLuz + 1] = 13 end                     -- para
    for i = 26, 1, -1 do quadrosLuz[#quadrosLuz + 1] = math.floor(i / 2) end  -- volta
    for i = 1, 26 do quadrosLuz[#quadrosLuz + 1] = 0 end                      -- para
    local volta = crochet / 1000 * 4
    while volta < 1.9 do volta = volta * 2 end
    luzFps = QUADROS / volta
    setObjectCamera('barraVidro', 'hud')
    addLuaSprite('barraVidro', true)

    -- 6. Organiza as camadas da HUD: a barra logo atras do grupo que tem os icones,
    -- e assim as notas sempre passam por cima dela
    for _, tag in ipairs(PARTES) do
        setObjectOrder(tag, getObjectOrder('uiGroup'))
    end

    -- 7. Esconde a barra nativa do FNF
    setProperty('healthBar.visible', false)
    setProperty('healthBarBG.visible', false)
    if soKin then setProperty('iconP2.visible', false) end
end

function onUpdatePost(elapsed)
    if not ligada then return end

    local luz = math.floor(getSongPosition() / 1000 * luzFps) % QUADROS
    if luz ~= luzAntes then
        luzAntes = luz
        setProperty('barraVidro.animation.frameIndex', quadrosLuz[luz + 1] or 0)
    end

    if soKin then                      -- o rabisco treme, 8 desenhos por segundo
        local risco = math.floor(getSongPosition() / 125) % 3
        if risco ~= riscoAntes then
            riscoAntes = risco
            setProperty('fillEnemy.animation.frameIndex', risco)
        end
    end

    trocarOponente(elapsed)

    if pulsoTempo < PULSO_FIM then
        pulsoTempo = pulsoTempo + elapsed
        local sx, sy = 1, 1
        if pulsoTempo < PULSO_FIM then     -- estica pra cima e depois pros lados
            sx = 1 + pulsoForca * 0.45 * mola(pulsoTempo - 0.045)
            sy = 1 + pulsoForca * 1.7 * mola(pulsoTempo)
        end
        for _, tag in ipairs(PARTES) do
            setProperty(tag .. '.scale.x', sx)
            setProperty(tag .. '.scale.y', sy)
        end
    end

    local alvo = getVar('starPowerLigado') == 1 and 1 or 0
    local correndo = ouro ~= alvo
    if not correndo then
        espera = OURO_ESPERA
    elseif espera > 0 then
        espera = espera - elapsed
        correndo = false
    end
    if correndo then
        local passo = elapsed / OURO_TEMPO
        ouro = alvo > ouro and math.min(alvo, ouro + passo) or math.max(alvo, ouro - passo)
        setProperty('ouroEnemy.visible', ouro > 0)
        setProperty('ouroPlayer.visible', ouro > 0)
        ondaTempo = 9
    end
    -- com os tres juntos o lado deles fica no dourado claro, sem o do Star Power por cima
    if oponente then setProperty('ouroEnemy.visible', ouro > 0 and oponente ~= 'trio') end
    ondaTempo = ondaTempo + elapsed

    -- Lógica de porcentagem de vida baseada nos 750 pixels
    local healthPercent = getProperty('health') / 2
    local splitPoint = barWidth * (1 - healthPercent)

    -- ate onde o dourado chegou, e onde a luz ta passando
    local alcance = barWidth * (1 - (1 - ouro) * (1 - ouro))
    local onda, brilho = -1, 0
    if correndo and ouro > 0 then
        onda, brilho = alcance, 0.9
    elseif ouro >= 1 and ondaTempo < ONDA_TEMPO then
        local k = ondaTempo / ONDA_TEMPO
        onda, brilho = barWidth * 0.75 * k, 0.35 * (1 - k)
    end
    setProperty('ondaEnemy.visible', brilho > 0)
    setProperty('ondaPlayer.visible', brilho > 0)

    -- Executa o corte gráfico via Haxe (750x117)
    corte('fillEnemy', 0, splitPoint)
    corte('fillPlayer', splitPoint, barWidth - splitPoint)
    if ouro > 0 then
        local esq = math.max(0, splitPoint - alcance)
        corte('ouroEnemy', esq, splitPoint - esq)
        corte('ouroPlayer', splitPoint, math.min(barWidth - splitPoint, alcance))
    end
    if brilho > 0 then
        setProperty('ondaEnemy.alpha', brilho)
        setProperty('ondaPlayer.alpha', brilho)
        local e2 = math.max(0, splitPoint - onda)
        local e1 = math.max(0, e2 - ONDA_LARGURA)
        local d1 = math.min(barWidth, splitPoint + onda)
        corte('ondaEnemy', e1, e2 - e1)
        corte('ondaPlayer', d1, math.min(ONDA_LARGURA, barWidth - d1))
    end

    -- Posicionamento inteligente dos ícones
    local barX = getProperty('barraBG.x')
    local barY = getProperty('barraBG.y')
    local iconOffset = 26 

    -- Calcula a posição ideal de encontro dos ícones
    -- (o +121 segura os ícones na ponta esquerda da barra, fora da cabeça do Star Power)
    local iconXPosition = barX + math.max(splitPoint, 121)

    -- Trava para os ícones não saírem pelas bordas da barra de 750px
    local minX = barX + iconOffset
    local maxX = barX + barWidth - iconOffset

    if soKin then                      -- um icone so, bem no meio do encontro
        local w = getProperty('iconP1.width')
        setProperty('iconP1.x', math.max(barX + 121, math.min(barX + barWidth - 105, barX + splitPoint)) - w / 2)
        setProperty('iconP1.y', barY + (barHeight / 2) - (getProperty('iconP1.height') / 2))
        return
    end

    -- Aplica as posições com as travas de segurança
    setProperty('iconP1.x', math.max(minX, math.min(maxX, iconXPosition - iconOffset)))
    setProperty('iconP2.x', math.max(minX - getProperty('iconP2.width'), math.min(maxX - getProperty('iconP2.width'), iconXPosition - getProperty('iconP2.width') + iconOffset)))
    
    -- Mantém os ícones centralizados verticalmente na altura de 117px
    setProperty('iconP1.y', barY + (barHeight / 2) - (getProperty('iconP1.height') / 2))
    setProperty('iconP2.y', barY + (barHeight / 2) - (getProperty('iconP2.height') / 2))

    if oponente == 'trio' then
        trioTempo = trioTempo + elapsed
        puloIcone = puloIcone * math.exp(-elapsed * 9)
        local w = getProperty('iconP2.width')
        local e = TRIO_TAM * w / 150 * (1 + puloIcone)
        -- com a vida cheia os tres nao passam por cima da cabeca do Star Power
        local x = math.max(getProperty('iconP2.x') + w - 2, 372) - 51
        local y = barY + barHeight / 2 + 9
        local perdendo = healthPercent > 0.8 and 1 or 0
        for i, q in ipairs(TRIO) do
            local tag = 'iconeTrio_' .. q[1]
            local k = math.max(0, math.min(1, (trioTempo - 0.05 * i) / 0.16))
            setProperty(tag .. '.animation.frameIndex', perdendo)
            setProperty(tag .. '.scale.x', e)
            setProperty(tag .. '.scale.y', e)
            setProperty(tag .. '.x', x + q[2] * k - 75)
            setProperty(tag .. '.y', y + q[3] * k - 75)
        end
    end
end
