--!strict
-- Formas evolutivas de la línea mariquita y su umbral de Size.

export type FormId = "larva" | "chrysalis" | "ladybug"

export type Form = {
	id: FormId,
	displayName: string,
	requiredSize: number,
	-- ADN por segundo base cuando la forma vive en el terrario (0 = no se guarda).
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
		terrariumDnaPerSecond = 0.01,
		runDnaBonus = 0,
	},
	{
		id = "chrysalis",
		displayName = "Chrysalis",
		requiredSize = 45,
		terrariumDnaPerSecond = 0.014,
		runDnaBonus = 10,
	},
	{
		id = "ladybug",
		displayName = "Ladybug",
		requiredSize = 60,
		terrariumDnaPerSecond = 0.02,
		runDnaBonus = 30,
	},
} :: { Form }

return Forms
