--!strict
-- Ajustes de la run base: ritmo del server, bocado, mordisco y arenas.

local Run = {}

Run.biomeId = "daisyMeadow"
-- Fases de horda habilitadas; las siguientes necesitan los comportamientos de la fase 4.
Run.unlockedPhases = 1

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

Run.foodPerSecond = 3
-- Primeros bocados justo delante del jugador (primer bocado antes de 10 s).
Run.starterFoodDistances = { 7, 11, 15, 19 }
-- Distancia mínima al jugador a la que puede aparecer un enemigo.
Run.enemySpawnClearance = 28

Run.slots = {
	perRow = 6,
	spacing = 800,
}

-- Altura de la superficie jugable (múltiplo de 4, más 2: ver Ground).
Run.surfaceHeight = 2

return Run
