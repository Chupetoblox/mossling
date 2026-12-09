--!strict
-- Cómo se mueve cada bicho. Steering simple sobre datos, sin física.

local Run = require("../config/Run")
local Species = require("../config/Species")
local ArenaState = require("./ArenaState")
local BossFight = require("./BossFight")
local Feeding = require("./Feeding")

type State = ArenaState.State
type Events = ArenaState.Events
type Entity = ArenaState.Entity
type Random = ArenaState.Random

-- Celda de la grilla que evita comparar a todos contra todos.
local CELL = 4
local GRID_STRIDE = 4096
-- Los que ya se pueden comer escapan más despacio de lo que corre el jugador.
local FLEE_SPEED = 0.7
local STROLL_SPEED = 0.5

local Behaviours = {}

local function advance(entity: Entity, speed: number, dt: number)
	entity.x += math.cos(entity.heading) * speed * dt
	entity.z += math.sin(entity.heading) * speed * dt
end

local function aim(entity: Entity, state: State): number
	local dx, dz = state.x - entity.x, state.z - entity.z
	entity.heading = math.atan2(dz, dx)
	return math.sqrt(dx * dx + dz * dz)
end

local function within(state: State, entity: Entity, radius: number): boolean
	local dx, dz = state.x - entity.x, state.z - entity.z
	return dx * dx + dz * dz <= radius * radius
end

local function wander(entity: Entity, speed: number, dt: number, random: Random)
	entity.turnIn -= dt
	if entity.turnIn <= 0 then
		entity.heading = random() * math.pi * 2
		entity.turnIn = 1 + random() * 2
	end
	advance(entity, speed, dt)
end

local function flee(
	state: State,
	entity: Entity,
	species: Species.Species,
	dt: number,
	random: Random
)
	entity.mode = "move"
	if not within(state, entity, Run.fleeRadius) then
		wander(entity, species.speed * STROLL_SPEED, dt, random)
		return
	end
	entity.heading = math.atan2(entity.z - state.z, entity.x - state.x)
	advance(entity, species.speed * FLEE_SPEED, dt)
end

-- Persigue solo si lo tiene cerca; si no, pasea.
local function chase(
	state: State,
	entity: Entity,
	species: Species.Species,
	dt: number,
	random: Random
)
	if not within(state, entity, Run.aggroRadius) then
		wander(entity, species.speed * STROLL_SPEED, dt, random)
	elseif aim(entity, state) > species.radius * 0.8 then
		-- Se detiene pegado al bicho en vez de atravesarlo.
		advance(entity, species.speed, dt)
	end
end

local function enter(entity: Entity, mode: ArenaState.Mode, seconds: number)
	entity.mode, entity.timer = mode, seconds
end

-- Perseguir, avisar dónde va a caer, lanzarse y descansar.
local function charge(
	state: State,
	events: Events,
	entity: Entity,
	species: Species.Species,
	dt: number,
	random: Random
)
	local attack = species.charge :: Species.Charge
	entity.timer -= dt
	if entity.mode == "move" then
		chase(state, entity, species, dt, random)
		if within(state, entity, attack.range) then
			aim(entity, state)
			enter(entity, "windup", attack.windupSeconds)
			table.insert(events.telegraphs, {
				x = state.x,
				z = state.z,
				radius = species.radius + 1.5,
				seconds = attack.windupSeconds,
			})
		end
	elseif entity.mode == "windup" then
		if entity.timer <= 0 then
			enter(entity, "dash", attack.dashSeconds)
		end
	elseif entity.mode == "dash" then
		advance(entity, attack.speed, dt)
		if entity.timer <= 0 then
			enter(entity, "rest", attack.restSeconds)
		end
	elseif entity.timer <= 0 then
		enter(entity, "move", 0)
	end
end

local function act(state: State, events: Events, entity: Entity, dt: number, random: Random)
	local species = ArenaState.speciesOf(entity)
	if species.behaviour == "boss" then
		BossFight.step(state, events, entity, dt)
	elseif Feeding.canEat(state, species) then
		flee(state, entity, species, dt, random)
	elseif species.behaviour == "wander" then
		wander(entity, species.speed, dt, random)
	elseif species.behaviour == "chase" then
		chase(state, entity, species, dt, random)
	else
		charge(state, events, entity, species, dt, random)
	end
end

local function keepInside(entity: Entity, radius: number)
	local distance = math.sqrt(entity.x * entity.x + entity.z * entity.z)
	if distance > radius then
		entity.x *= radius / distance
		entity.z *= radius / distance
		-- Vuelve hacia el centro al tocar el borde.
		entity.heading = math.atan2(-entity.z, -entity.x)
		entity.turnIn = 1
	end
end

local function cellKey(x: number, z: number): number
	return math.floor(x / CELL) * GRID_STRIDE + math.floor(z / CELL)
end

-- Empuja a dos vecinos hasta que dejen de superponerse.
local function push(a: Entity, b: Entity, minimum: number)
	local dx, dz = b.x - a.x, b.z - a.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance >= minimum then
		return
	end
	if distance < 0.01 then
		dx, dz, distance = 1, 0, 1
	end
	local shift = (minimum - distance) / distance * 0.5
	a.x -= dx * shift
	a.z -= dz * shift
	b.x += dx * shift
	b.z += dz * shift
end

local function separate(crowd: { Entity })
	local grid: { [number]: { Entity } } = {}
	for _, entity in crowd do
		local radius = ArenaState.speciesOf(entity).radius
		for offsetX = -CELL, CELL, CELL do
			for offsetZ = -CELL, CELL, CELL do
				local neighbours = grid[cellKey(entity.x + offsetX, entity.z + offsetZ)]
				if not neighbours then
					continue
				end
				for _, other in neighbours do
					push(entity, other, radius + ArenaState.speciesOf(other).radius)
				end
			end
		end
		local key = cellKey(entity.x, entity.z)
		grid[key] = grid[key] or {}
		table.insert(grid[key], entity)
	end
end

function Behaviours.step(state: State, events: Events, radius: number, dt: number, random: Random)
	-- Copia: los esbirros que aparecen en este paso no se mueven hasta el siguiente.
	local actors: { Entity } = {}
	for _, entity in state.entities do
		if ArenaState.speciesOf(entity).behaviour ~= "still" then
			table.insert(actors, entity)
		end
	end
	table.sort(actors, function(a, b)
		return a.id < b.id
	end)
	local crowd: { Entity } = {}
	for _, entity in actors do
		act(state, events, entity, dt, random)
		if ArenaState.speciesOf(entity).behaviour ~= "boss" then
			table.insert(crowd, entity)
		end
	end
	separate(crowd)
	for _, entity in actors do
		keepInside(entity, radius)
	end
end

return Behaviours
