function onCreate()
	-- Céu
	makeLuaSprite('ceu', 'JunePartyNew2/ceu', 0, 0)
	setGraphicSize('ceu', 1280, 720)
	updateHitbox('ceu')
	setScrollFactor('ceu', 1.0, 1.0)
	addLuaSprite('ceu', false)

	-- NPC's
	makeLuaSprite('npcs', 'JunePartyNew2/npcs', 0, 0)
	setGraphicSize('npcs', 1280, 720)
	updateHitbox('npcs')
	setScrollFactor('npcs', 1.0, 1.0)
	addLuaSprite('npcs', false)

	-- Barraquinhas de trás
	makeLuaSprite('barraquinhas_tras', 'JunePartyNew2/barraquinhas_tras', 0, 0)
	setGraphicSize('barraquinhas_tras', 1280, 720)
	updateHitbox('barraquinhas_tras')
	setScrollFactor('barraquinhas_tras', 1.0, 1.0)
	addLuaSprite('barraquinhas_tras', false)

	-- Barraquinhas da frente
	makeLuaSprite('barraquinhas_frente', 'JunePartyNew2/barraquinhas_frente', 0, 0)
	setGraphicSize('barraquinhas_frente', 1280, 720)
	updateHitbox('barraquinhas_frente')
	setScrollFactor('barraquinhas_frente', 1.0, 1.0)
	addLuaSprite('barraquinhas_frente', false)

	defaultCamZoom = 1.2
end

function onCreatePost()
	-- Reduzir tamanho dos personagens
	setProperty('boyfriend.scale.x', 0.4)
	setProperty('boyfriend.scale.y', 0.4)
	setProperty('dad.scale.x', 0.4)
	setProperty('dad.scale.y', 0.4)
	setProperty('gf.scale.x', 0.4)
	setProperty('gf.scale.y', 0.4)

	-- Coloca o objeto do cenário na frente da GF, mas atrás do Dad e do BF
	setObjectOrder('barraquinhas_frente', getObjectOrder('gfGroup') + 1)
	setObjectOrder('dadGroup', getObjectOrder('barraquinhas_frente') + 1)
	setObjectOrder('boyfriendGroup', getObjectOrder('dadGroup') + 1)
end

function onUpdatePost(elapsed)
	camFollowPos.y = camFollowPos.y + 100
end
