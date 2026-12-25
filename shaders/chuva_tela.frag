local intensidadeChuva = 0.0
local shaderAtivado = false

function onCreatePost()
    -- Carrega o arquivo do shader que está na pasta mods/shaders/
    initLuaShader('chuva_tela')
    
    -- Aplica o shader nas câmeras principais do jogo
    setSpriteShader('camGame', 'chuva_tela')
    setSpriteShader('camHUD', 'chuva_tela') -- Se quiser que as setas borrem também!
    
    shaderAtivado = true
end

function onStepHit()
    -- Borda o efeito na tela de 70 em 70 steps
    if curStep % 70 == 0 and curStep > 0 then
        -- Define o pico do borrão e distorção das gotas (Ajuste aqui de 1.0 a 5.0)
        intensidadeChuva = 3.5 
    end
end

function onUpdate(elapsed)
    if shaderAtivado and intensidadeChuva > 0 then
        -- Faz a água ir "limpando" e escorrendo gradativamente
        intensidadeChuva = intensidadeChuva - (4.5 * elapsed)
        if intensidadeChuva < 0 then intensidadeChuva = 0 end
        
        -- Atualiza os valores dentro do arquivo .frag em tempo real
        setShaderFloat('camGame', 'intensity', intensidadeChuva)
        setShaderFloat('camHUD', 'intensity', intensidadeChuva)
        
        setShaderFloat('camGame', 'iTime', os.clock())
    end
end
