--!strict
-- Parte física del hub: piso de respaldo, punto de aparición y portal de run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Hub = require(Shared.config.Hub)
local Run = require(Shared.config.Run)
local Signal = require(Shared.util.Signal)

local HubService = {}

HubService.name = "HubService"
HubService.portalEntered = Signal.new() :: Signal.Signal<Player>

local function anchored(parent: Instance, name: string, size: Vector3, position: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Transparency = 1
	part.Size = size
	part.Position = position
	part.Parent = parent
	return part
end

-- Sostiene a los personajes mientras cada cliente arma el terreno visible.
local function addFloor(parent: Instance)
	local size = Vector3.new(Hub.floorSize, 4, Hub.floorSize)
	anchored(parent, "Floor", size, Vector3.new(0, Run.surfaceHeight - 2.2, 0))
end

local function addSpawn(parent: Instance)
	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Anchored = true
	spawnPoint.CanCollide = false
	spawnPoint.Transparency = 1
	spawnPoint.Size = Vector3.new(8, 1, 8)
	spawnPoint.Position = Vector3.new(0, Run.surfaceHeight + 0.5, 0)
	spawnPoint.Duration = 0
	spawnPoint.Parent = parent
end

local function addPortalTrigger(parent: Instance)
	local position = Hub.portalPosition + Vector3.new(0, Run.surfaceHeight + 4, 0)
	local trigger = anchored(parent, "PortalTrigger", Vector3.new(7, 8, 2), position)
	trigger.CanCollide = false
	trigger.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent :: Model)
		if player then
			HubService.portalEntered.fire(player)
		end
	end)
end

function HubService.init()
	local hub = Instance.new("Folder")
	hub.Name = "Hub"
	addFloor(hub)
	addSpawn(hub)
	addPortalTrigger(hub)
	hub.Parent = workspace
end

return HubService
