--!strict
-- Decide qué aparece y cuándo: lo quieto, los bichos de cada etapa y el jefe.

local Biomes = require("../config/Biomes")
local Boss = require("../config/Boss")
local Forms = require("../config/Forms")
local Run = require("../config/Run")
local Species = require("../config/Species")
local ArenaState = require("./ArenaState")
local Progression = require("./Progression")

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

function Director.critters(state: State, biome: Biomes.Biome): Biomes.Population
	if state.bossSpawned then
		return biome.bossCritters
	end
	return biome.stages[Progression.tier(state.formId)]
end

-- La especie a la que más le falta para llegar a su cupo.
local function mostMissing(state: State, population: Biomes.Population): Species.Species?
	local ids = {}
	for id in population do
		table.insert(ids, id)
	end
	-- Orden fijo para que el mismo estado elija siempre lo mismo.
	table.sort(ids)
	local best: Species.Species? = nil
	local missing = 0
	for _, id in ids do
		local share = 1 - ArenaState.countOf(state, id) / population[id]
		if share > missing then
			best, missing = Species.byId[id], share
		end
	end
	return best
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

local function spawn(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	species: Species.Species,
	random: Random
)
	local radius = biome.arenaRadius * 0.92
	local x, z
	if species.contactDamage > 0 then
		x, z = ringPoint(state, radius, random)
	else
		x, z = Director.randomPoint(radius, random)
	end
	local entity = ArenaState.add(state, events, species.netId, x, z)
	-- El polen es demasiado común para tener variante.
	entity.shiny = species.id ~= "pollen" and random() < Run.shiny.chance
end

-- Repone de a uno mientras haya presupuesto y cupo.
local function refill(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	population: Biomes.Population,
	budget: number,
	random: Random
): number
	while budget >= 1 do
		local species = mostMissing(state, population)
		if not species then
			return 1
		end
		spawn(state, events, biome, species, random)
		budget -= 1
	end
	return budget
end

-- Al empezar la arena ya está llena.
function Director.populate(state: State, events: Events, biome: Biomes.Biome, random: Random)
	for _, population in { biome.pickups, Director.critters(state, biome) } do
		local species = mostMissing(state, population)
		while species do
			spawn(state, events, biome, species, random)
			species = mostMissing(state, population)
		end
	end
end

-- El jefe entra desde el lado del centro para que se lo vea venir.
local function spawnBoss(state: State, events: Events, biome: Biomes.Biome)
	local distance = math.sqrt(state.x * state.x + state.z * state.z)
	local dx = if distance > 1 then -state.x / distance else 0
	local dz = if distance > 1 then -state.z / distance else -1
	local boss = ArenaState.add(
		state,
		events,
		Species.byId[biome.bossId].netId,
		state.x + dx * Run.bossSpawnDistance,
		state.z + dz * Run.bossSpawnDistance
	)
	boss.timer = Boss.chaseSeconds
	state.boss = { id = boss.id, hits = 0, leapsLeft = 1, summonTimer = 0 }
	state.bossSpawned, events.bossSpawned = true, true
end

local function bossIsDue(state: State, biome: Biomes.Biome): boolean
	return not state.bossSpawned
		and (state.finalFormTime >= biome.bossDelay or state.elapsed >= biome.bossAt)
end

function Director.step(
	state: State,
	events: Events,
	biome: Biomes.Biome,
	dt: number,
	random: Random
)
	if Progression.tier(state.formId) == #Forms.ordered then
		state.finalFormTime += dt
	end
	if bossIsDue(state, biome) then
		spawnBoss(state, events, biome)
	end
	local pickups = math.min(state.pickupBudget + Run.pickupsPerSecond * dt, 2)
	state.pickupBudget = refill(state, events, biome, biome.pickups, pickups, random)
	local critters = math.min(state.critterBudget + Run.crittersPerSecond * dt, 2)
	local population = Director.critters(state, biome)
	state.critterBudget = refill(state, events, biome, population, critters, random)
end

return Director
