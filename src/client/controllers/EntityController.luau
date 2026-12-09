--!strict
-- Dibuja bocados y enemigos de la arena con pooling e interpolación.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local Species = require(Shared.config.Species)
local Progression = require(Shared.logic.Progression)
local Snapshot = require(Shared.logic.Snapshot)
local Signal = require(Shared.util.Signal)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local BossView = require(script.Parent.Parent.view.BossView)
local Effects = require(script.Parent.Parent.view.Effects)
local Models = require(script.Parent.Parent.view.Models)
local Props = require(script.Parent.Parent.world.Props)
local Rig = require(script.Parent.Parent.view.Rig)
local Sparkle = require(script.Parent.Parent.view.Sparkle)
local RunController = require(script.Parent.RunController)

type View = {
	kind: number,
	rig: Rig.Rig,
	from: Vector3,
	to: Vector3,
	progress: number,
	heading: CFrame,
	-- Aro en el piso que marca lo que se puede comer.
	ring: Part?,
	-- Brillo de las variantes doradas.
	sparkle: Part?,
	-- Algo quieto solo se vuelve a dibujar cuando cambió.
	dirty: boolean,
}

-- Un poco más que el intervalo entre snapshots para absorber la variación de red.
local INTERPOLATION_SECONDS = 1.25 / Run.snapshotRate
-- Los bichos se dibujan algo más chicos que su modelo para no tapar al jugador.
local CRITTER_SCALE = 0.75
-- El jefe tiene que verse gigante incluso al lado de la mantis.
local BOSS_SCALE = 1.6
-- Más allá de esta distancia a la cámara se actualiza un cuadro de cada tres.
local NEAR_DISTANCE = 80
local FAR_STRIDE = 3
-- Lo que todavía no se puede comer se ve apagado.
local DULL = Color3.fromRGB(96, 104, 92)
local DULL_AMOUNT = 0.55
local GLOW = Color3.fromRGB(255, 244, 150)
local POLLEN = Species.byId.pollen.netId
local WASP = Species.byId.wasp.netId
local BOSS = Species.byId.wolfSpider.netId

local EntityController = {}

EntityController.name = "EntityController"
-- Un bocado o enemigo desapareció: "eaten" o "defeated".
EntityController.removed = Signal.new() :: Signal.Signal<string>

local player = Players.LocalPlayer
local views: { [number]: View } = {}
local tier = 1
local pools: { [number]: { Rig.Rig } } = {}
local folder = Instance.new("Folder")
local lastSnapshotTime = 0
local frame = 0

-- Sin sombras propias salvo el jefe: cientos de sombras en movimiento cuestan caro.
local function buildRig(kind: number): Rig.Rig
	local species = Species.byNetId[kind]
	local pieces = Models.pieces(species.id)
	if species.behaviour ~= "still" then
		local scale = if kind == BOSS then BOSS_SCALE else CRITTER_SCALE
		for _, piece in pieces do
			piece.size *= scale
			piece.offset = piece.offset.Rotation + piece.offset.Position * scale
		end
	end
	local rig = Rig.build(species.id, pieces)
	if kind ~= BOSS then
		for _, part in rig.parts do
			part.CastShadow = false
		end
	end
	return rig
end

local function takeRig(kind: number): Rig.Rig
	local pool = pools[kind]
	local rig = pool and table.remove(pool)
	return rig or buildRig(kind)
end

local function createRing(radius: number): Part
	local size = Vector3.new(radius * 2.8, 0.3, radius * 2.8)
	local ring = Props.ellipsoid(folder, size, CFrame.identity, GLOW)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.65
	ring.CastShadow = false
	return ring
end

-- Comestible: colores vivos y aro. Todavía no: apagado, salvo lo que lastima.
local function mark(view: View)
	local species = Species.byNetId[view.kind]
	local edible = species.tier <= tier
	local dull = not edible and species.contactDamage == 0 and view.kind ~= BOSS
	Rig.tint(view.rig, DULL, if dull then DULL_AMOUNT else 0)
	local wanted = edible and view.kind ~= POLLEN
	if wanted and not view.ring then
		view.ring = createRing(species.radius)
	elseif not wanted and view.ring then
		view.ring:Destroy()
		view.ring = nil
	end
	view.dirty = true
end

local function release(id: number)
	local view = views[id]
	if view then
		views[id] = nil
		view.rig.model.Parent = nil
		if view.ring then
			view.ring:Destroy()
		end
		if view.sparkle then
			view.sparkle:Destroy()
		end
		if view.kind == BOSS then
			BossView.clear()
			Rig.hideGroups(view.rig, 0)
		end
		local pool = pools[view.kind] or {}
		pools[view.kind] = pool
		table.insert(pool, view.rig)
	end
end

local function releaseAll()
	for id in views do
		release(id)
	end
	lastSnapshotTime = 0
end

local function worldPosition(x: number, z: number): Vector3
	return RunController.get().origin + Vector3.new(x, 0, z)
