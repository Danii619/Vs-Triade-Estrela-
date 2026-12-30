-- Star Power ligou: o Danii e o Joao esticam o copo e brindam
local DURA = 10 / 12            -- segundos do brinde
-- quem, sprite, quadros por segundo, ultimo quadro, brinde de boca aberta (se tiver)
local QUEM = {{'boyfriend', 'DaniiBar', 12, 9, 'brindeCanta'}, {'dad', 'JoaoBar', 12, 9}}
local BOCA = 0.17               -- quanto a boca fica aberta depois de cada nota (mais que uma semicolcheia, pra nao piscar)
local TINIR = 0.08              -- quando os copos chegam la na frente: toca o tim-tim
local resta, ligado, boca, tiniu = 0, false, 0, true

local function brinda(q, anim, quadro)
    playAnim(q[1], anim, true, false, quadro)
    setProperty(q[1] .. '.specialAnim', true)
end

local function doBar(q)
    return (q[1] == 'dad' and dadName or boyfriendName) == q[2]
end

function goodNoteHit(id, lado, tipo, segurada)
    boca = BOCA
end

function noteMiss() boca = 0 end

-- acabou a ultima nota: um brinde de despedida e os dois viram o copo ate a musica acabar
local FIM, GOLE = 96600, 1.75   -- quando comeca o brinde final (ms) e quanto depois eles bebem (copo na boca no acorde final)
local CAMERA = 916              -- no meio, pra aparecer os dois
local final, t, tim, bebe = false, 0, false, false

local function osDois(anim)
    for _, q in ipairs(QUEM) do
        if doBar(q) then brinda(q, anim, 0) end
    end
end

local function despedida(elapsed)
    if not final then
        final, resta = true, 0
        setProperty('isCameraOnForcedPos', true)
        setProperty('camFollow.x', CAMERA)
        osDois('brinde')
    end
    t = t + elapsed
    if not tim and t >= TINIR then
        tim = true
        playSound('brinde', 1); playSound('brinde', 1)
    end
    if not bebe and t >= GOLE then
        bebe = true
        osDois('gole')
    end
end

function onUpdatePost(elapsed)
    if getSongPosition() >= FIM then despedida(elapsed) return end
    local star = getVar('starPowerLigado') == 1
    local comecou = star and not ligado
    ligado = star
    if comecou then resta, tiniu = DURA, false end
    if resta > 0 then
        local quadro = math.floor((DURA - resta) * 12 + 0.001)
        -- troca entre boca aberta e fechada no mesmo quadro; se uma nota trocar a pose, volta de onde parou
        for _, q in ipairs(QUEM) do
            if doBar(q) then
                local anim = (q[5] and boca > 0) and q[5] or 'brinde'
                if comecou or getProperty(q[1] .. '.animation.curAnim.name') ~= anim then
                    brinda(q, anim, math.min(q[4], quadro))
                end
            end
        end
        if not tiniu and DURA - resta >= TINIR then
            tiniu = true
            if doBar(QUEM[1]) or doBar(QUEM[2]) then playSound('brinde', 1); playSound('brinde', 1) end
        end
        resta = resta - elapsed
    end
    boca = math.max(0, boca - elapsed)
end
