function onCreate()
    local variante = 1

    -- Só tenta pegar hora no PC, aleatório no Android/Web
    if not getPropertyFromClass('lime.app.Application', 'current.runtime') == "html5" then
        local hora = tonumber(os.date("%H"))

        if hora >= 6 and hora < 12 then
            variante = 1 -- Manhã
        elseif hora >= 12 and hora < 18 then
            variante = 2 -- Tarde
        elseif hora >= 18 and hora < 21 then
            variante = 3 -- Anoitecendo
        else
            variante = 4 -- Noite/Madrugada
        end
    else
        variante = math.random(1, 4)
    end

    makeLuaSprite('menuBG', 'menuBG' .. variante, 0, 0)
    setScrollFactor('menuBG', 1, 1)
    addLuaSprite('menuBG', false)

    -- Faz o fade-in
    setProperty('menuBG.alpha', 0)
    doTweenAlpha('fadeInMenu', 'menuBG', 1, 1, 'linear') -- 1 segundo de transição
end