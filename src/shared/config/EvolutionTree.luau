--!strict
-- Árbol permanente. Costo exponencial con tope (ver Pricing Curves del vault):
-- cost(L) = baseCost * costRatio^L; beneficio aditivo por nivel.

export type Node = {
	id: string,
	displayName: string,
	description: string,
	stat: string,
	bonusPerLevel: number,
	baseCost: number,
	costRatio: number,
	maxLevel: number,
}

local EvolutionTree = {}

EvolutionTree.nodes = {
	{
		id = "vigor",
		displayName = "Vigor",
		description = "+8% max health per level.",
		stat = "maxHealth",
		bonusPerLevel = 0.08,
		baseCost = 40,
		costRatio = 1.18,
		maxLevel = 10,
	},
	{
		id = "appetite",
		displayName = "Appetite",
		description = "+6% Size per bite per level.",
		stat = "sizeGain",
		bonusPerLevel = 0.06,
		baseCost = 60,
		costRatio = 1.18,
		maxLevel = 10,
	},
	{
		id = "swiftness",
		displayName = "Swiftness",
		description = "+3% move speed per level.",
		stat = "moveSpeed",
		bonusPerLevel = 0.03,
		baseCost = 50,
		costRatio = 1.18,
		maxLevel = 10,
	},
	{
		id = "incubation",
		displayName = "Incubation",
		description = "+10% terrarium DNA per level.",
		stat = "terrariumDna",
		bonusPerLevel = 0.1,
		baseCost = 80,
		costRatio = 1.22,
		maxLevel = 10,
	},
} :: { Node }

return EvolutionTree
