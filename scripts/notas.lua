-- Notas novas (images/noteSkins/NOTE_assets): cores de cada seta
-- ordem: esquerda, baixo, cima, direita | {cor da nota, linha e brilho, lado escuro}
local CORES = {
    {'9B30FF', 'FFFFFF', '5F12B0'},
    {'2FA8F5', 'FFFFFF', '1468AD'},
    {'9FE000', 'FFFFFF', '5C8A00'},
    {'FF4757', 'FFFFFF', 'B01C34'},
}
local CANAL = {'r', 'g', 'b'}
local cor = {}
local ligado = false

local function pintar(grupo, i, d)
    for c = 1, 3 do
        setPropertyFromGroup(grupo, i, 'rgbShader.' .. CANAL[c], cor[d][c])
    end
end

function onCreatePost()
    -- se a pessoa escolheu outra skin nas opções, não mexe
    ligado = getPropertyFromClass('backend.ClientPrefs', 'data.noteSkin') == 'Default'
    if not ligado then return end

    for d = 1, 4 do
        cor[d] = {}
        for c = 1, 3 do
            cor[d][c] = getColorFromHex(CORES[d][c])
            setPropertyFromClass('objects.Note', 'globalRgbShaders[' .. (d - 1) .. '].' .. CANAL[c], cor[d][c])
        end
    end

    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') ~= 'Hurt Note' then
            pintar('unspawnNotes', i, getPropertyFromGroup('unspawnNotes', i, 'noteData') % 4 + 1)
        end
        if getPropertyFromGroup('unspawnNotes', i, 'isSustainNote') then
            setPropertyFromGroup('unspawnNotes', i, 'multAlpha', 1)   -- nota segurada sem transparência
        end
    end
end

function onCountdownStarted()
    if not ligado then return end
    for i = 0, 7 do
        pintar('strumLineNotes', i, i % 4 + 1)
    end
end
