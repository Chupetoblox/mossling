--!strict
-- Estado de una arena y las operaciones sobre sus entidades.

local Enemies = require("../config/Enemies")
local Forms = require("../config/Forms")
local Run = require("../config/Run")
local Economy = require("./Economy")
local MutationDraft = require("./MutationDraft")
local Stats = require("./Stats")

export type Random = () -> number

-- Momento de un enemigo que embiste.
export type Mode = "move" | "windup" | "dash" | "rest"

-- Aviso de dónde va a caer un ataque.
export type Telegraph = {
	x: number,
	z: number,
	radius: number,
	seconds: number,
}

export type Outcome = "victory" | "defeat"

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
	-- Un bocado que se movió (imán) también viaja en los snapshots.
	moved: boolean,
	maxHealth: number,
	mode: Mode,
	timer: number,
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
	-- Enemigos alcanzados por proyectiles de polen.
	shots: { number },
	pulsed: boolean,
	-- Empieza una metamorfosis hacia esta forma, o acaba de terminar.
	evolving: Forms.FormId?,
	evolvedFrom: Forms.FormId?,
	evolved: boolean,
	hurt: number,
	telegraphs: { Telegraph },
	bossSpawned: boolean,
	finished: Outcome?,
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
	pollenCooldown: number,
	pulseCooldown: number,
	dashSlack: number,
	foodBudget: number,
	enemyBudget: number,
	level: number,
	xp: number,
	pendingLevels: number,
	owned: { [string]: number },
	offer: { MutationDraft.Choice }?,
	offerSerial: number,
	evolution: { [string]: number },
	stats: Stats.Stats,
	formId: Forms.FormId,
	-- Segundos que faltan de la metamorfosis en curso (0 = ninguna).
	metamorphosis: number,
	health: number,
	maxHealth: number,
	shield: number,
	-- Segundos sin golpes que faltan para recargar el escudo.
	shieldDelay: number,
	invulnerable: number,
	bossId: number?,
	bossSpawned: boolean,
	summonTimer: number,
	outcome: Outcome?,
}

local MAX_ID = 65535

local ArenaState = {}

ArenaState.foodKind = 0

local enemiesByKind: { [number]: Enemies.Enemy } = {}
for _, enemy in Enemies.byId do
	enemiesByKind[enemy.netId] = enemy
end

function ArenaState.enemyOf(entity: Entity): Enemies.Enemy?
	return enemiesByKind[entity.kind]
end

function ArenaState.new(evolution: { [string]: number }): State
	local maxHealth = Run.baseHealth * Economy.statMultiplier(evolution, "maxHealth")
	return {
		entities = {},
		foodCount = 0,
		enemyCount = 0,
		nextId = 0,
		size = 0,
		x = 0,
		z = 0,
		elapsed = 0,
		biteCooldown = 0,
		pollenCooldown = 0,
		pulseCooldown = 0,
		dashSlack = 0,
		foodBudget = 0,
		enemyBudget = 0,
		level = 1,
		xp = 0,
		pendingLevels = 0,
		owned = {},
		offer = nil,
		offerSerial = 0,
		evolution = evolution,
		stats = Stats.resolve({}, 1, 1, evolution),
		formId = "larva",
		metamorphosis = 0,
		health = maxHealth,
		maxHealth = maxHealth,
		shield = 0,
		shieldDelay = 0,
		invulnerable = 0,
		bossId = nil,
		bossSpawned = false,
		summonTimer = 0,
		outcome = nil,
	}
end

function ArenaState.newEvents(): Events
	return {
		spawned = {},
		removed = {},
		gained = 0,
		shots = {},
		pulsed = false,
		evolved = false,
		hurt = 0,
		telegraphs = {},
		bossSpawned = false,
	}
end

function ArenaState.add(state: State, events: Events, kind: number, x: number, z: number): Entity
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
		moved = false,
		maxHealth = if enemy then enemy.health else 0,
		mode = "move" :: Mode,
		timer = 0,
	}
	state.entities[entity.id] = entity
	if kind == ArenaState.foodKind then
		state.foodCount += 1
	else
		state.enemyCount += 1
	end
	table.insert(events.spawned, entity)
	return entity
end

function ArenaState.remove(
	state: State,
	events: Events,
	entity: Entity,
	reason: "eaten" | "defeated"
)
	state.entities[entity.id] = nil
	if entity.kind == ArenaState.foodKind then
		state.foodCount -= 1
	else
		state.enemyCount -= 1
	end
	table.insert(events.removed, { id = entity.id, reason = reason })
end

-- Daño de cualquier fuente; al caer, el enemigo suelta su bocado. El jefe da la victoria.
function ArenaState.damage(state: State, events: Events, entity: Entity, amount: number)
	if not state.entities[entity.id] then
		return
	end
	entity.health -= amount
	if entity.health > 0 then
		return
	end
	ArenaState.remove(state, events, entity, "defeated")
	if entity.id == state.bossId then
		state.bossId = nil
		state.size += entity.value
		events.gained += entity.value
		state.outcome, events.finished = "victory", "victory"
	elseif state.foodCount < Run.maxFood then
		local morsel = ArenaState.add(state, events, ArenaState.foodKind, entity.x, entity.z)
		morsel.value = entity.value
	end
end

return ArenaState
