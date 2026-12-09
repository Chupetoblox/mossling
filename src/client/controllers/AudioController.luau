--!strict
-- Decide qué suena: música según dónde está el jugador y efectos según lo que pasa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared.config.Audio)
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Payloads = require(Shared.net.Payloads)
local Sounds = require(script.Parent.Parent.view.Sounds)
local EntityController = require(script.Parent.EntityController)
local LevelUpController = require(script.Parent.LevelUpController)
local MetamorphosisController = require(script.Parent.MetamorphosisController)
local ProfileController = require(script.Parent.ProfileController)
local RunController = require(script.Parent.RunController)

local AudioController = {}

AudioController.name = "AudioController"

local bossAnnounced = false
local bossHits = 0
local boughtLevels: number? = nil

local function onState(state: Payloads.RunState)
	if state.status == "preparing" then
		return
	end
	bossAnnounced = false
	bossHits = 0
	Sounds.duck(false)
	Sounds.music(if state.status == "active" then Audio.runMusic else Audio.hubMusic)
end

local function onVitals(vitals: Payloads.RunVitals)
	if vitals.hurt then
		Sounds.play(Audio.hurt)
	end
	local boss = vitals.boss
	if boss and not bossAnnounced then
		bossAnnounced = true
		Sounds.play(Audio.boss)
	end
	if boss and boss.hits > bossHits then
		bossHits = boss.hits
		Sounds.play(Audio.bossHit)
	end
end

local function onFinished(result: Payloads.RunResult)
	Sounds.duck(true)
	Sounds.play(if result.victory then Audio.victory else Audio.defeat)
end

-- Suena cuando el server confirma una compra del árbol.
local function onProfile(data: ProfileSchema.ProfileData)
	local total = 0
	for _, level in data.evolution do
		total += level
	end
	if boughtLevels and total > boughtLevels then
		Sounds.play(Audio.upgrade)
	end
	boughtLevels = total
end

function AudioController.init()
	RunController.stateChanged.connect(onState)
	RunController.vitalsChanged.connect(onVitals)
	RunController.finished.connect(onFinished)
	ProfileController.changed.connect(onProfile)
	MetamorphosisController.playingChanged.connect(Sounds.duck)
	LevelUpController.openChanged.connect(function(open)
		if open then
			Sounds.play(Audio.levelUp)
		end
	end)
	EntityController.removed.connect(function(reason)
		Sounds.play(if reason == "defeated" then Audio.poof else Audio.eat)
	end)
end

function AudioController.start()
	Sounds.preload({
		Audio.eat,
		Audio.poof,
		Audio.hurt,
		Audio.levelUp,
		Audio.cocoon,
		Audio.reveal,
		Audio.dash,
		Audio.bossHit,
	})
	onState(RunController.get())
end

return AudioController
