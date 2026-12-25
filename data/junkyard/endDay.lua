-- Variáveis para controlar a chuva
local chuvaAtiva = false
local timerChuva = 0
local maxPingos = 12 -- Quantidade baixa para ser uma chuva fraca

function onCreatePost()
    -- 1. Cria a camada única de filtro azul escuro
    makeLuaSprite('filtroEntardecer', '', -600, -300)
    makeGraphic('filtroEntardecer', 3000, 2000, '1A1C38')
    setScrollFactor('filtroEntardecer', 0, 0)
    setBlendMode('filtroEntardecer', 'multiply')
    setProperty('filtroEntardecer.alpha', 0)
    addLuaSprite('filtroEntardecer', true)

    -- 2. Cria a camada invisível do flash do trovão
    makeLuaSprite('flashTrovao', '', -600, -300)
    makeGraphic('flashTrovao', 3000, 2000, 'FFFFFF')
    setScrollFactor('flashTrovao', 0, 0)
    setProperty('flashTrovao.alpha', 0)
    addLuaSprite('flashTrovao', true)

    -- 3. Prepara os sprites dos pingos de chuva (invisíveis no início)
    for i = 1, maxPingos do
        local pingoTag = 'pingoChuva' .. i
        -- Cria uma linha fina e comprida (2x60 pixels) simulando a gota caindo rápido
        makeLuaSprite(pingoTag, '', 0, 0)
        makeGraphic(pingoTag, 2, 60, 'AACCFF') 
        setProperty(pingoTag .. '.alpha', 0)
        setScrollFactor(pingoTag, 0, 0) -- Fixa na tela para efeito cinemático
        addLuaSprite(pingoTag, true) -- Fica na frente do cenário
    end
end

function onSongStart()
    doTweenAlpha('fadeFiltro', 'filtroEntardecer', 0.42, 4, 'quadOut')
end

function onStepHit()
    -- 4. Trovão estourado no step 447
    if curStep == 447 then
        playSound('trovao', 1) 
        playSound('trovao', 1) 
        playSound('trovao', 1) 
        setProperty('flashTrovao.alpha', 1.0)
        doTweenAlpha('fimTrovao', 'flashTrovao', 0, 0.4, 'quadOut')
        
        -- Liga a chuva assim que o trovão cai!
        chuvaAtiva = true
    end
end

function onUpdate(elapsed)
    -- 5. Lógica para mover os poucos pingos de chuva na tela
    if chuvaAtiva then
        timerChuva = timerChuva + elapsed
        
        -- Executa a cada frame para mover as gotas que já estão caindo
        for i = 1, maxPingos do
            local pingoTag = 'pingoChuva' .. i
            
            -- Se o pingo sumiu da tela ou ainda não começou, spawna ele no topo em X aleatório
            if getProperty(pingoTag .. '.y') > 720 or getProperty(pingoTag .. '.alpha') == 0 then
                setProperty(pingoTag .. '.x', getRandomInt(-100, 1380))
                setProperty(pingoTag .. '.y', getRandomInt(-150, -70))
                setProperty(pingoTag .. '.alpha', getRandomFloat(0.15, 0.35)) -- Bem suave e transparente
            else
                -- Move o pingo para baixo e levemente para o lado (simulando vento)
                local velocidadeQueda = 1400 * elapsed -- Queda rápida
                local ventoEsquerda = -200 * elapsed
                
                setProperty(pingoTag .. '.y', getProperty(pingoTag .. '.y') + velocidadeQueda)
                setProperty(pingoTag .. '.x', getProperty(pingoTag .. '.x') + ventoEsquerda)
            end
        end
    end
end
