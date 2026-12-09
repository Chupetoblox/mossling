--!strict
-- Estadísticas efectivas de una run: base + mutaciones + sinergias + árbol permanente.

local Mutations = require("../config/Mutations")
local Run = require("../config/Run")
local Economy = require("./Economy")

-- 0 en una habilidad significa que todavía no se tiene.
export type Stats = {
	walkSpeed: number,
	sizeGain: number,
	reachMultiplier: number,
	magnetRadius: number,
	comboWindow: number,
	pulseRadius: number,
	pulseCooldown: number,
	dashCooldown: number,
	shield: number,
	shieldRecharge: number,
}

local Stats = {}

local function levelValues(owned: { [string]: number }, id: string): Mutations.MutationLevel?
	for _, mutation in Mutations.list do
		if mutation.id == id then
			return mutation.levels[math.min(owned[id] or 0, Mutations.maxLevel)]
		end
	end
	return nil
end

local function applyEating(stats: Stats, owned: { [string]: number })
	local mouth = levelValues(owned, "mandibles")
	if mouth then
		stats.reachMultiplier = mouth.reachMultiplier
	end
	local antennae = levelValues(owned, "antennae")
	if antennae then
		stats.magnetRadius = antennae.magnetRadius
	end
	local nectar = levelValues(owned, "nectar")
	if nectar then
		stats.sizeGain *= nectar.sizeMultiplier
	end
	local rhythm = levelValues(owned, "rhythm")
	if rhythm then
		stats.comboWindow += rhythm.comboBonusSeconds
	end
	local pulse = levelValues(owned, "fireflyPulse")
	if pulse then
		stats.pulseRadius, stats.pulseCooldown = pulse.radius, pulse.cooldownSeconds
	end
end

local function applyBody(stats: Stats, owned: { [string]: number })
	local legs = levelValues(owned, "extraLegs")
	if legs then
		stats.walkSpeed *= legs.speedMultiplier
	end
	local shell = levelValues(owned, "shell")
	if shell then
		stats.shield, stats.shieldRecharge = shell.shield, shell.rechargeSeconds
	end
	local wings = levelValues(owned, "wings")
	if wings then
		stats.dashCooldown *= wings.dashMultiplier
	end
end

local function applySynergies(stats: Stats, owned: { [string]: number })
	for _, synergy in Mutations.synergies do
		local complete = true
		for _, id in synergy.requires do
			complete = complete and (owned[id] or 0) > 0
		end
		if complete then
			local values = stats :: any
			values[synergy.stat] *= synergy.multiplier
		end
	end
end

function Stats.resolve(
	owned: { [string]: number },
	formSpeed: number,
	evolution: { [string]: number }
): Stats
	local stats: Stats = {
		walkSpeed = Run.baseWalkSpeed * formSpeed * Economy.statMultiplier(evolution, "moveSpeed"),
		sizeGain = Economy.statMultiplier(evolution, "sizeGain"),
		reachMultiplier = 1,
		magnetRadius = Run.baseMagnetRadius,
		comboWindow = Run.combo.windowSeconds,
		pulseRadius = 0,
		pulseCooldown = 0,
		dashCooldown = Run.dash.cooldownSeconds,
		shield = 0,
		shieldRecharge = 0,
	}
	applyBody(stats, owned)
	applyEating(stats, owned)
	applySynergies(stats, owned)
	return stats
end

return Stats
