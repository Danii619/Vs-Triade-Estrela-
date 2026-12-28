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

-- pulso: a mesma molinha das setas (scripts/notas.lua)
local PULSO_BATIDAS = 4
local PULSO_MIN, PULSO_MAX, PULSO_STAR = 0.07, 0.12, 0.14
local PULSO_FIM = 1.0
local pulsoTempo, pulsoForca = 9, 0
local acertos = 0

-- onda de luz que corre dos icones pras pontas a cada pulso do Star Power
local ONDA_LARGURA = 46
local ONDA_TEMPO = 0.32
local ondaTempo = 9
local OURO_DO_ICONE = {danii = 'danii', kin = 'kin', bf = 'bf', jade = 'bf', joao = 'joao'}

local function ouroDe(personagem)
    local icone = string.lower(tostring(getProperty(personagem .. '.healthIcon')))
    return OURO_DO_ICONE[icone] or 'danii'
end

function goodNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

function opponentNoteHit(id, direcao, tipo, segurada)
    if not segurada then acertos = acertos + 1 end
end

function onBeatHit()
    if getVar('starPowerLigado') == 1 then
        if curBeat % (crochet >= 380 and 1 or 2) ~= 0 then return end
        pulsoForca = PULSO_STAR
        pulsoTempo = 0
        if ouro >= 1 then ondaTempo = 0 end
    elseif curBeat % PULSO_BATIDAS == 0 then
        pulsoForca = PULSO_MIN + (PULSO_MAX - PULSO_MIN) * math.min(1, acertos / 14)
        pulsoTempo = 0
        acertos = 0
    end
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

local function corte(tag, x, largura)
    return "s = game.modchartSprites.get('" .. tag .. "'); if (s != null) s.clipRect = new flixel.math.FlxRect("
        .. x .. ", 0, " .. math.max(0, largura) .. ", " .. barHeight .. ");\n"
end

function onCreatePost()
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
    makeLuaSprite('fillEnemy', 'minhaBarraPreenchimento', targetX, targetY)
    setObjectCamera('fillEnemy', 'hud')
    addLuaSprite('fillEnemy', true)

    -- 4. Cria o Preenchimento do Player (Direita)
    makeLuaSprite('fillPlayer', 'minhaBarraPreenchimento', targetX, targetY)
    setObjectCamera('fillPlayer', 'hud')
    addLuaSprite('fillPlayer', true)

    -- 5. Aplica as cores dos personagens na imagem branca
    local dadColor = getProperty('dad.healthColorArray')
    local bfColor = getProperty('boyfriend.healthColorArray')
    
    local dadHex = string.format('%02x%02x%02x', dadColor[1], dadColor[2], dadColor[3])
    local bfHex = string.format('%02x%02x%02x', bfColor[1], bfColor[2], bfColor[3])
    
    setProperty('fillEnemy.color', getColorFromHex(dadHex))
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
    local quadros = {}
    for i = 0, 27 do quadros[#quadros + 1] = math.floor(i / 2) end      -- vai
    for i = 1, 10 do quadros[#quadros + 1] = 13 end                     -- para
    for i = 26, 1, -1 do quadros[#quadros + 1] = math.floor(i / 2) end  -- volta
    for i = 1, 26 do quadros[#quadros + 1] = 0 end                      -- para
    local volta = crochet / 1000 * 4
    while volta < 1.9 do volta = volta * 2 end
    luzFps = QUADROS / volta
    addAnimation('barraVidro', 'luz', quadros, luzFps, true)
    playAnim('barraVidro', 'luz', true)
    setObjectCamera('barraVidro', 'hud')
    addLuaSprite('barraVidro', true)

    -- Placar logo abaixo da barra, sem encostar nela
    setProperty('scoreTxt.y', targetY + (downscroll and 110 or 106))

    -- 6. Organiza as camadas da HUD
    setObjectOrder('barraBG', 10)
    setObjectOrder('fillEnemy', 11)
    setObjectOrder('fillPlayer', 12)
    setObjectOrder('ouroEnemy', 13)
    setObjectOrder('ouroPlayer', 14)
    setObjectOrder('ondaEnemy', 15)
    setObjectOrder('ondaPlayer', 16)
    setObjectOrder('barraVidro', 17)
    setObjectOrder('iconP1', 18)
    setObjectOrder('iconP2', 19)

    -- 7. Esconde a barra nativa do FNF
    setProperty('healthBar.visible', false)
    setProperty('healthBarBG.visible', false)
end

function onUpdatePost(elapsed)
    local luz = math.floor(getSongPosition() / 1000 * luzFps) % QUADROS
    if luz ~= luzAntes then
        luzAntes = luz
        setProperty('barraVidro.animation.curAnim.curFrame', luz)
    end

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
        onda, brilho = barWidth * 0.75 * k, 0.6 * (1 - k)
    end
    setProperty('ondaEnemy.visible', brilho > 0)
    setProperty('ondaPlayer.visible', brilho > 0)

    -- Executa o corte gráfico via Haxe (750x117)
    local codigo = "var s = null;\n" .. corte('fillEnemy', 0, splitPoint) .. corte('fillPlayer', splitPoint, barWidth - splitPoint)
    if ouro > 0 then
        local esq = math.max(0, splitPoint - alcance)
        codigo = codigo .. corte('ouroEnemy', esq, splitPoint - esq)
            .. corte('ouroPlayer', splitPoint, math.min(barWidth - splitPoint, alcance))
    end
    if brilho > 0 then
        setProperty('ondaEnemy.alpha', brilho)
        setProperty('ondaPlayer.alpha', brilho)
        local e2 = math.max(0, splitPoint - onda)
        local e1 = math.max(0, e2 - ONDA_LARGURA)
        local d1 = math.min(barWidth, splitPoint + onda)
        codigo = codigo .. corte('ondaEnemy', e1, e2 - e1)
            .. corte('ondaPlayer', d1, math.min(ONDA_LARGURA, barWidth - d1))
    end
    runHaxeCode(codigo)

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

    -- Aplica as posições com as travas de segurança
    setProperty('iconP1.x', math.max(minX, math.min(maxX, iconXPosition - iconOffset)))
    setProperty('iconP2.x', math.max(minX - getProperty('iconP2.width'), math.min(maxX - getProperty('iconP2.width'), iconXPosition - getProperty('iconP2.width') + iconOffset)))
    
    -- Mantém os ícones centralizados verticalmente na altura de 117px
    setProperty('iconP1.y', barY + (barHeight / 2) - (getProperty('iconP1.height') / 2))
    setProperty('iconP2.y', barY + (barHeight / 2) - (getProperty('iconP2.height') / 2))
end
