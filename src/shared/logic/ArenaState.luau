--!strict
-- Estado de una arena y las operaciones sobre sus entidades.

local Forms = require("../config/Forms")
local Run = require("../config/Run")
local Species = require("../config/Species")
local Economy = require("./Economy")
local MutationDraft = require("./MutationDraft")
local Stats = require("./Stats")

export type Random = () -> number

-- Momento de un bicho que ataca; "leap", "stunned" y "recoil" son del jefe.
export type Mode = "move" | "windup" | "dash" | "rest" | "leap" | "stunned" | "recoil"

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
	-- Coincide con Species.netId.
	kind: number,
	x: number,
	z: number,
	heading: number,
	turnIn: number,
	-- Algo quieto que se movió (imán) también viaja en los snapshots.
	moved: boolean,
	shiny: boolean,
	mode: Mode,
	timer: number,
	-- Dónde va a caer el jefe.
	targetX: number,
	targetZ: number,
}

export type Removal = {
	id: number,
	-- "eaten": algo quieto; "defeated": un bicho.
	reason: "eaten" | "defeated",
}

export type Boss = {
	id: number,
	hits: number,
	leapsLeft: number,
	summonTimer: number,
}

export type Events = {
	spawned: { Entity },
	removed: { Removal },
	gained: number,
	pulsed: boolean,
	-- Empieza una metamorfosis hacia esta forma, o acaba de terminar.
	evolving: Forms.FormId?,
	evolvedFrom: Forms.FormId?,
	evolved: boolean,
	hurt: number,
	telegraphs: { Telegraph },
	bossSpawned: boolean,
	-- El jefe cambió de momento o recibió un golpe.
	bossChanged: boolean,
	-- Cambió el multiplicador del combo (y con él la velocidad).
	comboChanged: boolean,
	finished: Outcome?,
	-- Se quedó sin vida y puede revivir.
	downed: boolean,
}

export type State = {
	entities: { [number]: Entity },
	-- Cuántos hay de cada especie, por netId.
	counts: { [number]: number },
	nextId: number,
	size: number,
	-- Fracción de Size todavía no entregada.
	sizeCarry: number,
	-- Última posición del jugador que el server considera posible.
	x: number,
	z: number,
	elapsed: number,
	combo: number,
	comboTime: number,
	pulseCooldown: number,
	dashCooldown: number,
	-- Segundos que la embestida actual sigue activa.
	dashTime: number,
	dashSlack: number,
	pickupBudget: number,
	critterBudget: number,
	owned: { [string]: number },
	pendingPicks: number,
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
	boss: Boss?,
	bossSpawned: boolean,
	-- Segundos siendo la última forma.
	finalFormTime: number,
	outcome: Outcome?,
	-- Se puede ofrecer un revivir en esta run (una sola vez).
	canRevive: boolean,
	downed: boolean,
}

local MAX_ID = 65535

local ArenaState = {}

function ArenaState.speciesOf(entity: Entity): Species.Species
	return Species.byNetId[entity.kind]
end

function ArenaState.countOf(state: State, speciesId: string): number
	return state.counts[Species.byId[speciesId].netId] or 0
end

function ArenaState.new(evolution: { [string]: number }): State
	local maxHealth = Run.baseHealth * Economy.statMultiplier(evolution, "maxHealth")
	return {
		entities = {},
		counts = {},
		nextId = 0,
		size = 0,
		sizeCarry = 0,
		x = 0,
		z = 0,
		elapsed = 0,
		combo = 0,
		comboTime = 0,
		pulseCooldown = 0,
		dashCooldown = 0,
		dashTime = 0,
		dashSlack = 0,
		pickupBudget = 0,
		critterBudget = 0,
		owned = {},
		pendingPicks = 0,
		offer = nil,
		offerSerial = 0,
		evolution = evolution,
		stats = Stats.resolve({}, 1, evolution),
		formId = "larva",
		metamorphosis = 0,
		health = maxHealth,
		maxHealth = maxHealth,
		shield = 0,
		shieldDelay = 0,
		invulnerable = 0,
		boss = nil,
		bossSpawned = false,
		finalFormTime = 0,
		outcome = nil,
		canRevive = false,
		downed = false,
	}
end

function ArenaState.newEvents(): Events
	return {
		spawned = {},
		removed = {},
		gained = 0,
		pulsed = false,
		evolved = false,
		hurt = 0,
		telegraphs = {},
		bossSpawned = false,
		bossChanged = false,
		comboChanged = false,
		downed = false,
	}
end

function ArenaState.add(state: State, events: Events, kind: number, x: number, z: number): Entity
	repeat
		state.nextId = state.nextId % MAX_ID + 1
	until not state.entities[state.nextId]
	local entity = {
		id = state.nextId,
		kind = kind,
		x = x,
		z = z,
		heading = 0,
		turnIn = 0,
		moved = false,
		shiny = false,
		mode = "move" :: Mode,
		timer = 0,
		targetX = x,
		targetZ = z,
	}
	state.entities[entity.id] = entity
	state.counts[kind] = (state.counts[kind] or 0) + 1
	table.insert(events.spawned, entity)
	return entity
end

function ArenaState.remove(state: State, events: Events, entity: Entity)
	state.entities[entity.id] = nil
	state.counts[entity.kind] -= 1
	local still = ArenaState.speciesOf(entity).behaviour == "still"
	table.insert(events.removed, { id = entity.id, reason = if still then "eaten" else "defeated" })
end

return ArenaState
