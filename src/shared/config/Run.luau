--!strict
-- Ajustes de la run base: ritmo del server, bocado, mordisco y arenas.

local Run = {}

Run.biomeId = "daisyMeadow"

Run.simulationRate = 15
Run.snapshotRate = 10
-- Si el cliente no avisa que armó la arena en este plazo, se cancela la run.
Run.prepareTimeoutSeconds = 15

Run.baseWalkSpeed = 18
-- Margen sobre la velocidad real antes de dejar de creerle la posición al cliente.
Run.speedTolerance = 1.6

Run.eatRadius = 3
Run.bite = {
	range = 4,
	damage = 4,
	cooldownSeconds = 0.45,
}

-- Impulso de las alas.
Run.dash = {
	speed = 80,
	seconds = 0.18,
}

Run.pollenRange = 36
Run.magnetPullSpeed = 34
Run.mutationChoices = 3

-- Lo que dura la cinemática; la arena queda quieta mientras tanto.
Run.metamorphosisSeconds = 5.2

-- Vida del bicho y respiro entre golpes, para que una horda no lo borre al instante.
Run.baseHealth = 100
Run.hurtCooldownSeconds = 0.75
Run.healPerFood = 1
Run.hitRadius = 1.2

-- Tope de bocados sueltos en la arena.
Run.maxFood = 140
-- Los enemigos que persiguen aparecen en este anillo alrededor del jugador.
Run.enemySpawnRing = { min = 34, max = 70 }
Run.bossSpawnDistance = 55
-- Con el jefe en la arena la horda se achica.
Run.bossPhaseMaxAlive = 20
-- Tras ganar o perder, plazo para mirar el resultado antes de volver al hub.
Run.resultTimeoutSeconds = 30
Run.vitalsRate = 5

Run.foodPerSecond = 3
-- Primeros bocados justo delante del jugador (primer bocado antes de 10 s).
Run.starterFoodDistances = { 7, 11, 15, 19 }

Run.slots = {
	perRow = 6,
	spacing = 800,
}

-- Altura de la superficie jugable (múltiplo de 4, más 2: ver Ground).
Run.surfaceHeight = 2

return Run
