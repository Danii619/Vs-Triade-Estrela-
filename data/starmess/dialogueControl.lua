local dialogueStep = 0

function onStartCountdown()
    -- so abre se o arquivo do dialogo existir
    if isStoryMode and not seenCutscene and checkFileExists('data/starmess/danii-happy-dialogue.json') then
        startDialogue('danii-happy-dialogue')
        seenCutscene = true
        dialogueStep = 1
        return Function_Stop
    end
    return Function_Continue
end

function onDialogueComplete()
    if dialogueStep == 1 then
        startDialogue('apresentacao4')
        dialogueStep = 2
    elseif dialogueStep == 2 then
        startDialogue('agradecimento-dialogue')
        dialogueStep = 3
    else
        startCountdown()
    end
end