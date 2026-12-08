--!strict
-- Dibuja bocados y enemigos de la arena con pooling e interpolación.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Enemies = require(Shared.config.Enemies)
local Run = require(Shared.config.Run)
local ArenaState = require(Shared.logic.ArenaState)
local Snapshot = require(Shared.logic.Snapshot)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local Effects = require(script.Parent.Parent.view.Effects)
local Models = require(script.Parent.Parent.view.Models)
local Rig = require(script.Parent.Parent.view.Rig)
local RunController = require(script.Parent.RunController)

type View = {
	kind: number,
	rig: Rig.Rig,
	from: Vector3,
	to: Vector3,
	progress: number,
	heading: CFrame,
	hit: number,
}

local MODEL_BY_KIND: { [number]: () -> { Rig.Piece } } = {
	[ArenaState.foodKind] = Models.morsel,
	[Enemies.byId.aphid.netId] = Models.aphid,
}
-- Un poco más que el intervalo entre snapshots para absorber la variación de red.
local INTERPOLATION_SECONDS = 1.25 / Run.snapshotRate

local EntityController = {}

EntityController.name = "EntityController"

local views: { [number]: View } = {}
local pools: { [number]: { Rig.Rig } } = {}
local folder = Instance.new("Folder")
local lastSnapshotTime = 0

local function takeRig(kind: number): Rig.Rig
	local pool = pools[kind]
	local rig = pool and table.remove(pool)
	return rig or Rig.build(`Entity{kind}`, MODEL_BY_KIND[kind]())
end

local function release(id: number)
	local view = views[id]
	if view then
		views[id] = nil
		view.rig.model.Parent = nil
		Rig.setScale(view.rig, 1)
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
	views[entity.id] = {
		kind = entity.kind,
		rig = rig,
		from = position,
		to = position,
		progress = 1,
		heading = CFrame.identity,
		hit = 0,
	}
end

local function applyChanges(changes: Payloads.EntityChanges)
	if changes.runId ~= RunController.get().runId then
		return
	end
	for _, removed in changes.removed do
		local view = views[removed.id]
		if view then
			local position = view.to + Vector3.new(0, 1.2, 0)
			if removed.reason == "defeated" then
				Effects.poof(position)
			else
				Effects.munch(position)
			end
			release(removed.id)
		end
	end
	for _, entity in changes.spawned do
		spawn(entity)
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
			local direction = view.to - view.from
			if direction.Magnitude > 0.05 then
				view.heading = CFrame.lookAt(Vector3.zero, direction)
			end
		end
	end
end

local function pose(view: View, id: number, now: number, dt: number): CFrame
	view.progress = math.min(view.progress + dt / INTERPOLATION_SECONDS, 1)
	local position = view.from:Lerp(view.to, view.progress)
	if view.kind == ArenaState.foodKind then
		local float = 1.2 + math.sin(now * 3 + id) * 0.3
		return CFrame.new(position + Vector3.new(0, float, 0)) * CFrame.Angles(0, now + id, 0)
	end
	view.hit = math.max(view.hit - dt * 5, 0)
	Rig.setScale(view.rig, 1 - math.sin(view.hit * math.pi) * 0.25)
	local hop = math.abs(math.sin(now * 7 + id)) * 0.3
	return CFrame.new(position + Vector3.new(0, hop, 0)) * view.heading
end

local function render(dt: number)
	local now = os.clock()
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	for id, view in views do
		Rig.place(view.rig, pose(view, id, now, dt), parts, cframes)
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
	RunController.progressed.connect(function(progress)
		local view = progress.bitten and views[progress.bitten]
		if view then
			view.hit = 1
		end
	end)
end

function EntityController.start()
	RunService:BindToRenderStep("Entities", Enum.RenderPriority.Character.Value + 2, render)
end

return EntityController
