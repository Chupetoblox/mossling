--!strict
-- Biomas y fases de horda de la run.

export type Phase = {
	startsAt: number,
	spawnPerSecond: number,
	maxAlive: number,
	healthMultiplier: number,
	-- Peso relativo de cada enemigo en el spawn.
	weights: { [string]: number },
}

export type Biome = {
	id: string,
	displayName: string,
	arenaRadius: number,
	foodCount: number,
	bossId: string,
	bossAt: number,
	phases: { Phase },
}

local Biomes = {}

Biomes.byId = {
	daisyMeadow = {
		id = "daisyMeadow",
		displayName = "Daisy Meadow",
		arenaRadius = 140,
		foodCount = 60,
		bossId = "wolfSpider",
		bossAt = 315,
		phases = {
			{
				startsAt = 0,
				spawnPerSecond = 1.2,
				maxAlive = 25,
				healthMultiplier = 1,
				weights = { aphid = 1 },
			},
			{
				startsAt = 60,
				spawnPerSecond = 2,
				maxAlive = 45,
				healthMultiplier = 1.1,
				weights = { aphid = 6, soldierAnt = 4 },
			},
			{
				startsAt = 150,
				spawnPerSecond = 3,
				maxAlive = 75,
				healthMultiplier = 1.35,
				weights = { aphid = 3, soldierAnt = 5, wasp = 2 },
			},
			{
				startsAt = 240,
				spawnPerSecond = 4.5,
				maxAlive = 120,
				healthMultiplier = 1.7,
				weights = { aphid = 2, soldierAnt = 5, wasp = 3 },
			},
		},
	},
} :: { [string]: Biome }

return Biomes
