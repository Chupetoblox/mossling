--!strict
-- Formas de los datos que viajan por los remotes.

export type RunStatus = "hub" | "preparing" | "active"

export type RunState = {
	status: RunStatus,
	runId: number,
	origin: Vector3,
}

export type RunProgress = {
	size: number,
	gained: number,
	bitten: number?,
	level: number,
	xp: number,
	xpToNext: number,
}

export type MutationChoice = {
	id: string,
	nextLevel: number,
}

export type MutationOffer = {
	runId: number,
	level: number,
	choices: { MutationChoice },
}

-- Lo que el cliente necesita saber de la build para mostrarla y moverse.
export type RunBuild = {
	runId: number,
	owned: { [string]: number },
	dashCooldown: number,
	glideFallSpeed: number,
	venomRadius: number,
	pulseRadius: number,
}

export type CombatEffects = {
	shots: { number },
	pulsed: boolean,
}

export type Metamorphosis = {
	runId: number,
	formId: string,
	seconds: number,
}

export type SpawnedEntity = {
	id: number,
	kind: number,
	x: number,
	z: number,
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
