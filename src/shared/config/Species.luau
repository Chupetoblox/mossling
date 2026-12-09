--!strict
-- Todo lo que vive en la arena, como datos puros: el server lo simula, el cliente lo dibuja.
-- Un bicho come lo que tiene tier menor o igual al de su forma; el resto con daño lo lastima.

export type Behaviour = "still" | "wander" | "chase" | "charge" | "boss"

export type Charge = {
	-- Distancia a la que se prepara, aviso, velocidad y duración del envión y descanso.
	range: number,
	windupSeconds: number,
	speed: number,
	dashSeconds: number,
	restSeconds: number,
}

export type Species = {
	id: string,
	-- Índice compacto para los mensajes de red; nunca reutilizar.
	netId: number,
	behaviour: Behaviour,
	tier: number,
	-- Size que da al comerlo.
	reward: number,
	radius: number,
	speed: number,
	contactDamage: number,
	charge: Charge?,
}

local Species = {}

local function still(
	id: string,
	netId: number,
	tier: number,
	reward: number,
	radius: number
): Species
	return {
		id = id,
		netId = netId,
		behaviour = "still",
		tier = tier,
		reward = reward,
		radius = radius,
		speed = 0,
		contactDamage = 0,
	}
end

Species.byId = {
	pollen = still("pollen", 0, 1, 1, 0.6),
	grass = still("grass", 5, 2, 2, 1.1),
	petal = still("petal", 6, 2, 2, 1.2),
	flower = still("flower", 7, 3, 6, 1.7),
	mushroom = still("mushroom", 8, 3, 6, 1.6),
	pebble = still("pebble", 9, 4, 10, 1.6),
	aphid = {
		id = "aphid",
		netId = 1,
		behaviour = "wander",
		tier = 2,
		reward = 3,
		radius = 1.2,
		speed = 8,
		contactDamage = 0,
	},
	soldierAnt = {
		id = "soldierAnt",
		netId = 2,
		behaviour = "chase",
		tier = 3,
		reward = 8,
		radius = 1.6,
		speed = 12,
		contactDamage = 6,
	},
	wasp = {
		id = "wasp",
		netId = 3,
		behaviour = "charge",
		tier = 4,
		reward = 14,
		radius = 1.8,
		speed = 16,
		contactDamage = 10,
		charge = {
			range = 18,
			windupSeconds = 0.7,
			speed = 40,
			dashSeconds = 0.55,
			restSeconds = 1.2,
		},
	},
	spiderling = {
		id = "spiderling",
		netId = 10,
		behaviour = "chase",
		tier = 4,
		reward = 16,
		radius = 1.8,
		speed = 14,
		contactDamage = 8,
	},
	-- El jefe no se come: se lo vence a embestidas (ver config/Boss).
	wolfSpider = {
		id = "wolfSpider",
		netId = 4,
		behaviour = "boss",
		tier = 99,
		reward = 150,
		radius = 12,
		speed = 12,
		contactDamage = 12,
	},
} :: { [string]: Species }

Species.byNetId = {} :: { [number]: Species }
for _, species in Species.byId do
	Species.byNetId[species.netId] = species
end

return Species
