--!strict
-- Simulación autoritativa de una arena. Pura: recibe posición y azar, devuelve eventos.
-- Las coordenadas son relativas al centro de la arena (plano x/z).

local Biomes = require("../config/Biomes")
local Enemies = require("../config/Enemies")
local Run = require("../config/Run")
local Progression = require("./Progression")

export type Random = () -> number

export type Entity = {
	id: number,
	-- 0 = bocado; el resto coincide con Enemies.netId.
	kind: number,
	x: number,
	z: number,
	health: number,
	-- Size que otorga al comerlo (bocados) o al soltarlo (enemigos).
	value: number,
	heading: number,
	turnIn: number,
}

export type Removal = {
	id: number,
	reason: "eaten" | "defeated",
}

export type Events = {
	spawned: { Entity },
	removed: { Removal },
	gained: number,
	bitten: number?,
}

export type State = {
	entities: { [number]: Entity },
	foodCount: number,
	enemyCount: number,
	nextId: number,
	size: number,
	-- Última posición del jugador que el server considera posible.
	x: number,
	z: number,
	elapsed: number,
	biteCooldown: number,
	foodBudget: number,
	enemyBudget: number,
}

export type Input = {
	x: number,
	z: number,
	walkSpeed: number,
}

local FOOD = 0
local MAX_ID = 65535

local ArenaSim = {}

ArenaSim.foodKind = FOOD

local enemiesByKind: { [number]: Enemies.Enemy } = {}
for _, enemy in Enemies.byId do
	enemiesByKind[enemy.netId] = enemy
end

local function newEvents(): Events
	return { spawned = {}, removed = {}, gained = 0 }
end

local function add(state: State, events: Events, kind: number, x: number, z: number): Entity
	repeat
		state.nextId = state.nextId % MAX_ID + 1
	until not state.entities[state.nextId]
	local enemy = enemiesByKind[kind]
	local entity = {
		id = state.nextId,
		kind = kind,
		x = x,
		z = z,
		health = if enemy then enemy.health else 0,
		value = if enemy then enemy.sizeReward else 1,
		heading = 0,
		turnIn = 0,
	}
	state.entities[entity.id] = entity
	if kind == FOOD then
		state.foodCount += 1
	else
		state.enemyCount += 1
	end
	table.insert(events.spawned, entity)
	return entity
end

local function remove(state: State, events: Events, entity: Entity, reason: "eaten" | "defeated")
	state.entities[entity.id] = nil
	if entity.kind == FOOD then
		state.foodCount -= 1
	else
		state.enemyCount -= 1
	end
	table.insert(events.removed, { id = entity.id, reason = reason })
end

-- Punto uniforme dentro del disco jugable.
local function randomPoint(radius: number, random: Random): (number, number)
	local angle = random() * math.pi * 2
	local distance = math.sqrt(random()) * radius
	return math.cos(angle) * distance, math.sin(angle) * distance
end

function ArenaSim.new(biome: Biomes.Biome, random: Random): (State, Events)
	local state: State = {
		entities = {},
		foodCount = 0,
		enemyCount = 0,
		nextId = 0,
		size = 0,
		x = 0,
		z = 0,
		elapsed = 0,
		biteCooldown = 0,
		foodBudget = 0,
		enemyBudget = 0,
	}
	local events = newEvents()
	for _, distance in Run.starterFoodDistances do
		add(state, events, FOOD, 0, -distance)
	end
	while state.foodCount < biome.foodCount do
		local x, z = randomPoint(biome.arenaRadius * 0.9, random)
		add(state, events, FOOD, x, z)
	end
	return state, events
end

-- El jugador "validado" avanza hacia donde dice estar, nunca más rápido de lo posible.
local function trackPlayer(state: State, input: Input, dt: number)
	local dx, dz = input.x - state.x, input.z - state.z
	local distance = math.sqrt(dx * dx + dz * dz)
	local reach = input.walkSpeed * Run.speedTolerance * dt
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
		add(state, events, pickKind(currentPhase(state, biome), random), x, z)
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
		add(state, events, FOOD, x, z)
		state.foodBudget -= 1
	end
	state.enemyBudget = math.min(state.enemyBudget + phase.spawnPerSecond * dt, 1)
	if state.enemyBudget >= 1 and state.enemyCount < phase.maxAlive then
		spawnEnemy(state, events, biome, random)
	end
end

local function wander(entity: Entity, radius: number, dt: number, random: Random)
	local enemy = enemiesByKind[entity.kind]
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

local function eat(state: State, events: Events)
	local reach = Run.eatRadius * Progression.visualScale(state.size)
	for _, entity in state.entities do
		if entity.kind == FOOD then
			local dx, dz = entity.x - state.x, entity.z - state.z
			if dx * dx + dz * dz <= reach * reach then
				remove(state, events, entity, "eaten")
				events.gained += entity.value
				state.size += entity.value
			end
		end
	end
end

local function nearestEnemyInReach(state: State): Entity?
	local reach = Run.bite.range * Progression.visualScale(state.size)
	local best: Entity? = nil
	local bestGap = math.huge
	for _, entity in state.entities do
		local enemy = enemiesByKind[entity.kind]
		if enemy then
			local dx, dz = entity.x - state.x, entity.z - state.z
			local gap = math.sqrt(dx * dx + dz * dz) - enemy.radius
			if gap <= reach and gap < bestGap then
				best, bestGap = entity, gap
			end
		end
	end
	return best
end

-- Ataque automático: muerde al enemigo más cercano; al caer suelta sus bocados.
local function bite(state: State, events: Events, dt: number)
	state.biteCooldown = math.max(state.biteCooldown - dt, 0)
	if state.biteCooldown > 0 then
		return
	end
	local target = nearestEnemyInReach(state)
	if not target then
		return
	end
	state.biteCooldown = Run.bite.cooldownSeconds
	target.health -= Run.bite.damage
	events.bitten = target.id
	if target.health <= 0 then
		remove(state, events, target, "defeated")
		local morsel = add(state, events, FOOD, target.x, target.z)
		morsel.value = target.value
	end
end

function ArenaSim.step(
	state: State,
	biome: Biomes.Biome,
	input: Input,
	dt: number,
	random: Random
): Events
	local events = newEvents()
	state.elapsed += dt
	trackPlayer(state, input, dt)
	replenish(state, events, biome, dt, random)
	for _, entity in state.entities do
		if entity.kind ~= FOOD then
			wander(entity, biome.arenaRadius * 0.95, dt, random)
		end
	end
	eat(state, events)
	bite(state, events, dt)
	return events
end

return ArenaSim
