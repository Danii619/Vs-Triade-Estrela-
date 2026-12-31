-- Star Power do Danii: IMPROVISO.
-- Enquanto ele dura, apertar uma seta sem nota faz o Danii cantar, sempre num tom que combina com o acorde da hora.
-- A voz encaixa na semicolcheia. Nao da ponto, nao cura e nao conta erro. As notas do chart continuam normais.
-- sons: sounds/improviso/danii_<nota>.ogg (nota em MIDI, 57 = la)
local VOLUME = 1
local SOLTA = 0.09              -- segundos que a voz leva pra sumir quando solta a tecla
local POSES = {[0] = 'singLEFT', 'singDOWN', 'singUP', 'singRIGHT'}

-- ritmo: a voz cai sempre em semicolcheia
local IMA = 45                  -- apertou ate isto (ms) antes da batida: espera ela
-- e sai no maximo uma nota por semicolcheia, entao metralhar tecla vira arpejo

-- FREESTYLE! embaixo das setas do jogador (images/starpower/freestyle)
local FREE_LARGURA = 330
local FREE_GRANDE = 1.7         -- entra maior e assenta

-- as 4 setas em cada acorde, da mais grave pra mais aguda
local ACORDES = {
    C = {55, 60, 64, 67}, Cm = {55, 60, 63, 67}, ['C#sus'] = {56, 61, 63, 68}, ['C#'] = {56, 61, 65, 68},
    D = {57, 62, 66, 69}, D7 = {57, 60, 62, 66}, Dm = {57, 62, 65, 69},
    Eb = {58, 63, 67, 70}, E = {56, 59, 64, 68}, Em = {55, 59, 64, 67},
    F = {57, 60, 65, 69}, F7 = {57, 60, 63, 65}, Fm = {56, 60, 65, 68}, ['F#m'] = {57, 61, 66, 69},
    G = {55, 59, 62, 67}, Gm = {58, 62, 67, 70}, Ab = {56, 60, 63, 68},
    A = {57, 61, 64, 69}, Am = {57, 60, 64, 69}, Bb = {58, 62, 65, 70}, Bm = {59, 62, 66, 71},
}
-- acordes das musicas, um por compasso. "a | b" = dois acordes no compasso
-- volume: acompanha a altura da voz gravada. tom: a StarMess e gravada um tiquinho acima da afinacao normal
local function vezes(n, t) return string.rep(t .. ' ', n) end
local MUSICAS = {
    ['tutorialdanii'] = {acordes = vezes(21, 'Dm') .. vezes(2, 'Dm Bb F C') .. 'F C ' .. vezes(3, 'Dm Bb F C')},
    ['two-left-feet'] = {acordes = 'C Am C G ' .. vezes(8, 'Am F C G') .. vezes(4, 'Dm Am F E') .. 'Am F C Am Am'},
    ['rain-check'] = {acordes = vezes(4, 'Cm') .. vezes(2, 'Cm Cm F7 Cm') .. vezes(2, 'Cm Cm F7 G') .. 'Ab Bb Cm F7 Ab Bb Cm G Cm Ab Fm G '
        .. vezes(2, 'Cm Cm F7 G') .. 'Ab Bb Cm F7 Ab Bb Cm G Ab Bb Cm G ' .. vezes(4, 'Cm')},
    ['last-drink'] = {acordes = 'Dm Dm Dm A ' .. vezes(9, 'Dm') .. 'Gm Bb A Dm Gm Bb A Dm Dm Bb A Dm A Dm Dm Bb A Dm Dm Bb A Dm Gm Bb A Dm Dm Bb A Dm Dm'},
    ['little-flag'] = {acordes = vezes(3, 'Cm Ab Fm G') .. 'Cm Eb Bb Ab Cm Eb Ab G ' .. vezes(2, 'Cm Fm Ab G') .. 'Cm Ab Fm G Cm Eb Bb Ab Cm Eb Ab G Cm Cm'},
    ['one-more-thing'] = {acordes = 'C Bm Am D G Em Am D G Em Am D C D Bm Em Am D G G G Em Am D G Em Am D C D Bm Em Am D G G G G G D C D Bm Em Am D G G C D G G', volume = 0.85},
    ['back-seat'] = {acordes = 'G D Em C G D Em C G D Em C Em C G D Em C G D C D C D Bm Em C D G G G D Em C Em C G D G G G C D C D Bm Em C D G G G G'},
    ['starmess'] = {acordes = vezes(2, 'F#m|D D7|C# F#m|A Bm|C#') .. vezes(6, 'F#m|D Bm|F#m F#m|A Bm|C#')
        .. vezes(3, 'F#m|F#m D|C#sus') .. 'Bm|Bm D|C#sus ' .. vezes(3, 'F#m|F#m D|C#sus') .. 'Bm|Bm C#sus|C#sus '
        .. vezes(7, 'F#m|D Bm|F#m F#m|A Bm|C#'), tom = 1.0157},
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

local musica = nil
local ultimo = -1               -- ultima semicolcheia que ja teve voz
local fila = nil                -- nota esperando a batida: {seta, semicolcheia, soltou}
local soltaEm = {}              -- soltou antes de soar: canta curtinho e some
local livre = -1                -- tempo do FREESTYLE! na tela (-1 = fora)
local freeEscala = 1

function onCreatePost()
    musica = MUSICAS[songPath]
    if not musica or not string.find(string.lower(boyfriendName or ''), 'danii', 1, true) then return end
    harmonia = {}
    local feito = {}
    for compasso in string.gmatch(musica.acordes, '%S+') do
        local partes = {}
        for nome in string.gmatch(compasso, '[^|]+') do
            partes[#partes + 1] = ACORDES[nome]
            for _, n in ipairs(ACORDES[nome]) do
                if not feito[n] then precacheSound('improviso/danii_' .. n) end
                feito[n] = true
            end
        end
        harmonia[#harmonia + 1] = partes
    end
    runHaxeCode(ACENDE)
    setVar('improvisoTem', 1)       -- scripts/starpower.lua espera o jogador ligar

    makeLuaSprite('freestyle', 'starpower/freestyle', 0, 0)
    setObjectCamera('freestyle', 'hud')
    setGraphicSize('freestyle', FREE_LARGURA)
    updateHitbox('freestyle')
    freeEscala = getProperty('freestyle.scale.x')
    setProperty('freestyle.alpha', 0)
    addLuaSprite('freestyle', false)                                     -- atras das notas
end

local function ligado() return harmonia and getVar('starPowerLigado') == 1 end

local function calar(seta, tempo)
    if not soando[seta] then return end
    soundFadeOut(soando[seta], tempo, 0)
    soando[seta] = nil
    soltaEm[seta] = nil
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

-- segue o balanco das setas, entra grande e pulsa na batida
local function animarFreestyle(dt)
    if ligado() then
        livre = math.max(livre, 0) + dt
    elseif livre >= 0 then
        local a = getProperty('freestyle.alpha') - dt / 0.2
        setProperty('freestyle.alpha', math.max(a, 0))
        if a <= 0 then livre = -1 end
        return
    else
        return
    end
    local k = math.min(livre / 0.30, 1) - 1
    local escala = 1 + (FREE_GRANDE - 1) * k * k
    local batida = (getSongPosition() / crochet) % 1
    if livre > 0.30 then escala = 1 + 0.05 * math.exp(-batida * 6) end
    local x = 0
    for i = 4, 7 do x = x + getPropertyFromGroup('strumLineNotes', i, 'x') / 4 end
    local y = getPropertyFromGroup('strumLineNotes', 4, 'y')
    y = downscroll and y - getProperty('freestyle.height') - 14 or y + (middlescroll and 164 or 124)
    setProperty('freestyle.x', x + 56 - FREE_LARGURA / 2)
    setProperty('freestyle.y', y)
    setProperty('freestyle.alpha', math.min(livre / 0.12, 1))
    setProperty('freestyle.scale.x', freeEscala * escala)
    setProperty('freestyle.scale.y', freeEscala * escala)
end

local function passoMs() return crochet / 4 end

-- canta a seta no acorde daquela semicolcheia
local function cantar(seta, passo, soltou)
    local compasso = math.max(1, math.min(#harmonia, math.floor(passo / 16) + 1))
    local partes = harmonia[compasso]
    local acorde = partes[math.floor((passo % 16) * #partes / 16) + 1]
    for i = 0, 3 do calar(i, 0.03) end                                   -- e uma voz so: a nova corta a anterior
    local tag = 'improviso' .. seta
    playSound('improviso/danii_' .. acorde[seta + 1], VOLUME * (musica.volume or 1), tag)
    if musica.tom then setSoundPitch(tag, musica.tom) end
    soando[seta] = tag
    soltaEm[seta] = soltou and getSongPosition() + passoMs() * 0.7 or nil
    ultimo = passo
end

function onUpdatePost(elapsed)
    if not harmonia then return end
    ghost(ligado())
    animarFreestyle(elapsed)
    if not ligado() then
        fila = nil
        ultimo = -1
        for i = 0, 3 do calar(i, 0.15) end
        return
    end
    local agora = getSongPosition()
    if fila and agora >= fila[2] * passoMs() then
        local q = fila
        fila = nil
        cantar(q[1], q[2], q[3])
    end
    for i = 0, 3 do
        if soltaEm[i] and agora >= soltaEm[i] then
            soltaEm[i] = nil
            calar(i, SOLTA)
        end
        if soando[i] then setProperty('boyfriend.holdTimer', 0) end      -- segura a pose enquanto segura a voz
    end
end

function onGhostTap(seta)
    if not ligado() then return end
    local agora, p = getSongPosition(), passoMs()
    local passo = math.floor(agora / p)
    local alvo = (passo + 1) * p - agora <= IMA and passo + 1 or passo
    if alvo <= ultimo then alvo = ultimo + 1 end
    if alvo == passo then
        fila = nil
        cantar(seta, passo)
    else
        fila = {seta, alvo, false}
    end
    -- a seta e o Danii respondem na hora, mesmo quando a voz espera a batida
    runHaxeFunction('improvisoAcende', {seta})
    if not getProperty('boyfriend.specialAnim') then
        playAnim('boyfriend', POSES[seta], true)
        setProperty('boyfriend.holdTimer', 0)
    end
end

function onKeyRelease(seta)
    if fila and fila[1] == seta then fila[3] = true end
    if not soltaEm[seta] then calar(seta, SOLTA) end
end

-- acertou nota do chart: a voz gravada assume
function goodNoteHit(id, seta, tipo, segurada)
    if segurada then return end
    fila = nil
    for i = 0, 3 do calar(i, 0.03) end
end

function onDestroy() ghost(false) end
