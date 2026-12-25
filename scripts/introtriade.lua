local dialogueOrder = {
    'danii-dialogue',
    'sleeplees-dialogue',
    'jade-dialogue',
    'joao-dialogue',
    'apresentacao1'
}

local currentDialogueIndex = 1

function onStartCountdown()
    if isStoryMode and not seenCutscene and songName == 'GO_HIGH' then
        startVideo('introtriade')
        seenCutscene = true
        return Function_Stop
    end
    return Function_Continue
end

function onVideoComplete()
    startDialogue(dialogueOrder[currentDialogueIndex])
end

function onDialogueComplete()
    currentDialogueIndex = currentDialogueIndex + 1
    if currentDialogueIndex <= #dialogueOrder then
        startDialogue(dialogueOrder[currentDialogueIndex])
    else
        startCountdown()
    end
end