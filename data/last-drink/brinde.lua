-- Star Power ligou: o Danii e o Joao esticam o copo e brindam
local DURA = 10 / 12            -- segundos do brinde
local QUEM = {{'boyfriend', 'DaniiBar', 12, 9}, {'dad', 'JoaoBar', 24, 19}}    -- quem, sprite, quadros por segundo, ultimo quadro
local resta, ligado = 0, false

local function brinda(q, quadro)
    playAnim(q[1], 'brinde', true, false, quadro)
    setProperty(q[1] .. '.specialAnim', true)
end

local function doBar(q)
    return (q[1] == 'dad' and dadName or boyfriendName) == q[2]
end

function onUpdatePost(elapsed)
    local star = getVar('starPowerLigado') == 1
    if star and not ligado then
        resta = DURA
        for _, q in ipairs(QUEM) do if doBar(q) then brinda(q, 0) end end
    end
    ligado = star
    if resta <= 0 then return end
    resta = resta - elapsed
    -- se uma nota trocar a pose no meio, volta pro brinde de onde parou
    for _, q in ipairs(QUEM) do
        if doBar(q) and getProperty(q[1] .. '.animation.curAnim.name') ~= 'brinde' then
            brinda(q, math.min(q[4], math.floor((DURA - resta) * q[3])))
        end
    end
end
