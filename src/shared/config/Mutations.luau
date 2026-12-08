--!strict
-- Mutaciones de la run: 3 niveles cada una. Balancear = editar estos números.

export type MutationLevel = { [string]: number }

export type Mutation = {
	id: string,
	displayName: string,
	description: string,
	-- Peso relativo en el sorteo 1-de-3.
	weight: number,
	levels: { MutationLevel },
}

local Mutations = {}

Mutations.maxLevel = 3

Mutations.list = {
	{
		id = "mandibles",
		displayName = "Mandibles",
		description = "Bite harder.",
		weight = 10,
		levels = {
			{ damageMultiplier = 1.25 },
			{ damageMultiplier = 1.55 },
			{ damageMultiplier = 2 },
		},
	},
	{
		id = "extraLegs",
		displayName = "Extra Legs",
		description = "Scuttle faster.",
		weight = 10,
		levels = {
			{ speedMultiplier = 1.12 },
			{ speedMultiplier = 1.24 },
			{ speedMultiplier = 1.38 },
		},
	},
	{
		id = "antennae",
		displayName = "Antennae",
		description = "Food drifts to you.",
		weight = 9,
		levels = {
			{ magnetRadius = 8 },
			{ magnetRadius = 13 },
			{ magnetRadius = 20 },
		},
	},
	{
		id = "shell",
		displayName = "Shell",
		description = "A shield that grows back.",
		weight = 9,
		levels = {
			{ shield = 20, rechargeSeconds = 12 },
			{ shield = 35, rechargeSeconds = 10 },
			{ shield = 55, rechargeSeconds = 8 },
		},
	},
	{
		id = "venom",
		displayName = "Venom",
		description = "A toxic aura around you.",
		weight = 8,
		levels = {
			{ damagePerSecond = 4, radius = 7 },
			{ damagePerSecond = 7, radius = 9 },
			{ damagePerSecond = 12, radius = 11 },
		},
	},
	{
		id = "pollenShot",
		displayName = "Pollen Shot",
		description = "Puff pollen at nearby bugs.",
		weight = 8,
		levels = {
			{ damage = 8, cooldownSeconds = 1.6, projectiles = 1 },
			{ damage = 10, cooldownSeconds = 1.4, projectiles = 2 },
			{ damage = 14, cooldownSeconds = 1.1, projectiles = 3 },
		},
	},
	{
		id = "fireflyPulse",
		displayName = "Firefly Pulse",
		description = "A bright burst that hits everything close.",
		weight = 7,
		levels = {
			{ damage = 14, cooldownSeconds = 6, radius = 14 },
			{ damage = 22, cooldownSeconds = 5, radius = 17 },
			{ damage = 34, cooldownSeconds = 4, radius = 21 },
		},
	},
	{
		id = "wings",
		displayName = "Wings",
		description = "Glide and dash.",
		weight = 7,
		levels = {
			{ dashCooldownSeconds = 5, glideFallSpeed = 18 },
			{ dashCooldownSeconds = 4, glideFallSpeed = 13 },
			{ dashCooldownSeconds = 3, glideFallSpeed = 9 },
		},
	},
} :: { Mutation }

return Mutations
