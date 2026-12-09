--!strict
-- Mutaciones de la run: 3 niveles cada una. Se elige una por transformación.
-- Balancear = editar estos números.

export type MutationLevel = { [string]: number }

export type Mutation = {
	id: string,
	displayName: string,
	description: string,
	-- Emoji que identifica la carta.
	icon: string,
	-- false = todavía no entra en el sorteo.
	enabled: boolean,
	-- Peso relativo en el sorteo 1-de-3.
	weight: number,
	levels: { MutationLevel },
}

local Mutations = {}

Mutations.maxLevel = 3

Mutations.list = {
	{
		id = "mandibles",
		icon = "🦷",
		enabled = true,
		displayName = "Big Mouth",
		description = "Gobble from farther away.",
		weight = 10,
		levels = {
			{ reachMultiplier = 1.3 },
			{ reachMultiplier = 1.6 },
			{ reachMultiplier = 2 },
		},
	},
	{
		id = "extraLegs",
		icon = "🐾",
		enabled = true,
		displayName = "Extra Legs",
		description = "Scuttle faster.",
		weight = 10,
		levels = {
			{ speedMultiplier = 1.15 },
			{ speedMultiplier = 1.28 },
			{ speedMultiplier = 1.42 },
		},
	},
	{
		id = "antennae",
		icon = "🧲",
		enabled = true,
		displayName = "Antennae",
		description = "Snacks fly to you.",
		weight = 9,
		levels = {
			{ magnetRadius = 11 },
			{ magnetRadius = 16 },
			{ magnetRadius = 23 },
		},
	},
	{
		id = "shell",
		icon = "🛡️",
		enabled = true,
		displayName = "Shell",
		description = "A shield that grows back.",
		weight = 8,
		levels = {
			{ shield = 25, rechargeSeconds = 10 },
			{ shield = 40, rechargeSeconds = 8 },
			{ shield = 60, rechargeSeconds = 6 },
		},
	},
	{
		id = "wings",
		icon = "🦋",
		enabled = true,
		displayName = "Wings",
		description = "Dash more often.",
		weight = 8,
		levels = {
			{ dashMultiplier = 0.8 },
			{ dashMultiplier = 0.65 },
			{ dashMultiplier = 0.5 },
		},
	},
	{
		id = "nectar",
		icon = "🍯",
		enabled = true,
		displayName = "Sweet Tooth",
		description = "Grow more with every bite.",
		weight = 9,
		levels = {
			{ sizeMultiplier = 1.2 },
			{ sizeMultiplier = 1.4 },
			{ sizeMultiplier = 1.65 },
		},
	},
	{
		id = "rhythm",
		icon = "🔥",
		enabled = true,
		displayName = "Hot Streak",
		description = "Your combo lasts longer.",
		weight = 7,
		levels = {
			{ comboBonusSeconds = 0.8 },
			{ comboBonusSeconds = 1.6 },
			{ comboBonusSeconds = 2.6 },
		},
	},
	{
		id = "fireflyPulse",
		icon = "✨",
		enabled = true,
		displayName = "Firefly Gulp",
		description = "A flash that swallows every snack nearby.",
		weight = 7,
		levels = {
			{ radius = 16, cooldownSeconds = 8 },
			{ radius = 21, cooldownSeconds = 6.5 },
			{ radius = 27, cooldownSeconds = 5 },
		},
	},
} :: { Mutation }

export type Synergy = {
	requires: { string },
	-- Estadística de Stats que se multiplica cuando se tienen todas.
	stat: string,
	multiplier: number,
}

Mutations.synergies = {
	{ requires = { "mandibles", "nectar" }, stat = "sizeGain", multiplier = 1.15 },
	{ requires = { "antennae", "extraLegs" }, stat = "magnetRadius", multiplier = 1.25 },
	{ requires = { "wings", "fireflyPulse" }, stat = "pulseCooldown", multiplier = 0.8 },
} :: { Synergy }

return Mutations
