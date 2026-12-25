local dialogueStep = 0

function onStartCountdown()
    if isStoryMode and not seenCutscene then
        startDialogue('apresentacao3')
        seenCutscene = true
        dialogueStep = 1
        return Function_Stop
    end
    return Function_Continue
end

function onDialogueComplete()
    if dialogueStep == 1 then
        startDialogue('kin')
        dialogueStep = 2
    else
        startCountdown()
    end
end