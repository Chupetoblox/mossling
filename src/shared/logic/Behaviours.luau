--!strict
-- Cómo se mueve cada enemigo. Steering simple sobre datos, sin física.

local Enemies = require("../config/Enemies")
local ArenaState = require("./ArenaState")

type State = ArenaState.State
type Events = ArenaState.Events
type Entity = ArenaState.Entity
type Random = ArenaState.Random

-- Celda de la grilla que evita comparar a todos contra todos.
local CELL = 4
local GRID_STRIDE = 4096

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

local function wander(entity: Entity, enemy: Enemies.Enemy, dt: number, random: Random)
	entity.turnIn -= dt
	if entity.turnIn <= 0 then
		entity.heading = random() * math.pi * 2
		entity.turnIn = 1 + random() * 2
	end
	advance(entity, enemy.speed, dt)
end

local function chase(state: State, entity: Entity, enemy: Enemies.Enemy, speed: number, dt: number)
	-- Se detiene pegado al bicho en vez de atravesarlo.
	if aim(entity, state) > enemy.radius * 0.8 then
		advance(entity, speed, dt)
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
	enemy: Enemies.Enemy,
	dt: number
)
	local attack = enemy.charge :: Enemies.Charge
	entity.timer -= dt
	if entity.mode == "move" then
		chase(state, entity, enemy, enemy.speed, dt)
		if aim(entity, state) <= attack.range then
			enter(entity, "windup", attack.windupSeconds)
			table.insert(events.telegraphs, {
				x = state.x,
				z = state.z,
				radius = enemy.radius + 1.5,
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

local function summon(state: State, events: Events, boss: Entity, enemy: Enemies.Enemy, dt: number)
	local call = enemy.summon
	if not call then
		return
	end
	state.summonTimer += dt
	if state.summonTimer < call.everySeconds then
		return
	end
	state.summonTimer = 0
	local minion = Enemies.byId[call.enemyId]
	for index = 1, call.count do
		local angle = index / call.count * math.pi * 2
		local x = boss.x + math.cos(angle) * enemy.radius
		local z = boss.z + math.sin(angle) * enemy.radius
		ArenaState.add(state, events, minion.netId, x, z)
	end
end

local function act(
	state: State,
	events: Events,
	entity: Entity,
	enemy: Enemies.Enemy,
	dt: number,
	random: Random
)
	if enemy.behaviour == "wander" then
		wander(entity, enemy, dt, random)
	elseif enemy.behaviour == "chase" then
		chase(state, entity, enemy, enemy.speed, dt)
	else
		charge(state, events, entity, enemy, dt)
		if enemy.behaviour == "boss" then
			summon(state, events, entity, enemy, dt)
		end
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
		local radius = (ArenaState.enemyOf(entity) :: Enemies.Enemy).radius
		for offsetX = -CELL, CELL, CELL do
			for offsetZ = -CELL, CELL, CELL do
				local neighbours = grid[cellKey(entity.x + offsetX, entity.z + offsetZ)]
				if not neighbours then
					continue
				end
				for _, other in neighbours do
					local otherRadius = (ArenaState.enemyOf(other) :: Enemies.Enemy).radius
					push(entity, other, radius + otherRadius)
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
		if ArenaState.enemyOf(entity) then
			table.insert(actors, entity)
		end
	end
	table.sort(actors, function(a, b)
		return a.id < b.id
	end)
	local crowd: { Entity } = {}
	for _, entity in actors do
		local enemy = ArenaState.enemyOf(entity) :: Enemies.Enemy
		act(state, events, entity, enemy, dt, random)
		if enemy.behaviour ~= "boss" then
			table.insert(crowd, entity)
		end
	end
	separate(crowd)
	for _, entity in actors do
		keepInside(entity, radius)
	end
end

return Behaviours
