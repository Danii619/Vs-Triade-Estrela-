-- Star Power ligou: o Danii estica o copo pro brinde
local DURA = 10 / 12            -- segundos do brinde
local resta, ligado = 0, false

function onUpdatePost(elapsed)
    local star = getVar('starPowerLigado') == 1
    if star and not ligado and boyfriendName == 'DaniiBar' then
        resta = DURA
        playAnim('boyfriend', 'brinde', true)
        setProperty('boyfriend.specialAnim', true)
    end
    ligado = star
    if resta <= 0 then return end
    resta = resta - elapsed
    -- se uma nota trocar a pose no meio, volta pro brinde de onde parou
    if getProperty('boyfriend.animation.curAnim.name') ~= 'brinde' then
        playAnim('boyfriend', 'brinde', true, false, math.min(9, math.floor((DURA - resta) * 12)))
        setProperty('boyfriend.specialAnim', true)
    end
end
