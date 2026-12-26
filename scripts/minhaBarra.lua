-- ====================================================================
-- CONFIGURAÇÃO: Tamanhos atualizados para a sua nova barra de 750px
-- ====================================================================
local barWidth = 750   -- Sua largura atualizada para 750
local barHeight = 117  -- Sua altura mantida em 117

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

    -- 6. Organiza as camadas da HUD
    setObjectOrder('barraBG', 10)
    setObjectOrder('fillEnemy', 11)
    setObjectOrder('fillPlayer', 12)
    setObjectOrder('iconP1', 13)
    setObjectOrder('iconP2', 14)

    -- 7. Esconde a barra nativa do FNF
    setProperty('healthBar.visible', false)
    setProperty('healthBarBG.visible', false)
end

function onUpdatePost(elapsed)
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
