-- Star Power do Danii: IMPROVISO.
-- Enquanto ele dura, apertar uma seta sem nota faz o Danii cantar, sempre num tom que combina com o acorde da hora.
-- Nao da ponto, nao cura e nao conta erro. As notas do chart continuam normais.
-- sons: sounds/improviso/danii_<nota>.ogg (nota em MIDI, 57 = la)
local VOLUME = 1
local SOLTA = 0.09              -- segundos que a voz leva pra sumir quando solta a tecla
local POSES = {[0] = 'singLEFT', 'singDOWN', 'singUP', 'singRIGHT'}

-- as 4 setas em cada acorde, da mais grave pra mais aguda
local ACORDES = {
    Dm = {57, 62, 65, 69},
    Gm = {58, 62, 67, 70},
    Bb = {58, 62, 65, 70},
    A = {57, 61, 64, 69},
}
-- acordes da musica: {acorde, quantos compassos}
local MUSICAS = {
    ['last-drink'] = {{'Dm', 3}, {'A', 1}, {'Dm', 9}, {'Gm', 1}, {'Bb', 1}, {'A', 1}, {'Dm', 1}, {'Gm', 1}, {'Bb', 1}, {'A', 1}, {'Dm', 2}, {'Bb', 1}, {'A', 1}, {'Dm', 1}, {'A', 1}, {'Dm', 2}, {'Bb', 1}, {'A', 1}, {'Dm', 2}, {'Bb', 1}, {'A', 1}, {'Dm', 1}, {'Gm', 1}, {'Bb', 1}, {'A', 1}, {'Dm', 2}, {'Bb', 1}, {'A', 1}, {'Dm', 2}},
}

local harmonia = nil
local soando = {}               -- seta -> tag do som
local ghostAntes = nil

local ACENDE = [[
    function improvisoAcende(k) {
        var s = game.playerStrums.members[k];
        if (s == null) return;
        s.playAnim('confirm', true);
        s.resetAnim = 0;
    }
]]

function onCreatePost()
    local lista = MUSICAS[songPath]
    if not lista or not string.find(string.lower(boyfriendName or ''), 'danii', 1, true) then return end
    harmonia = {}
    for _, q in ipairs(lista) do
        for i = 1, q[2] do harmonia[#harmonia + 1] = ACORDES[q[1]] end
    end
    local feito = {}
    for _, a in pairs(ACORDES) do
        for _, n in ipairs(a) do
            if not feito[n] then precacheSound('improviso/danii_' .. n) end
            feito[n] = true
        end
    end
    runHaxeCode(ACENDE)
    setVar('improvisoTem', 1)       -- scripts/starpower.lua espera o jogador ligar
end

local function ligado() return harmonia and getVar('starPowerLigado') == 1 end

local function calar(seta, tempo)
    if not soando[seta] then return end
    soundFadeOut(soando[seta], tempo, 0)
    soando[seta] = nil
end

-- quem joga com ghost tapping desligado levaria erro: no Star Power ele fica ligado e depois volta
local function ghost(liga)
    if liga and ghostAntes == nil then
        ghostAntes = getPropertyFromClass('backend.ClientPrefs', 'data.ghostTapping')
        setPropertyFromClass('backend.ClientPrefs', 'data.ghostTapping', true)
    elseif not liga and ghostAntes ~= nil then
        setPropertyFromClass('backend.ClientPrefs', 'data.ghostTapping', ghostAntes)
        ghostAntes = nil
    end
end

function onUpdatePost()
    if not harmonia then return end
    ghost(ligado())
    if not ligado() then
        for i = 0, 3 do calar(i, 0.15) end
        return
    end
    for i = 0, 3 do
        if soando[i] then setProperty('boyfriend.holdTimer', 0) end      -- segura a pose enquanto segura a voz
    end
end

function onGhostTap(seta)
    if not ligado() then return end
    local compasso = math.floor(getSongPosition() / (crochet * 4) + 0.02) + 1
    local acorde = harmonia[math.max(1, math.min(#harmonia, compasso))]
    for i = 0, 3 do calar(i, 0.03) end                                   -- e uma voz so: a nova corta a anterior
    local tag = 'improviso' .. seta
    playSound('improviso/danii_' .. acorde[seta + 1], VOLUME, tag)
    soando[seta] = tag
    runHaxeFunction('improvisoAcende', {seta})
    if not getProperty('boyfriend.specialAnim') then
        playAnim('boyfriend', POSES[seta], true)
        setProperty('boyfriend.holdTimer', 0)
    end
end

function onKeyRelease(seta) calar(seta, SOLTA) end

-- acertou nota do chart: a voz gravada assume
function goodNoteHit(id, seta, tipo, segurada)
    if segurada then return end
    for i = 0, 3 do calar(i, 0.03) end
end

function onDestroy() ghost(false) end
