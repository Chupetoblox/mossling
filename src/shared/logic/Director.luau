--!strict
-- Decide qué aparece y cuándo: bocados, fases de horda y el jefe.

local Biomes = require("../config/Biomes")
local Enemies = require("../config/Enemies")
local Run = require("../config/Run")
local ArenaState = require("./ArenaState")

type State = ArenaState.State
type Events = ArenaState.Events
type Random = ArenaState.Random

local Director = {}

-- Punto uniforme dentro del disco jugable.
function Director.randomPoint(radius: number, random: Random): (number, number)
	local angle = random() * math.pi * 2
	local distance = math.sqrt(random()) * radius
	return math.cos(angle) * distance, math.sin(angle) * distance
end

function Director.phaseAt(biome: Biomes.Biome, elapsed: number): Biomes.Phase
	local result = biome.phases[1]
	for _, phase in biome.phases do
		if elapsed >= phase.startsAt then
			result = phase
		end
	end
	return result
end

local function pickEnemy(phase: Biomes.Phase, random: Random): Enemies.Enemy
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
			return Enemies.byId[id]
		end
	end
	return Enemies.byId[ids[#ids]]
end

-- Cerca del jugador pero fuera de su alcance, siempre dentro de la arena.
local function ringPoint(state: State, radius: number, random: Random): (number, number)
	local ring = Run.enemySpawnRing
	local angle = random() * math.pi * 2
	local distance = ring.min + random() * (ring.max - ring.min)
	local x = state.x + math.cos(angle) * distance
	local z = state.z + math.sin(angle) * distance
	if x * x + z * z > radius * radius then
		return state.x - math.cos(angle) * distance, state.z - math.sin(angle) * distance
	end
	return x, z
end

local function spawnEnemy(state: State, events: Events, biome: Biomes.Biome, random: Random)
	local phase = Director.phaseAt(biome, state.elapsed)
	local enemy = pickEnemy(phase, random)
	local radius = biome.arenaRadius * 0.92
	local x, z
	if enemy.behaviour == "wander" then
		x, z = Director.randomPoint(radius, random)
		local dx, dz = x - state.x, z - state.z
		if dx * dx + dz * dz < Run.enemySpawnRing.min ^ 2 then
			return
		end
	else
		x, z = ringPoint(state, radius, random)
	end
	local entity = ArenaState.add(state, events, enemy.netId, x, z)
	entity.health = enemy.health * phase.healthMultiplier
	entity.maxHealth = entity.health
	state.enemyBudget -= 1
end

-- El jefe entra desde el lado del centro para que se lo vea venir.
local function spawnBoss(state: State, events: Events, biome: Biomes.Biome)
	local distance = math.sqrt(state.x * state.x + state.z * state.z)
	local dx = if distance > 1 then -state.x / distance else 0
	local dz = if distance > 1 then -state.z / distance else -1
	local boss = ArenaState.add(
		state,
		events,
		Enemies.byId[biome.bossId].netId,
		state.x + dx * Run.bossSpawnDistance,
		state.z + dz * Run.bossSpawnDistance
	)
	state.bossId = boss.id
	state.bossSpawned, events.bossSpawned = true, true
end

local function spawnFood(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	dt: number,
	random: Random
)
	state.foodBudget = math.min(state.foodBudget + Run.foodPerSecond * dt, 1)
	if state.foodBudget >= 1 and state.foodCount < biome.foodCount then
		local x, z = Director.randomPoint(biome.arenaRadius * 0.9, random)
		ArenaState.add(state, events, ArenaState.foodKind, x, z)
		state.foodBudget -= 1
	end
end

function Director.step(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	dt: number,
	random: Random
)
	spawnFood(state, events, biome, dt, random)
	if not state.bossSpawned and state.elapsed >= biome.bossAt then
		spawnBoss(state, events, biome)
	end
	local phase = Director.phaseAt(biome, state.elapsed)
	local cap = if state.bossSpawned
		then math.min(phase.maxAlive, Run.bossPhaseMaxAlive)
		else phase.maxAlive
	state.enemyBudget = math.min(state.enemyBudget + phase.spawnPerSecond * dt, 1)
	if state.enemyBudget >= 1 and state.enemyCount < cap then
		spawnEnemy(state, events, biome, random)
	end
end

return Director
