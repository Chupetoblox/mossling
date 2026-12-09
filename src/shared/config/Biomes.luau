--!strict
-- Biomas: qué hay en la arena en cada etapa del bicho y cuándo llega el jefe.

export type Population = { [string]: number }

export type Biome = {
	id: string,
	displayName: string,
	arenaRadius: number,
	-- Lo quieto está desde el principio: se ve lo que se podrá comer después.
	pickups: Population,
	-- Bichos en la arena según el tier del jugador.
	stages: { Population },
	bossCritters: Population,
	bossId: string,
	-- El jefe llega estos segundos después de ser la última forma...
	bossDelay: number,
	-- ...o a esta altura de la run aunque no se haya llegado.
	bossAt: number,
}

local Biomes = {}

Biomes.byId = {
	daisyMeadow = {
		id = "daisyMeadow",
		displayName = "Daisy Meadow",
		arenaRadius = 110,
		pickups = {
			pollen = 120,
			grass = 28,
			petal = 24,
			flower = 16,
			mushroom = 14,
			pebble = 14,
		},
		stages = {
			{ aphid = 12, soldierAnt = 2 },
			{ aphid = 24, soldierAnt = 7, wasp = 2 },
			{ aphid = 10, soldierAnt = 24, wasp = 5 },
			{ soldierAnt = 14, wasp = 12, spiderling = 14 },
		},
		bossCritters = { aphid = 6 },
		bossId = "wolfSpider",
		bossDelay = 15,
		bossAt = 300,
	},
} :: { [string]: Biome }

return Biomes
