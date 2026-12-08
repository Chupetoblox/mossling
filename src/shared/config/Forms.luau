--!strict
-- Bichos en los que se transforma el jugador, cada uno más grande que el anterior.
-- No es una línea evolutiva real: la gracia es querer llegar al siguiente.

export type FormId = "larva" | "ladybug" | "rhinoBeetle" | "mantis"

export type Form = {
	id: FormId,
	displayName: string,
	requiredSize: number,
	-- Cuánto más grande se ve (y alcanza) que lo que ya da el Size.
	bodyScale: number,
	damageMultiplier: number,
	speedMultiplier: number,
	healthMultiplier: number,
	-- ADN por segundo base cuando la forma vive en el terrario.
	terrariumDnaPerSecond: number,
	-- Bonus de ADN al terminar la run en esta forma.
	runDnaBonus: number,
}

local Forms = {}

-- Ordenadas por umbral ascendente.
Forms.ordered = {
	{
		id = "larva",
		displayName = "Larva",
		requiredSize = 0,
		bodyScale = 1,
		damageMultiplier = 1,
		speedMultiplier = 1,
		healthMultiplier = 1,
		terrariumDnaPerSecond = 0.01,
		runDnaBonus = 0,
	},
	{
		id = "ladybug",
		displayName = "Ladybug",
		requiredSize = 60,
		bodyScale = 1,
		damageMultiplier = 1.25,
		speedMultiplier = 1.1,
		healthMultiplier = 1,
		terrariumDnaPerSecond = 0.02,
		runDnaBonus = 30,
	},
	{
		id = "rhinoBeetle",
		displayName = "Rhino Beetle",
		requiredSize = 220,
		bodyScale = 1.25,
		damageMultiplier = 1.6,
		speedMultiplier = 1.12,
		healthMultiplier = 1.4,
		terrariumDnaPerSecond = 0.035,
		runDnaBonus = 60,
	},
	{
		id = "mantis",
		displayName = "Mantis",
		requiredSize = 500,
		bodyScale = 1.4,
		damageMultiplier = 2.1,
		speedMultiplier = 1.2,
		healthMultiplier = 1.7,
		terrariumDnaPerSecond = 0.06,
		runDnaBonus = 110,
	},
} :: { Form }

return Forms
