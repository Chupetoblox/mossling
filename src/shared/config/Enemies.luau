--!strict
-- Enemigos como datos puros: el server los simula, el cliente los dibuja.

export type Behaviour = "wander" | "chase" | "charge" | "boss"

export type Enemy = {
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
		contactDamage = 8,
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
		contactDamage = 14,
		radius = 1.8,
		sizeReward = 2,
	},
	wolfSpider = {
		id = "wolfSpider",
		netId = 4,
		displayName = "Wolf Spider",
		behaviour = "boss",
		health = 1400,
		speed = 9,
		contactDamage = 25,
		radius = 9,
		sizeReward = 25,
	},
} :: { [string]: Enemy }

return Enemies
