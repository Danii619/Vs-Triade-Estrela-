-- Game over do mod: morte (com os gritos do Joao e do Kin), musica e "tentar de novo"
local S = 'substates.GameOverSubstate'

function onCreate()
    -- jogando com o Kin: sem os gritos chamando o Danii
    if string.find(getPropertyFromClass(S, 'characterName') or '', 'Kin', 1, true) then
        setPropertyFromClass(S, 'loopSoundName', 'gameOver-danii')
        setPropertyFromClass(S, 'endSoundName', 'gameOverEnd-danii')
        return
    end
    setPropertyFromClass(S, 'deathSoundName', 'fnf_loss_sfx-danii')
    setPropertyFromClass(S, 'loopSoundName', 'gameOver-danii')
    setPropertyFromClass(S, 'endSoundName', 'gameOverEnd-danii')
    -- musica sem gameOverChar no chart cairia no BF morto
    if getPropertyFromClass(S, 'characterName') == 'bf-dead' then
        setPropertyFromClass(S, 'characterName', 'newdaniidies')
    end
end
