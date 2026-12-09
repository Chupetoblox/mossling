--!strict
-- Traduce el estado y los eventos de la arena a mensajes para el cliente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Boss = require(Shared.config.Boss)
local ArenaState = require(Shared.logic.ArenaState)
local Feeding = require(Shared.logic.Feeding)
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
		table.insert(spawned, {
			id = entity.id,
			kind = entity.kind,
			x = entity.x,
			z = entity.z,
			shiny = entity.shiny,
		})
	end
	local payload: Payloads.EntityChanges =
		{ runId = runId, spawned = spawned, removed = events.removed }
	ServerNet.send(Remotes.entityChanges, player, payload)
end

function RunPublisher.progress(player: Player, state: ArenaState.State, events: ArenaState.Events)
	local progress: Payloads.RunProgress = {
		size = state.size,
		gained = events.gained,
		combo = state.combo,
		multiplier = Feeding.multiplier(state),
		comboSeconds = state.comboTime,
	}
	ServerNet.send(Remotes.runProgress, player, progress)
end

function RunPublisher.effects(player: Player, events: ArenaState.Events)
	if events.pulsed or #events.telegraphs > 0 then
		local payload: Payloads.CombatEffects = {
			pulsed = events.pulsed,
			telegraphs = events.telegraphs,
		}
		ServerNet.send(Remotes.combatEffects, player, payload)
	end
end

function RunPublisher.offer(player: Player, runId: number, state: ArenaState.State)
	local choices = state.offer
	if choices then
		local payload: Payloads.MutationOffer = { runId = runId, choices = choices }
		ServerNet.send(Remotes.mutationOffer, player, payload)
	end
end

function RunPublisher.build(player: Player, runId: number, state: ArenaState.State)
	local stats = state.stats
	local payload: Payloads.RunBuild = {
		runId = runId,
		owned = state.owned,
		dashCooldown = stats.dashCooldown,
		pulseRadius = stats.pulseRadius,
	}
	ServerNet.send(Remotes.runBuild, player, payload)
end

function RunPublisher.metamorphosis(player: Player, payload: Payloads.Metamorphosis)
	ServerNet.send(Remotes.metamorphosis, player, payload)
end

local function bossStatus(state: ArenaState.State): Payloads.BossStatus?
	local fight = state.boss
	local entity = fight and state.entities[fight.id]
	if not fight or not entity then
		return nil
	end
	return { id = fight.id, hits = fight.hits, maxHits = Boss.hits, mode = entity.mode :: string }
end

function RunPublisher.vitals(player: Player, runId: number, state: ArenaState.State, hurt: boolean)
	local payload: Payloads.RunVitals = {
		runId = runId,
		elapsed = state.elapsed,
		health = state.health,
		maxHealth = state.maxHealth,
		shield = state.shield,
		hurt = hurt,
		boss = bossStatus(state),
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
		doubled = reward.doubled,
	}
	ServerNet.send(Remotes.runResult, player, payload)
end

function RunPublisher.reviveOffer(player: Player, payload: Payloads.ReviveOffer)
	ServerNet.send(Remotes.reviveOffer, player, payload)
end

function RunPublisher.revived(player: Player, runId: number)
	ServerNet.send(Remotes.revived, player, runId)
end

-- Bichos y bocados en movimiento.
function RunPublisher.snapshot(player: Player, state: ArenaState.State)
	local positions = {}
	for _, entity in state.entities do
		if ArenaState.speciesOf(entity).behaviour ~= "still" or entity.moved then
			table.insert(positions, { id = entity.id, x = entity.x, z = entity.z })
		end
	end
	for _, packet in Snapshot.encode(state.elapsed, positions) do
		ServerNet.send(Remotes.entitySnapshot, player, packet)
	end
end

return RunPublisher
