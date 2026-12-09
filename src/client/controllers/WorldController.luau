--!strict
-- Cada cliente genera su propio escenario: el hub o la arena de su run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared.config.Biomes)
local Run = require(Shared.config.Run)
local Payloads = require(Shared.net.Payloads)
local Signal = require(Shared.util.Signal)
local MeadowBuilder = require(script.Parent.Parent.world.MeadowBuilder)
local RunController = require(script.Parent.RunController)

local WALL_SEGMENTS = 36
-- En el hub el centro queda libre de plantas altas.
local HUB_CLEARING = 40
local HUB_ORIGIN = Vector3.new(0, Run.surfaceHeight, 0)

local WorldController = {}

WorldController.name = "WorldController"
-- Se avisa con true cuando el escenario nuevo es el hub.
WorldController.sceneShown = Signal.new() :: Signal.Signal<boolean>

local scene: Model? = nil
local sceneOrigin: Vector3? = nil

local function playRadius(): number
	return Biomes.byId[Run.biomeId].arenaRadius
end

-- Muro invisible que mantiene al bicho dentro de la arena.
local function addBoundary(parent: Instance, origin: Vector3, radius: number)
	local width = 2 * math.pi * radius / WALL_SEGMENTS + 2
	for index = 1, WALL_SEGMENTS do
		local angle = index / WALL_SEGMENTS * math.pi * 2
		local offset = Vector3.new(math.cos(angle) * radius, 20, math.sin(angle) * radius)
		local wall = Instance.new("Part")
		wall.Anchored = true
		wall.Transparency = 1
		wall.CanQuery = false
		wall.Size = Vector3.new(width, 40, 2)
		wall.CFrame = CFrame.lookAt(origin + offset, origin + Vector3.new(0, 20, 0))
		wall.Parent = parent
	end
end

function WorldController.inHub(): boolean
	return sceneOrigin == HUB_ORIGIN
end

function WorldController.show(origin: Vector3, isHub: boolean)
	if sceneOrigin == origin then
		return
	end
	if scene then
		scene:Destroy()
	end
	-- El terreno es local: borrarlo no afecta a otros jugadores.
	workspace.Terrain:Clear()
	local clearing = if isHub then HUB_CLEARING else 0
	local meadow = MeadowBuilder.build(origin, playRadius(), clearing)
	addBoundary(meadow, origin, playRadius())
	scene, sceneOrigin = meadow, origin
	WorldController.sceneShown.fire(isHub)
end

local function onState(state: Payloads.RunState)
	-- La arena la muestra EntryController, cuando la transición tapó la pantalla.
	if state.status == "hub" then
		WorldController.show(HUB_ORIGIN, true)
	end
end

-- Esconde lo que taparía una toma cercana; devuelve cómo volver a mostrarlo.
function WorldController.clearAround(center: Vector3, radius: number): () -> ()
	local hidden: { BasePart } = {}
	local descendants: { Instance } = if scene then scene:GetDescendants() else {}
	for _, part in descendants do
		if part:IsA("BasePart") then
			local offset = part.Position - center
			local reach = radius + math.max(part.Size.X, part.Size.Z) / 2
			local standsUp = offset.Y + part.Size.Magnitude / 2 > 1.5
			if standsUp and Vector3.new(offset.X, 0, offset.Z).Magnitude < reach then
				part.LocalTransparencyModifier = 1
				table.insert(hidden, part)
			end
		end
	end
	return function()
		for _, part in hidden do
			part.LocalTransparencyModifier = 0
		end
	end
end

function WorldController.init()
	RunController.stateChanged.connect(onState)
end

function WorldController.start()
	onState(RunController.get())
end

return WorldController