end

local function spawn(entity: Payloads.SpawnedEntity)
	release(entity.id)
	local rig = takeRig(entity.kind)
	rig.model.Parent = folder
	local position = worldPosition(entity.x, entity.z)
	local view: View = {
		kind = entity.kind,
		rig = rig,
		from = position,
		to = position,
		progress = 1,
		heading = CFrame.identity,
		ring = nil,
		sparkle = if entity.shiny then Sparkle.attach(folder) else nil,
		dirty = true,
	}
	views[entity.id] = view
	mark(view)
end

local function applyChanges(changes: Payloads.EntityChanges)
	if changes.runId ~= RunController.get().runId then
		return
	end
	-- Primero las altas: algo puede aparecer y ser comido en el mismo paso del server.
	for _, entity in changes.spawned do
		spawn(entity)
	end
	for _, removed in changes.removed do
		local view = views[removed.id]
		if view then
			local position = view.to + Vector3.new(0, 1.2, 0)
			if view.sparkle then
				Effects.celebrate(position)
			elseif removed.reason == "defeated" then
				Effects.poof(position)
			else
				Effects.munch(position)
			end
			release(removed.id)
			EntityController.removed.fire(removed.reason)
		end
	end
end

local function applySnapshot(packet: buffer)
	local time, positions = Snapshot.decode(packet)
	-- Un paquete viejo que llega tarde se descarta.
	if time < lastSnapshotTime then
		return
	end
	lastSnapshotTime = time
	for _, position in positions do
		local view = views[position.id]
		if view then
			view.from = view.from:Lerp(view.to, view.progress)
			view.to = worldPosition(position.x, position.z)
			view.progress = 0
			view.dirty = true
			local direction = view.to - view.from
			if direction.Magnitude > 0.05 then
				view.heading = CFrame.lookAt(Vector3.zero, direction)
			end
		end
	end
end

-- Caminan a saltitos y las avispas flotan.
local function lift(view: View, id: number, now: number): number
	if view.kind == WASP then
		return 1.6 + math.sin(now * 5 + id) * 0.35
	end
	return math.abs(math.sin(now * 7 + id)) * 0.3
end

local function pose(view: View, id: number, now: number, dt: number): CFrame
	view.progress = math.min(view.progress + dt / INTERPOLATION_SECONDS, 1)
	local position = view.from:Lerp(view.to, view.progress)
	view.dirty = view.progress < 1
	if view.ring then
		view.ring.Position = position + Vector3.new(0, 0.2, 0)
	end
	if view.sparkle then
		view.sparkle.Position = position + Vector3.new(0, 1.6, 0)
	end
	if view.kind == BOSS then
		return BossView.pose(view.rig, position, view.heading, now)
	elseif view.kind == POLLEN then
		local float = 1.2 + math.sin(now * 3 + id) * 0.3
		return CFrame.new(position + Vector3.new(0, float, 0)) * CFrame.Angles(0, now + id, 0)
	elseif Species.byNetId[view.kind].behaviour == "still" then
		return CFrame.new(position) * CFrame.Angles(0, id, 0)
	end
	return CFrame.new(position + Vector3.new(0, lift(view, id, now), 0)) * view.heading
end

-- Al transformarse cambia lo que se puede comer.
local function refreshMenu()
	local character = player.Character
	local form = character and character:GetAttribute(CharacterConfig.formAttribute)
	local current = Progression.tier(form :: any)
	if current ~= tier then
		tier = current
		for _, view in views do
			mark(view)
		end
	end
end

local function render(dt: number)
	frame += 1
	refreshMenu()
	local now = os.clock()
	local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	for id, view in views do
		local animated = view.kind == POLLEN or Species.byNetId[view.kind].behaviour ~= "still"
		if not animated and not view.dirty then
			continue
		end
		if view.kind == BOSS or (view.to - eye).Magnitude < NEAR_DISTANCE then
			Rig.place(view.rig, pose(view, id, now, dt), parts, cframes)
		elseif view.dirty or (id + frame) % FAR_STRIDE == 0 then
			Rig.place(view.rig, pose(view, id, now, dt * FAR_STRIDE), parts, cframes)
		end
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function EntityController.positionOf(id: number): Vector3?
	local view = views[id]
	return view and view.to
end

function EntityController.init()
	folder.Name = "ArenaEntities"
	folder.Parent = workspace
	ClientNet.listen(Remotes.entityChanges, applyChanges)
	ClientNet.listen(Remotes.entitySnapshot, applySnapshot)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			releaseAll()
		end
	end)
	RunController.vitalsChanged.connect(function(vitals)
		if vitals.boss then
			BossView.set(vitals.boss.mode, vitals.boss.hits)
		end
	end)
end

function EntityController.start()
	RunService:BindToRenderStep("Entities", Enum.RenderPriority.Character.Value + 2, render)
end

return EntityController
