--!strict
-- Estadísticas efectivas de una run: base + mutaciones + sinergias + árbol permanente.

local Mutations = require("../config/Mutations")
local Run = require("../config/Run")
local Economy = require("./Economy")

-- 0 en una habilidad significa que todavía no se tiene.
export type Stats = {
	walkSpeed: number,
	biteDamage: number,
	xpGain: number,
	magnetRadius: number,
	venomDps: number,
	venomRadius: number,
	pollenDamage: number,
	pollenCooldown: number,
	pollenCount: number,
	pulseDamage: number,
	pulseCooldown: number,
	pulseRadius: number,
	dashCooldown: number,
	glideFallSpeed: number,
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

local function applyAttacks(stats: Stats, owned: { [string]: number })
	local venom = levelValues(owned, "venom")
	if venom then
		stats.venomDps, stats.venomRadius = venom.damagePerSecond, venom.radius
	end
	local pollen = levelValues(owned, "pollenShot")
	if pollen then
		stats.pollenDamage = pollen.damage
		stats.pollenCooldown = pollen.cooldownSeconds
		stats.pollenCount = pollen.projectiles
	end
	local pulse = levelValues(owned, "fireflyPulse")
	if pulse then
		stats.pulseDamage = pulse.damage
		stats.pulseCooldown = pulse.cooldownSeconds
		stats.pulseRadius = pulse.radius
	end
end

local function applyBody(stats: Stats, owned: { [string]: number })
	local mandibles = levelValues(owned, "mandibles")
	if mandibles then
		stats.biteDamage *= mandibles.damageMultiplier
	end
	local legs = levelValues(owned, "extraLegs")
	if legs then
		stats.walkSpeed *= legs.speedMultiplier
	end
	local antennae = levelValues(owned, "antennae")
	if antennae then
		stats.magnetRadius = antennae.magnetRadius
	end
	local shell = levelValues(owned, "shell")
	if shell then
		stats.shield, stats.shieldRecharge = shell.shield, shell.rechargeSeconds
	end
	local wings = levelValues(owned, "wings")
	if wings then
		stats.dashCooldown = wings.dashCooldownSeconds
		stats.glideFallSpeed = wings.glideFallSpeed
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
	formDamage: number,
	formSpeed: number,
	evolution: { [string]: number }
): Stats
	local stats: Stats = {
		walkSpeed = Run.baseWalkSpeed * formSpeed * Economy.statMultiplier(evolution, "moveSpeed"),
		biteDamage = Run.bite.damage * formDamage,
		xpGain = Economy.statMultiplier(evolution, "xpGain"),
		magnetRadius = 0,
		venomDps = 0,
		venomRadius = 0,
		pollenDamage = 0,
		pollenCooldown = 0,
		pollenCount = 0,
		pulseDamage = 0,
		pulseCooldown = 0,
		pulseRadius = 0,
		dashCooldown = 0,
		glideFallSpeed = 0,
		shield = 0,
		shieldRecharge = 0,
	}
	applyBody(stats, owned)
	applyAttacks(stats, owned)
	applySynergies(stats, owned)
	return stats
end

return Stats
