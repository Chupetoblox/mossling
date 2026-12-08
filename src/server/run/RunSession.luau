--!strict
-- Una run de un jugador: avanza la simulación y publica lo que cambió.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared.config.Biomes)
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local ArenaSim = require(Shared.logic.ArenaSim)
local Snapshot = require(Shared.logic.Snapshot)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)

export type RunSession = {
	player: Player,
	runId: number,
	slot: number,
	origin: Vector3,
	status: Payloads.RunStatus,
	state: ArenaSim.State?,
	random: Random,
	snapshotTimer: number,
}

local RunSessionModule = {}

local function biome(): Biomes.Biome
	return Biomes.byId[Run.biomeId]
end

local function roll(session: RunSession): () -> number
	return function()
		return session.random:NextNumber()
	end
end

local function publishState(session: RunSession)
	local payload: Payloads.RunState = {
		status = session.status,
		runId = session.runId,
		origin = session.origin,
	}
	ServerNet.send(Remotes.runState, session.player, payload)
end

local function publishEntities(session: RunSession, events: ArenaSim.Events)
	if #events.spawned == 0 and #events.removed == 0 then
		return
	end
	local spawned: { Payloads.SpawnedEntity } = {}
	for _, entity in events.spawned do
		table.insert(spawned, { id = entity.id, kind = entity.kind, x = entity.x, z = entity.z })
	end
	local payload: Payloads.EntityChanges = {
		runId = session.runId,
		spawned = spawned,
		removed = events.removed,
	}
	ServerNet.send(Remotes.entityChanges, session.player, payload)
end

local function publishProgress(session: RunSession, size: number, events: ArenaSim.Events)
	if events.gained == 0 and not events.bitten then
		return
	end
	local progress: Payloads.RunProgress =
		{ size = size, gained = events.gained, bitten = events.bitten }
	ServerNet.send(Remotes.runProgress, session.player, progress)
end

local function publishSnapshot(session: RunSession, state: ArenaSim.State)
	local positions = {}
	for _, entity in state.entities do
		if entity.kind ~= ArenaSim.foodKind then
			table.insert(positions, { id = entity.id, x = entity.x, z = entity.z })
		end
	end
	for _, packet in Snapshot.encode(state.elapsed, positions) do
		ServerNet.send(Remotes.entitySnapshot, session.player, packet)
	end
end

function RunSessionModule.new(
	player: Player,
	runId: number,
	slot: number,
	origin: Vector3
): RunSession
	local session: RunSession = {
		player = player,
		runId = runId,
		slot = slot,
		origin = origin,
		status = "preparing",
		state = nil,
		random = Random.new(),
		snapshotTimer = 0,
	}
	publishState(session)
	return session
end

-- El cliente ya armó la arena: se mueve el personaje y arranca la simulación.
function RunSessionModule.activate(session: RunSession, character: Model)
	local state, events = ArenaSim.new(biome(), roll(session))
	session.state = state
	session.status = "active"
	character:PivotTo(CFrame.new(session.origin + Vector3.new(0, 3, 0)))
	character:SetAttribute(CharacterConfig.sizeAttribute, 0)
	publishState(session)
	publishEntities(session, events)
end

local function readInput(session: RunSession): ArenaSim.Input?
	local character = session.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil
	end
	local offset = root.Position - session.origin
	return { x = offset.X, z = offset.Z, walkSpeed = Run.baseWalkSpeed }
end

function RunSessionModule.step(session: RunSession, dt: number)
	local state = session.state
	local input = state and readInput(session)
	if not state or not input then
		return
	end
	local events = ArenaSim.step(state, biome(), input, dt, roll(session))
	if events.gained > 0 then
		local character = session.player.Character :: Model
		character:SetAttribute(CharacterConfig.sizeAttribute, state.size)
	end
	publishEntities(session, events)
	publishProgress(session, state.size, events)

	session.snapshotTimer += dt
	if session.snapshotTimer >= 1 / Run.snapshotRate then
		session.snapshotTimer %= 1 / Run.snapshotRate
		publishSnapshot(session, state)
	end
end

-- Avisa al cliente que vuelve al hub.
function RunSessionModule.close(session: RunSession)
	session.status = "hub"
	session.state = nil
	publishState(session)
end

return RunSessionModule
