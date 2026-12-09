--!strict
-- Entrada a la partida: salto al portal, transición y caída en la pradera.
-- La arena recién se confirma al server cuando la pantalla quedó tapada.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared.config.Audio)
local Biomes = require(Shared.config.Biomes)
local Hub = require(Shared.config.Hub)
local Run = require(Shared.config.Run)
local Payloads = require(Shared.net.Payloads)
local Signal = require(Shared.util.Signal)
local ArrivalTitle = require(script.Parent.Parent.ui.ArrivalTitle)
local Iris = require(script.Parent.Parent.ui.Iris)
local Effects = require(script.Parent.Parent.view.Effects)
local EntryShots = require(script.Parent.Parent.view.EntryShots)
local ShotCamera = require(script.Parent.Parent.view.ShotCamera)
local Sounds = require(script.Parent.Parent.view.Sounds)
local Portal = require(script.Parent.Parent.world.Portal)
local BugController = require(script.Parent.BugController)
local CameraController = require(script.Parent.CameraController)
local RunController = require(script.Parent.RunController)
local WorldController = require(script.Parent.WorldController)

-- Más lejos que esto el salto arranca desde el camino, para que se vea.
local MAX_LEAP = 22
local LANDING_SHAKE = 1.2

local EntryController = {}

EntryController.name = "EntryController"
EntryController.playingChanged = Signal.new() :: Signal.Signal<boolean>

-- Cambia con cada estado nuevo: una secuencia vieja deja de actuar.
local sequence = 0
local playing = false
local lastStatus: Payloads.RunStatus = "hub"

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function hold(frozen: boolean)
	local body = root()
	if body then
		body.Anchored = frozen
	end
	GuiService.TouchControlsEnabled = not frozen
end

local function setPlaying(value: boolean)
	if playing ~= value then
		playing = value
		EntryController.playingChanged.fire(value)
	end
end

local function stop()
	ShotCamera.stop()
	BugController.stage(nil)
	hold(false)
	setPlaying(false)
end

local function dive()
	local ground = BugController.anchor()
	if not ground then
		return
	end
	local base = Vector3.new(0, Run.surfaceHeight, 0) + Hub.portalPosition
	local portal = Portal.centerFor(base)
	local from = ground.Position
	if (from - base).Magnitude > MAX_LEAP then
		from = base + Vector3.new(0, 0, 16)
	end
	local start = (workspace.CurrentCamera :: Camera).CFrame
	local began = os.clock()
	BugController.stage(function()
		return EntryShots.leap(from, portal, os.clock() - began)
	end)
	ShotCamera.play(function(time)
		return EntryShots.diveCamera(start, portal, time)
	end)
	Sounds.play(Audio.dash)
	task.wait(EntryShots.diveSeconds)
	Effects.celebrate(portal)
end

local function enter(state: Payloads.RunState, token: number)
	setPlaying(true)
	hold(true)
	if WorldController.inHub() then
		dive()
	end
	if token ~= sequence then
		return
	end
	Iris.close()
	if token ~= sequence then
		return
	end
	WorldController.show(state.origin, false)
	hold(false)
	RunController.confirmArena(state.runId)
end

local function land(token: number)
	task.wait(EntryShots.fallSeconds)
	local ground = BugController.anchor()
	if token ~= sequence or not ground then
		return
	end
	Effects.shockwave(ground.Position + Vector3.new(0, 0.4, 0), 20)
	Effects.celebrate(ground.Position + Vector3.new(0, 1.5, 0))
	CameraController.shake(LANDING_SHAKE)
	Sounds.play(Audio.bossHit)
end

local function arrive(token: number)
	setPlaying(true)
	hold(true)
	local began = os.clock()
	BugController.stage(function()
		local ground = BugController.anchor() or CFrame.identity
		return EntryShots.drop(ground, os.clock() - began)
	end)
	ShotCamera.play(function(time)
		local ground = BugController.anchor() or CFrame.identity
		local distance, lift = CameraController.framing()
		return EntryShots.arriveCamera(ground, distance, lift, time)
	end)
	Iris.open()
	ArrivalTitle.show(Biomes.byId[Run.biomeId].displayName)
	land(token)
	task.wait(EntryShots.arriveSeconds - EntryShots.fallSeconds)
	if token == sequence then
		stop()
	end
end

local function onState(state: Payloads.RunState)
	sequence += 1
	local token = sequence
	local previous = lastStatus
	lastStatus = state.status
	if state.status == "preparing" then
		task.spawn(enter, state, token)
	elseif state.status == "active" then
		task.spawn(arrive, token)
	else
		stop()
		if previous == "active" then
			Iris.cover()
		end
		Iris.open()
	end
end

function EntryController.init()
	RunController.stateChanged.connect(onState)
end

return EntryController
