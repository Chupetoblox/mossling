--!strict
-- Formas evolutivas de la línea mariquita y su umbral de Size.
-- La crisálida no es una forma jugable: es la transición entre estas dos.

export type FormId = "larva" | "ladybug"

export type Form = {
	id: FormId,
	displayName: string,
	requiredSize: number,
	damageMultiplier: number,
	speedMultiplier: number,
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
		damageMultiplier = 1,
		speedMultiplier = 1,
		terrariumDnaPerSecond = 0.01,
		runDnaBonus = 0,
	},
	{
		id = "ladybug",
		displayName = "Ladybug",
		requiredSize = 60,
		damageMultiplier = 1.25,
		speedMultiplier = 1.1,
		terrariumDnaPerSecond = 0.02,
		runDnaBonus = 30,
	},
} :: { Form }

return Forms
