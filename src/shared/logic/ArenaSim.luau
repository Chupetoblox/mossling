--!strict
-- Simulación autoritativa de una arena. Pura: recibe posición y azar, devuelve eventos.
-- Las coordenadas son relativas al centro de la arena (plano x/z).

local Biomes = require("../config/Biomes")
local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local Behaviours = require("./Behaviours")
local Combat = require("./Combat")
local Director = require("./Director")
local Health = require("./Health")
local Leveling = require("./Leveling")
local Metamorphosis = require("./Metamorphosis")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events
type Random = ArenaState.Random

export type Input = {
	x: number,
	z: number,
}

local FOOD = ArenaState.foodKind

local ArenaSim = {}

function ArenaSim.new(
	biome: Biomes.Biome,
	evolution: { [string]: number },
	random: Random
): (State, Events)
	local state = ArenaState.new(evolution)
	local events = ArenaState.newEvents()
	for _, distance in Run.starterFoodDistances do
		ArenaState.add(state, events, FOOD, 0, -distance)
	end
	while state.foodCount < biome.foodCount do
		local x, z = Director.randomPoint(biome.arenaRadius * 0.9, random)
		ArenaState.add(state, events, FOOD, x, z)
	end
	return state, events
end

-- Con cartas, metamorfosis o la run terminada, la arena queda quieta.
function ArenaSim.isFrozen(state: State): boolean
	return state.offer ~= nil or state.metamorphosis > 0 or state.outcome ~= nil
end

-- Distancia extra que puede dar un impulso; se recarga al ritmo de su cooldown.
local function dashSlack(state: State, dt: number): number
	if state.stats.dashCooldown <= 0 then
		return 0
	end
	local full = Run.dash.speed * Run.dash.seconds
	local recharged = state.dashSlack + full * dt / state.stats.dashCooldown
	return math.min(recharged, full)
end

-- El jugador "validado" avanza hacia donde dice estar, nunca más rápido de lo posible.
local function trackPlayer(state: State, input: Input, dt: number)
	local dx, dz = input.x - state.x, input.z - state.z
	local distance = math.sqrt(dx * dx + dz * dz)
	local reach = state.stats.walkSpeed * Run.speedTolerance * dt
	state.dashSlack = dashSlack(state, dt)
	local extra = math.clamp(distance - reach, 0, state.dashSlack)
	state.dashSlack -= extra
	reach += extra
	local ratio = if distance > reach then reach / distance else 1
	state.x += dx * ratio
	state.z += dz * ratio
end

-- Antenas: los bocados cercanos se deslizan hacia el bicho.
local function attract(state: State, entity: ArenaState.Entity, dt: number)
	local dx, dz = state.x - entity.x, state.z - entity.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > state.stats.magnetRadius or distance < 0.01 then
		return
	end
	local step = math.min(Run.magnetPullSpeed * dt, distance) / distance
	entity.x += dx * step
	entity.z += dz * step
	entity.moved = true
end

local function eat(state: State, events: Events, random: Random)
	local reach = Run.eatRadius * Progression.bodyScale(state.size, state.formId)
	for _, entity in state.entities do
		if entity.kind == FOOD then
			local dx, dz = entity.x - state.x, entity.z - state.z
			if dx * dx + dz * dz <= reach * reach then
				ArenaState.remove(state, events, entity, "eaten")
				events.gained += entity.value
				state.size += entity.value
				Health.heal(state, Run.healPerFood)
			end
		end
	end
	if events.gained > 0 then
		Leveling.grant(state, events.gained, random)
	end
end

local function moveEntities(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	dt: number,
	random: Random
)
	Behaviours.step(state, events, biome.arenaRadius * 0.95, dt, random)
	if state.stats.magnetRadius > 0 then
		for _, entity in state.entities do
			if entity.kind == FOOD then
				attract(state, entity, dt)
			end
		end
	end
end

function ArenaSim.step(
	state: State,
	biome: Biomes.Biome,
	input: Input,
	dt: number,
	random: Random
): Events
	local events = ArenaState.newEvents()
	if state.metamorphosis > 0 then
		Metamorphosis.tick(state, events, dt)
		return events
	end
	if ArenaSim.isFrozen(state) then
		return events
	end
	state.elapsed += dt
	trackPlayer(state, input, dt)
	Director.step(state, events, biome, dt, random)
	moveEntities(state, events, biome, dt, random)
	Health.tick(state, dt)
	Health.contact(state, events)
	if state.outcome then
		return events
	end
	eat(state, events, random)
	Combat.step(state, events, dt)
	if not state.outcome then
		Metamorphosis.begin(state, events)
	end
	return events
end

return ArenaSim
