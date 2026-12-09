--!strict
local harness = require("./harness")
local Balance = require("../src/shared/config/Balance")
local EvolutionTree = require("../src/shared/config/EvolutionTree")
local Economy = require("../src/shared/logic/Economy")
local ProfileSchema = require("../src/shared/logic/ProfileSchema")

local vigor = EvolutionTree.nodes[1]

local function profileWith(dna: number): ProfileSchema.ProfileData
	local data = ProfileSchema.default()
	data.dna = dna
	return data
end

return {
	["upgrade cost grows exponentially"] = function()
		harness.equal(Economy.upgradeCost(vigor, 0), vigor.baseCost)
		harness.truthy(Economy.upgradeCost(vigor, 5) > Economy.upgradeCost(vigor, 4))
	end,
	["purchase spends DNA and raises the level"] = function()
		local data = profileWith(vigor.baseCost + 7)
		harness.truthy(Economy.purchaseUpgrade(data, vigor.id))
		harness.equal(data.dna, 7)
		harness.equal(data.evolution[vigor.id], 1)
	end,
	["purchase is rejected without enough DNA"] = function()
		local data = profileWith(vigor.baseCost - 1)
		local ok, problem = Economy.purchaseUpgrade(data, vigor.id)
		harness.equal(ok, false)
		harness.equal(problem, "notEnoughDna")
		harness.equal(data.dna, vigor.baseCost - 1)
	end,
	["purchase is rejected for unknown or maxed nodes"] = function()
		local data = profileWith(1e9)
		local _, unknown = Economy.purchaseUpgrade(data, "nope")
		harness.equal(unknown, "unknownNode")
		data.evolution[vigor.id] = vigor.maxLevel
		local _, maxed = Economy.purchaseUpgrade(data, vigor.id)
		harness.equal(maxed, "maxLevel")
	end,
	["stat multiplier adds the bought levels"] = function()
		local multiplier = Economy.statMultiplier({ [vigor.id] = 2 }, vigor.stat)
		harness.near(multiplier, 1 + 2 * vigor.bonusPerLevel)
	end,
	["run reward includes form and victory bonuses"] = function()
		local lost = Economy.runReward({ maxSize = 100, formId = "larva", victory = false })
		local won = Economy.runReward({ maxSize = 100, formId = "ladybug", victory = true })
		harness.equal(lost, math.floor(100 * Balance.runReward.dnaPerSize))
		harness.truthy(won > lost + Balance.runReward.victoryBonus)
	end,
	["terrarium only counts the available slots"] = function()
		local data = ProfileSchema.default()
		for _ = 1, Balance.terrarium.slots do
			table.insert(data.terrarium, { formId = "ladybug", size = 0, createdAt = 1 })
		end
		local full = Economy.terrariumDnaPerSecond(data)
		table.insert(data.terrarium, { formId = "ladybug", size = 0, createdAt = 1 })
		harness.near(Economy.terrariumDnaPerSecond(data), full)
	end,
	["offline earnings are capped and never negative"] = function()
		local terrarium = Balance.terrarium
		local capped = Economy.offlineEarnings(1, 10, 10 + terrarium.offlineCapSeconds * 3)
		harness.equal(capped, terrarium.offlineCapSeconds * terrarium.offlineEfficiency)
		harness.equal(Economy.offlineEarnings(1, 500, 100), 0)
		harness.equal(Economy.offlineEarnings(1, 0, 100), 0)
	end,
}
