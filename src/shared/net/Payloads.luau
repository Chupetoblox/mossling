--!strict
-- Formas de los datos que viajan por los remotes.

local ProfileSchema = require("../logic/ProfileSchema")

export type ProfileSnapshot = {
	data: ProfileSchema.ProfileData,
	-- Ganado por el terrario antes de esta sesión.
	offlineDna: number,
}

export type RunStatus = "hub" | "preparing" | "active"

export type RunState = {
	status: RunStatus,
	runId: number,
	origin: Vector3,
}

export type RunProgress = {
	size: number,
	gained: number,
	combo: number,
	multiplier: number,
	-- Cuánto le queda al combo antes de cortarse.
	comboSeconds: number,
}

export type MutationChoice = {
	id: string,
	nextLevel: number,
}

export type MutationOffer = {
	runId: number,
	choices: { MutationChoice },
}

-- Lo que el cliente necesita saber de la build para mostrarla y moverse.
export type RunBuild = {
	runId: number,
	owned: { [string]: number },
	dashCooldown: number,
	pulseRadius: number,
}

export type Telegraph = {
	x: number,
	z: number,
	radius: number,
	seconds: number,
}

export type BossStatus = {
	id: number,
	hits: number,
	maxHits: number,
	mode: string,
}

-- Estado vital de la run.
export type RunVitals = {
	runId: number,
	elapsed: number,
	health: number,
	maxHealth: number,
	shield: number,
	hurt: boolean,
	boss: BossStatus?,
}

export type RunResult = {
	runId: number,
	victory: boolean,
	size: number,
	formId: string,
	owned: { [string]: number },
	elapsed: number,
	dna: number,
	joinedTerrarium: boolean,
	doubled: boolean,
}

export type ReviveOffer = {
	runId: number,
	seconds: number,
	-- Revivir ya comprados y sin usar.
	tokens: number,
	size: number,
	formId: string,
}

export type CombatEffects = {
	pulsed: boolean,
	telegraphs: { Telegraph },
}

export type Metamorphosis = {
	fromFormId: string,
	runId: number,
	formId: string,
	seconds: number,
}

export type SpawnedEntity = {
	id: number,
	kind: number,
	x: number,
	z: number,
	shiny: boolean,
}

export type RemovedEntity = {
	id: number,
	reason: "eaten" | "defeated",
}

export type EntityChanges = {
	runId: number,
	spawned: { SpawnedEntity },
	removed: { RemovedEntity },
}

return {}
