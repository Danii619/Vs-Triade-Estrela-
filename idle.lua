function onBeatHit()
    -- Toda batida (1, 2, 3, 4...)
    -- Se o BF não estiver cantando, força o idle a resetar pro frame 0
    if getProperty('boyfriend.animation.curAnim.name') == 'idle' then
        setProperty('boyfriend.animation.curAnim.curFrame', 0)
    end
    
    -- Se o Dad não estiver cantando, faz o mesmo
    if getProperty('dad.animation.curAnim.name') == 'idle' then
        setProperty('dad.animation.curAnim.curFrame', 0)
    end
end
