--!strict
-- Traduce el estado y los eventos de la arena a mensajes para el cliente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ArenaState = require(Shared.logic.ArenaState)
local Progression = require(Shared.logic.Progression)
local Snapshot = require(Shared.logic.Snapshot)
local Terrarium = require(Shared.logic.Terrarium)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)

local RunPublisher = {}

function RunPublisher.state(player: Player, payload: Payloads.RunState)
	ServerNet.send(Remotes.runState, player, payload)
end

function RunPublisher.entities(player: Player, runId: number, events: ArenaState.Events)
	if #events.spawned == 0 and #events.removed == 0 then
		return
	end
	local spawned: { Payloads.SpawnedEntity } = {}
	for _, entity in events.spawned do
		table.insert(spawned, { id = entity.id, kind = entity.kind, x = entity.x, z = entity.z })
	end
	local payload: Payloads.EntityChanges =
		{ runId = runId, spawned = spawned, removed = events.removed }
	ServerNet.send(Remotes.entityChanges, player, payload)
end

function RunPublisher.progress(player: Player, state: ArenaState.State, events: ArenaState.Events)
	local progress: Payloads.RunProgress = {
		size = state.size,
		gained = events.gained,
		bitten = events.bitten,
		level = state.level,
		xp = state.xp,
		xpToNext = Progression.xpToNextLevel(state.level),
	}
	ServerNet.send(Remotes.runProgress, player, progress)
end

function RunPublisher.effects(player: Player, events: ArenaState.Events)
	if #events.shots > 0 or events.pulsed or #events.telegraphs > 0 then
		local payload: Payloads.CombatEffects = {
			shots = events.shots,
			pulsed = events.pulsed,
			telegraphs = events.telegraphs,
		}
		ServerNet.send(Remotes.combatEffects, player, payload)
	end
end

function RunPublisher.offer(player: Player, runId: number, state: ArenaState.State)
	local choices = state.offer
	if choices then
		local payload: Payloads.MutationOffer =
			{ runId = runId, level = state.level, choices = choices }
		ServerNet.send(Remotes.mutationOffer, player, payload)
	end
end

function RunPublisher.build(player: Player, runId: number, state: ArenaState.State)
	local stats = state.stats
	local payload: Payloads.RunBuild = {
		runId = runId,
		owned = state.owned,
		dashCooldown = stats.dashCooldown,
		glideFallSpeed = stats.glideFallSpeed,
		venomRadius = stats.venomRadius,
		pulseRadius = stats.pulseRadius,
	}
	ServerNet.send(Remotes.runBuild, player, payload)
end

function RunPublisher.metamorphosis(player: Player, payload: Payloads.Metamorphosis)
	ServerNet.send(Remotes.metamorphosis, player, payload)
end

function RunPublisher.vitals(player: Player, runId: number, state: ArenaState.State, hurt: boolean)
	local boss = state.bossId and state.entities[state.bossId]
	local payload: Payloads.RunVitals = {
		runId = runId,
		elapsed = state.elapsed,
		health = state.health,
		maxHealth = state.maxHealth,
		shield = state.shield,
		hurt = hurt,
		bossHealth = if boss then boss.health / boss.maxHealth else nil,
	}
	ServerNet.send(Remotes.runVitals, player, payload)
end

function RunPublisher.result(
	player: Player,
	runId: number,
	state: ArenaState.State,
	reward: Terrarium.Reward
)
	local payload: Payloads.RunResult = {
		runId = runId,
		victory = state.outcome == "victory",
		size = state.size,
		formId = state.formId,
		owned = state.owned,
		elapsed = state.elapsed,
		dna = reward.dna,
		joinedTerrarium = reward.joined,
	}
	ServerNet.send(Remotes.runResult, player, payload)
end

-- Enemigos y bocados en movimiento.
function RunPublisher.snapshot(player: Player, state: ArenaState.State)
	local positions = {}
	for _, entity in state.entities do
		if entity.kind ~= ArenaState.foodKind or entity.moved then
			table.insert(positions, { id = entity.id, x = entity.x, z = entity.z })
		end
	end
	for _, packet in Snapshot.encode(state.elapsed, positions) do
		ServerNet.send(Remotes.entitySnapshot, player, packet)
	end
end

return RunPublisher
