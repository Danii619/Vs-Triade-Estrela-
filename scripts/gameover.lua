-- Game over do mod: morte (com os gritos do Joao e do Kin), musica e "tentar de novo"
local S = 'substates.GameOverSubstate'

function onCreate()
    setPropertyFromClass(S, 'deathSoundName', 'fnf_loss_sfx-danii')
    setPropertyFromClass(S, 'loopSoundName', 'gameOver-danii')
    setPropertyFromClass(S, 'endSoundName', 'gameOverEnd-danii')
    -- musica sem gameOverChar no chart cairia no BF morto
    if getPropertyFromClass(S, 'characterName') == 'bf-dead' then
        setPropertyFromClass(S, 'characterName', 'newdaniidies')
    end
end
