--!strict
-- Monta el escenario y la iluminación.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared.config.Biomes)
local GoldenHour = require(Shared.config.GoldenHour)
local MeadowBuilder = require(script.Parent.Parent.world.MeadowBuilder)

-- Altura de la superficie jugable (ver Ground.build).
local MEADOW_ORIGIN = Vector3.new(0, 2, 0)

local WorldService = {}

WorldService.name = "WorldService"

local function assign(instance: Instance, properties: { [string]: any })
	for property, value in properties do
		(instance :: any)[property] = value
	end
end

local function applyLighting()
	assign(Lighting, GoldenHour.lighting)
	for _, effect in GoldenHour.effects do
		local instance = Instance.new(effect.className)
		assign(instance, effect.properties)
		instance.Parent = Lighting
	end
end

local function addSpawn(parent: Instance)
	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Anchored = true
	spawnPoint.CanCollide = false
	spawnPoint.Transparency = 1
	spawnPoint.Size = Vector3.new(8, 1, 8)
	spawnPoint.CFrame = CFrame.new(MEADOW_ORIGIN + Vector3.new(0, 0.5, 0))
	spawnPoint.Duration = 0
	spawnPoint.Parent = parent
end

function WorldService.init()
	applyLighting()
	local meadow = MeadowBuilder.build(MEADOW_ORIGIN, Biomes.byId.daisyMeadow.arenaRadius)
	addSpawn(meadow)
end

return WorldService
