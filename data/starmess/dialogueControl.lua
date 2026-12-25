local dialogueStep = 0

function onStartCountdown()
    if isStoryMode and not seenCutscene then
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