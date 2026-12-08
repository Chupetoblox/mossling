--!strict
-- Ataques automáticos del bicho: mordisco, aura de veneno, polen y pulso de luz.

local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events
type Target = { entity: ArenaState.Entity, gap: number }

local Combat = {}

-- Enemigos cuyo borde está dentro del alcance, del más cercano al más lejano.
local function targetsWithin(state: State, reach: number): { Target }
	local targets: { Target } = {}
	for _, entity in state.entities do
		local enemy = ArenaState.enemyOf(entity)
		if enemy then
			local dx, dz = entity.x - state.x, entity.z - state.z
			local gap = math.sqrt(dx * dx + dz * dz) - enemy.radius
			if gap <= reach then
				table.insert(targets, { entity = entity, gap = gap })
			end
		end
	end
	table.sort(targets, function(a, b)
		return a.gap < b.gap or (a.gap == b.gap and a.entity.id < b.entity.id)
	end)
	return targets
end

local function bite(state: State, events: Events, dt: number)
	state.biteCooldown = math.max(state.biteCooldown - dt, 0)
	if state.biteCooldown > 0 then
		return
	end
	local target =
		targetsWithin(state, Run.bite.range * Progression.bodyScale(state.size, state.formId))[1]
	if target then
		state.biteCooldown = Run.bite.cooldownSeconds
		events.bitten = target.entity.id
		ArenaState.damage(state, events, target.entity, state.stats.biteDamage)
	end
end

local function venom(state: State, events: Events, dt: number)
	if state.stats.venomDps <= 0 then
		return
	end
	for _, target in targetsWithin(state, state.stats.venomRadius) do
		ArenaState.damage(state, events, target.entity, state.stats.venomDps * dt)
	end
end

local function pollen(state: State, events: Events, dt: number)
	local stats = state.stats
	state.pollenCooldown = math.max(state.pollenCooldown - dt, 0)
	if stats.pollenCount <= 0 or state.pollenCooldown > 0 then
		return
	end
	local targets = targetsWithin(state, Run.pollenRange)
	for index = 1, math.min(stats.pollenCount, #targets) do
		table.insert(events.shots, targets[index].entity.id)
		ArenaState.damage(state, events, targets[index].entity, stats.pollenDamage)
	end
	if #targets > 0 then
		state.pollenCooldown = stats.pollenCooldown
	end
end

local function pulse(state: State, events: Events, dt: number)
	local stats = state.stats
	state.pulseCooldown = math.max(state.pulseCooldown - dt, 0)
	if stats.pulseRadius <= 0 or state.pulseCooldown > 0 then
		return
	end
	local targets = targetsWithin(state, stats.pulseRadius)
	if #targets == 0 then
		return
	end
	state.pulseCooldown = stats.pulseCooldown
	events.pulsed = true
	for _, target in targets do
		ArenaState.damage(state, events, target.entity, stats.pulseDamage)
	end
end

function Combat.step(state: State, events: Events, dt: number)
	bite(state, events, dt)
	venom(state, events, dt)
	pollen(state, events, dt)
	pulse(state, events, dt)
end

return Combat
