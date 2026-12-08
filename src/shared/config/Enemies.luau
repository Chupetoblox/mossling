--!strict
-- Enemigos como datos puros: el server los simula, el cliente los dibuja.

export type Behaviour = "wander" | "chase" | "charge" | "boss"

export type Charge = {
	-- Distancia a la que se prepara, aviso, velocidad y duración del envión y descanso.
	range: number,
	windupSeconds: number,
	speed: number,
	dashSeconds: number,
	restSeconds: number,
}

export type Summon = {
	enemyId: string,
	count: number,
	everySeconds: number,
}

export type Enemy = {
	charge: Charge?,
	summon: Summon?,
	id: string,
	-- Índice compacto para los snapshots de red; nunca reutilizar.
	netId: number,
	displayName: string,
	behaviour: Behaviour,
	health: number,
	speed: number,
	contactDamage: number,
	radius: number,
	sizeReward: number,
}

local Enemies = {}

Enemies.byId = {
	aphid = {
		id = "aphid",
		netId = 1,
		displayName = "Aphid",
		behaviour = "wander",
		health = 6,
		speed = 5,
		contactDamage = 0,
		radius = 1.2,
		sizeReward = 1,
	},
	soldierAnt = {
		id = "soldierAnt",
		netId = 2,
		displayName = "Soldier Ant",
		behaviour = "chase",
		health = 16,
		speed = 11,
		contactDamage = 6,
		radius = 1.6,
		sizeReward = 1,
	},
	wasp = {
		id = "wasp",
		netId = 3,
		displayName = "Wasp",
		behaviour = "charge",
		health = 24,
		speed = 14,
		contactDamage = 11,
		radius = 1.8,
		sizeReward = 2,
		charge = {
			range = 18,
			windupSeconds = 0.7,
			speed = 36,
			dashSeconds = 0.6,
			restSeconds = 1.4,
		},
	},
	wolfSpider = {
		id = "wolfSpider",
		netId = 4,
		displayName = "Wolf Spider",
		behaviour = "boss",
		health = 1000,
		speed = 9,
		contactDamage = 15,
		radius = 9,
		sizeReward = 25,
		charge = {
			range = 30,
			windupSeconds = 1.1,
			speed = 48,
			dashSeconds = 0.7,
			restSeconds = 2.2,
		},
		summon = { enemyId = "soldierAnt", count = 3, everySeconds = 12 },
	},
} :: { [string]: Enemy }

return Enemies
