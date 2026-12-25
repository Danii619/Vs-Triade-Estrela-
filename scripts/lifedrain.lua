function opponentNoteHit()
    health = getProperty('health')
    -- 1.3 equivale a 65% da barra de vida total (que vai até 2.0)
    if getProperty('health') > 1.3 then
        setProperty('health', health - 0.02)
    end
end
