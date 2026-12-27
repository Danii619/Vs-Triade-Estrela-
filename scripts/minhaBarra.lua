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
local ouro = 0                         -- 0 = cor normal, 1 = dourada
local OURO_DO_ICONE = {danii = 'danii', kin = 'kin', bf = 'bf', jade = 'bf', joao = 'joao'}

local function ouroDe(personagem)
    local icone = string.lower(tostring(getProperty(personagem .. '.healthIcon')))
    return OURO_DO_ICONE[icone] or 'danii'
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
        setProperty(tag .. '.alpha', 0)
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
    setObjectOrder('barraVidro', 15)
    setObjectOrder('iconP1', 16)
    setObjectOrder('iconP2', 17)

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

    local alvo = getVar('starPowerLigado') == 1 and 1 or 0
    if ouro ~= alvo then
        local passo = elapsed / 0.3
        ouro = alvo > ouro and math.min(alvo, ouro + passo) or math.max(alvo, ouro - passo)
        setProperty('ouroEnemy.alpha', ouro)
        setProperty('ouroPlayer.alpha', ouro)
    end

    -- Lógica de porcentagem de vida baseada nos 750 pixels
    local healthPercent = getProperty('health') / 2
    local splitPoint = barWidth * (1 - healthPercent)

    -- Executa o corte gráfico via Haxe (750x117)
    runHaxeCode([[
        var fillE = game.modchartSprites.get('fillEnemy');
        var fillP = game.modchartSprites.get('fillPlayer');
        if (fillE != null) {
            fillE.clipRect = new flixel.math.FlxRect(0, 0, ]]..splitPoint..[[, ]]..barHeight..[[);
        }
        var ouroE = game.modchartSprites.get('ouroEnemy');
        var ouroP = game.modchartSprites.get('ouroPlayer');
        if (ouroE != null) ouroE.clipRect = new flixel.math.FlxRect(0, 0, ]]..splitPoint..[[, ]]..barHeight..[[);
        if (ouroP != null) ouroP.clipRect = new flixel.math.FlxRect(]]..splitPoint..[[, 0, ]]..(barWidth - splitPoint)..[[, ]]..barHeight..[[);
        if (fillP != null) {
            fillP.clipRect = new flixel.math.FlxRect(]]..splitPoint..[[, 0, ]]..(barWidth - splitPoint)..[[, ]]..barHeight..[[);
        }
    ]])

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
