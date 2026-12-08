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
