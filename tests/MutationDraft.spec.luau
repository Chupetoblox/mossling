--!strict
local harness = require("./harness")
local Mutations = require("../src/shared/config/Mutations")
local MutationDraft = require("../src/shared/logic/MutationDraft")

local function sequence(values: { number }): () -> number
	local index = 0
	return function()
		index = index % #values + 1
		return values[index]
	end
end

local function maxedExcept(keep: number): { [string]: number }
	local owned = {}
	for index, mutation in Mutations.list do
		if index > keep then
			owned[mutation.id] = Mutations.maxLevel
		end
	end
	return owned
end

return {
	["the slice ships at least six mutations with three levels"] = function()
		harness.truthy(#Mutations.list >= 6)
		for _, mutation in Mutations.list do
			harness.equal(#mutation.levels, Mutations.maxLevel)
		end
	end,
	["offers three distinct mutations"] = function()
		local choices = MutationDraft.draft({}, 3, sequence({ 0, 0.5, 0.99 }))
		harness.equal(#choices, 3)
		harness.truthy(choices[1].id ~= choices[2].id)
		harness.truthy(choices[2].id ~= choices[3].id)
		harness.truthy(choices[1].id ~= choices[3].id)
	end,
	["offers the next level of an owned mutation"] = function()
		local first = Mutations.list[1]
		local choices = MutationDraft.draft({ [first.id] = 2 }, 1, sequence({ 0 }))
		harness.equal(choices[1].id, first.id)
		harness.equal(choices[1].nextLevel, 3)
	end,
	["skips maxed mutations and returns fewer when the pool runs out"] = function()
		local choices = MutationDraft.draft(maxedExcept(2), 3, sequence({ 0.7 }))
		harness.equal(#choices, 2)
	end,
	["only accepts an offered id"] = function()
		local offered = { { id = "wings", nextLevel = 1 } }
		harness.truthy(MutationDraft.findOffered(offered, "wings"))
		harness.equal(MutationDraft.findOffered(offered, "venom"), nil)
	end,
}
