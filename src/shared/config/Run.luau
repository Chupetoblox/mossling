--!strict
-- Ajustes de la run base: ritmo del server, bocado, embestida, combo y arenas.

local Run = {}

Run.biomeId = "daisyMeadow"

Run.simulationRate = 15
Run.snapshotRate = 10
-- Si el cliente no avisa que armó la arena en este plazo, se cancela la run.
Run.prepareTimeoutSeconds = 15

Run.baseWalkSpeed = 24
-- Margen sobre la velocidad real antes de dejar de creerle la posición al cliente.
Run.speedTolerance = 1.6

-- Alcance del bocado (crece con el cuerpo) e imán suave que todos tienen.
Run.eatRadius = 2.6
Run.baseMagnetRadius = 5
Run.magnetPullSpeed = 40

-- Embestida: sirve para esquivar y para golpear al jefe.
Run.dash = {
	speed = 90,
	seconds = 0.2,
	cooldownSeconds = 1.4,
	-- Margen en que el server la sigue dando por activa (latencia).
	graceSeconds = 0.35,
	safeSeconds = 0.4,
}

-- Comer seguido multiplica el Size ganado y acelera.
Run.combo = {
	windowSeconds = 2.2,
	bitesPerStep = 8,
	maxMultiplier = 3,
	speedPerStep = 0.08,
}

-- Variante dorada: rara y mucho más nutritiva.
Run.shiny = { chance = 0.025, rewardMultiplier = 6 }

Run.mutationChoices = 3

-- Lo que dura la cinemática; la arena queda quieta mientras tanto.
Run.metamorphosisSeconds = 2.2

-- Vida del bicho y respiro entre golpes, para que un grupo no lo borre al instante.
Run.baseHealth = 100
Run.hurtCooldownSeconds = 1
Run.healPerBite = 1
Run.hitRadius = 1.2

-- Reposición por segundo de lo quieto y de los bichos.
Run.pickupsPerSecond = 10
Run.crittersPerSecond = 5
-- Los que persiguen aparecen en este anillo alrededor del jugador.
Run.enemySpawnRing = { min = 34, max = 70 }
Run.aggroRadius = 22
Run.fleeRadius = 16
Run.bossSpawnDistance = 60
-- Tras ganar o perder, plazo para mirar el resultado antes de volver al hub.
Run.resultTimeoutSeconds = 30
Run.vitalsRate = 5

-- Primeros bocados justo delante del jugador (primer bocado antes de 10 s).
Run.starterFoodDistances = { 7, 11, 15, 19, 23, 27 }

Run.slots = {
	perRow = 6,
	spacing = 800,
}

-- Altura de la superficie jugable (múltiplo de 4, más 2: ver Ground).
Run.surfaceHeight = 2

return Run
