--!strict
local arena = require("./arena")
local harness = require("./harness")
local Mutations = require("../src/shared/config/Mutations")
local ArenaState = require("../src/shared/logic/ArenaState")
local Leveling = require("../src/shared/logic/Leveling")
local Progression = require("../src/shared/logic/Progression")
local Stats = require("../src/shared/logic/Stats")

local function leveled(levels: number): ArenaState.State
	local state = arena.empty()
	local needed = 0
	for level = 1, levels do
		needed += Progression.xpToNextLevel(level)
	end
	Leveling.grant(state, needed, arena.random())
	return state
end

return {
	["levelling up offers three cards and freezes the arena"] = function()
		local state = leveled(1)
		harness.equal(state.level, 2)
		harness.equal(#(state.offer :: any), 3)
		arena.aphid(state, 30, 0)
		local before = state.elapsed
		arena.step(state, 1)
		harness.equal(state.elapsed, before)
	end,
	["choosing applies the mutation and clears the offer"] = function()
		local state = leveled(1)
		local id = (state.offer :: any)[1].id
		harness.truthy(Leveling.choose(state, id, arena.random()))
		harness.equal(state.owned[id], 1)
		harness.equal(state.offer, nil)
	end,
	["an id that was not offered is rejected"] = function()
		local state = leveled(1)
		harness.equal(Leveling.choose(state, "shell", arena.random()), false)
		harness.truthy(state.offer)
	end,
	["several levels at once queue several choices"] = function()
		local state = leveled(2)
		local first = state.offerSerial
		Leveling.choose(state, (state.offer :: any)[1].id, arena.random())
		harness.truthy(state.offer)
		harness.equal(state.offerSerial, first + 1)
	end,
	["disabled mutations are never offered"] = function()
		for _ = 1, 20 do
			local state = leveled(1)
			for _, choice in state.offer :: any do
				for _, mutation in Mutations.list do
					harness.truthy(mutation.id ~= choice.id or mutation.enabled)
				end
			end
		end
	end,
	["synergies and the permanent tree change the stats"] = function()
		local venomOnly = Stats.resolve({ venom = 1 }, 1, 1, {})
		local both = Stats.resolve({ venom = 1, mandibles = 1 }, 1, 1, {})
		harness.truthy(both.venomDps > venomOnly.venomDps)
		local swift = Stats.resolve({}, 1, 1, { swiftness = 2 })
		harness.truthy(swift.walkSpeed > venomOnly.walkSpeed)
	end,
}
