--!strict
-- Lógica pura de ADN: árbol permanente, recompensa de run y terrario.

local Balance = require("../config/Balance")
local EvolutionTree = require("../config/EvolutionTree")
local Forms = require("../config/Forms")
local Perks = require("./Perks")
local ProfileSchema = require("./ProfileSchema")

export type RunResult = {
	maxSize: number,
	formId: string,
	victory: boolean,
}

export type PurchaseError = "unknownNode" | "maxLevel" | "notEnoughDna"

local Economy = {}

function Economy.findNode(nodeId: string): EvolutionTree.Node?
	for _, node in EvolutionTree.nodes do
		if node.id == nodeId then
			return node
		end
	end
	return nil
end

function Economy.upgradeCost(node: EvolutionTree.Node, level: number): number
	return math.floor(node.baseCost * node.costRatio ^ level + 0.5)
end

-- Valida todo antes de escribir, así nunca queda una compra a medias.
function Economy.purchaseUpgrade(
	data: ProfileSchema.ProfileData,
	nodeId: string
): (boolean, PurchaseError?)
	local node = Economy.findNode(nodeId)
	if not node then
		return false, "unknownNode"
	end
	local level = data.evolution[nodeId] or 0
	if level >= node.maxLevel then
		return false, "maxLevel"
	end
	local cost = Economy.upgradeCost(node, level)
	if data.dna < cost then
		return false, "notEnoughDna"
	end
	data.dna -= cost
	data.evolution[nodeId] = level + 1
	return true, nil
end

-- Multiplicador permanente de una estadística según los niveles comprados.
function Economy.statMultiplier(evolution: { [string]: number }, stat: string): number
	local bonus = 0
	for _, node in EvolutionTree.nodes do
		if node.stat == stat then
			bonus += node.bonusPerLevel * math.min(evolution[node.id] or 0, node.maxLevel)
		end
	end
	return 1 + bonus
end

local function findForm(formId: string): Forms.Form?
	for _, form in Forms.ordered do
		if form.id == formId then
			return form
		end
	end
	return nil
end

function Economy.runReward(result: RunResult): number
	local reward = Balance.runReward
	local form = findForm(result.formId)
	local total = math.max(result.maxSize, 0) * reward.dnaPerSize
	total += if form then form.runDnaBonus else 0
	total += if result.victory then reward.victoryBonus else 0
	return math.floor(total)
end

-- Lo que rinde un habitante, sin contar el árbol permanente.
function Economy.entryDnaPerSecond(entry: ProfileSchema.TerrariumEntry): number
	local form = findForm(entry.formId)
	if not form then
		return 0
	end
	return form.terrariumDnaPerSecond * (1 + entry.size * Balance.terrarium.sizeBonusPerPoint)
end

function Economy.terrariumDnaPerSecond(data: ProfileSchema.ProfileData, perks: Perks.Perks?): number
	local active = perks or Perks.none
	local total = 0
	for index, entry in data.terrarium do
		if index > active.terrariumSlots then
			break
		end
		total += Economy.entryDnaPerSecond(entry)
	end
	local upgrades = Economy.statMultiplier(data.evolution, "terrariumDna")
	return total * upgrades * active.dnaMultiplier
end

-- Ganancia offline con tope; un reloj atrasado nunca resta.
function Economy.offlineEarnings(dnaPerSecond: number, lastSeenAt: number, now: number): number
	if lastSeenAt <= 0 then
		return 0
	end
	local terrarium = Balance.terrarium
	local elapsed = math.clamp(now - lastSeenAt, 0, terrarium.offlineCapSeconds)
	return math.floor(elapsed * dnaPerSecond * terrarium.offlineEfficiency)
end

return Economy
