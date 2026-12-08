--!strict
-- Simulación autoritativa de una arena. Pura: recibe posición y azar, devuelve eventos.
-- Las coordenadas son relativas al centro de la arena (plano x/z).

local Biomes = require("../config/Biomes")
local Enemies = require("../config/Enemies")
local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local Combat = require("./Combat")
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

-- Punto uniforme dentro del disco jugable.
local function randomPoint(radius: number, random: Random): (number, number)
	local angle = random() * math.pi * 2
	local distance = math.sqrt(random()) * radius
	return math.cos(angle) * distance, math.sin(angle) * distance
end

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
		local x, z = randomPoint(biome.arenaRadius * 0.9, random)
		ArenaState.add(state, events, FOOD, x, z)
	end
	return state, events
end

-- Mientras se elige una carta o dura la metamorfosis, la arena queda quieta.
function ArenaSim.isFrozen(state: State): boolean
	return state.offer ~= nil or state.metamorphosis > 0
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

local function currentPhase(state: State, biome: Biomes.Biome): Biomes.Phase
	local result = biome.phases[1]
	for index = 2, math.min(Run.unlockedPhases, #biome.phases) do
		if state.elapsed >= biome.phases[index].startsAt then
			result = biome.phases[index]
		end
	end
	return result
end

local function pickKind(phase: Biomes.Phase, random: Random): number
	-- Orden fijo para que el mismo azar elija siempre lo mismo.
	local ids = {}
	local total = 0
	for id, weight in phase.weights do
		table.insert(ids, id)
		total += weight
	end
	table.sort(ids)
	local roll = random() * total
	for _, id in ids do
		roll -= phase.weights[id]
		if roll < 0 then
			return Enemies.byId[id].netId
		end
	end
	return Enemies.byId[ids[#ids]].netId
end

local function spawnEnemy(state: State, events: Events, biome: Biomes.Biome, random: Random)
	local x, z = randomPoint(biome.arenaRadius * 0.92, random)
	local dx, dz = x - state.x, z - state.z
	if dx * dx + dz * dz >= Run.enemySpawnClearance ^ 2 then
		ArenaState.add(state, events, pickKind(currentPhase(state, biome), random), x, z)
		state.enemyBudget -= 1
	end
end

local function replenish(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	dt: number,
	random: Random
)
	local phase = currentPhase(state, biome)
	state.foodBudget = math.min(state.foodBudget + Run.foodPerSecond * dt, 1)
	if state.foodBudget >= 1 and state.foodCount < biome.foodCount then
		local x, z = randomPoint(biome.arenaRadius * 0.9, random)
		ArenaState.add(state, events, FOOD, x, z)
		state.foodBudget -= 1
	end
	state.enemyBudget = math.min(state.enemyBudget + phase.spawnPerSecond * dt, 1)
	if state.enemyBudget >= 1 and state.enemyCount < phase.maxAlive then
		spawnEnemy(state, events, biome, random)
	end
end

local function wander(entity: ArenaState.Entity, radius: number, dt: number, random: Random)
	local enemy = ArenaState.enemyOf(entity) :: Enemies.Enemy
	entity.turnIn -= dt
	if entity.turnIn <= 0 then
		entity.heading = random() * math.pi * 2
		entity.turnIn = 1 + random() * 2
	end
	entity.x += math.cos(entity.heading) * enemy.speed * dt
	entity.z += math.sin(entity.heading) * enemy.speed * dt
	if entity.x * entity.x + entity.z * entity.z > radius * radius then
		-- Vuelve hacia el centro al tocar el borde.
		entity.heading = math.atan2(-entity.z, -entity.x)
		entity.turnIn = 1
	end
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
	local reach = Run.eatRadius * Progression.visualScale(state.size)
	for _, entity in state.entities do
		if entity.kind == FOOD then
			local dx, dz = entity.x - state.x, entity.z - state.z
			if dx * dx + dz * dz <= reach * reach then
				ArenaState.remove(state, events, entity, "eaten")
				events.gained += entity.value
				state.size += entity.value
			end
		end
	end
	if events.gained > 0 then
		Leveling.grant(state, events.gained, random)
	end
end

local function moveEntities(state: State, biome: Biomes.Biome, dt: number, random: Random)
	for _, entity in state.entities do
		if entity.kind ~= FOOD then
			wander(entity, biome.arenaRadius * 0.95, dt, random)
		elseif state.stats.magnetRadius > 0 then
			attract(state, entity, dt)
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
	replenish(state, events, biome, dt, random)
	moveEntities(state, biome, dt, random)
	eat(state, events, random)
	Combat.step(state, events, dt)
	Metamorphosis.begin(state, events)
	return events
end

return ArenaSim
