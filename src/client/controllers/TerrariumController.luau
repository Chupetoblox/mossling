--!strict
-- Dibuja en el hub los terrarios de todos los jugadores del server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local Perks = require(Shared.logic.Perks)
local TerrariumLayout = require(Shared.config.TerrariumLayout)
local Terrarium = require(Shared.logic.Terrarium)
local TerrariumPlot = require(script.Parent.Parent.view.TerrariumPlot)
local WorldController = require(script.Parent.WorldController)

-- Más lejos que esto no vale la pena mover a los habitantes.
local ANIMATE_DISTANCE = 120

type Shown = {
	plot: TerrariumPlot.TerrariumPlot,
	restoreScenery: () -> (),
}

local TerrariumController = {}

TerrariumController.name = "TerrariumController"

local shown: { [Player]: Shown } = {}
local inHub = false

local function remove(player: Player)
	local current = shown[player]
	if current then
		current.restoreScenery()
		current.plot.model:Destroy()
		shown[player] = nil
	end
end

local function rebuild(player: Player)
	remove(player)
	local index = player:GetAttribute(CharacterConfig.plotAttribute)
	local text = player:GetAttribute(CharacterConfig.terrariumAttribute)
	if not inHub or type(index) ~= "number" or type(text) ~= "string" then
		return
	end
	local x, z = Terrarium.plotPosition(index)
	local center = Vector3.new(x, Run.surfaceHeight, z)
	local title = if player == Players.LocalPlayer
		then "Your terrarium"
		else `{player.DisplayName}'s terrarium`
	local restore = WorldController.clearAround(center, TerrariumLayout.plotRadius + 1)
	local residents = Terrarium.decode(text)
	local big = player:GetAttribute(CharacterConfig.passAttributes.bigTerrarium) == true
	local slots = Perks.from(false, big).terrariumSlots
	local plot = TerrariumPlot.build(workspace, center, title, residents, slots)
	shown[player] = { plot = plot, restoreScenery = restore }
end

local function watch(player: Player)
	player:GetAttributeChangedSignal(CharacterConfig.terrariumAttribute):Connect(function()
		rebuild(player)
	end)
	player:GetAttributeChangedSignal(CharacterConfig.plotAttribute):Connect(function()
		rebuild(player)
	end)
	local bigTerrarium = CharacterConfig.passAttributes.bigTerrarium
	player:GetAttributeChangedSignal(bigTerrarium):Connect(function()
		rebuild(player)
	end)
	rebuild(player)
end

local function animate()
	local camera = workspace.CurrentCamera
	if not inHub or not camera then
		return
	end
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	local time = os.clock()
	for _, current in shown do
		if (current.plot.center - camera.CFrame.Position).Magnitude < ANIMATE_DISTANCE then
			TerrariumPlot.animate(current.plot, time, parts, cframes)
		end
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

local function onScene(isHub: boolean)
	inHub = isHub
	for _, player in Players:GetPlayers() do
		rebuild(player)
	end
end

function TerrariumController.init()
	WorldController.sceneShown.connect(onScene)
	Players.PlayerRemoving:Connect(remove)
end

function TerrariumController.start()
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	RunService.Heartbeat:Connect(animate)
end

return TerrariumController
