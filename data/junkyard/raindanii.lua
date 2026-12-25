local executouAnim = false

function onStepHit()
    if songName ~= 'Junkyard' then return end
    
    if curStep == 1 and not executouAnim then
        -- Toca a animação pelo nome que você configurou
        characterPlayAnim('boyfriend', 'rain-intro', true)
        
        -- Isso impede o Psych Engine de cortar a animação com o "idle" automático
        setProperty('boyfriend.specialAnim', true) 
        
        executouAnim = true
    end
end
