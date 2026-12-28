-- A camera nunca passa da borda do cenario, com qualquer zoom.
-- {esquerda, direita, cima, baixo} de onde existe desenho
local LIMITES = {
    ['JunePartyNew1'] = {0, 1280, 0, 720},
    ['JunePartyNew2'] = {0, 1280, 0, 720},
    ['Danii House'] = {-1123, 797, -705, 375},   -- posicao e tamanho exatos do fundo
}

function onCreatePost()
    local l = LIMITES[curStage]
    if not l then return end
    setProperty('camGame.minScrollX', l[1])
    setProperty('camGame.maxScrollX', l[2])
    setProperty('camGame.minScrollY', l[3])
    setProperty('camGame.maxScrollY', l[4])
end
