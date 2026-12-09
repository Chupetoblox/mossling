--!strict
local arena = require("./arena")
local harness = require("./harness")
local Run = require("../src/shared/config/Run")
local ArenaState = require("../src/shared/logic/ArenaState")
local Feeding = require("../src/shared/logic/Feeding")
local Picks = require("../src/shared/logic/Picks")
local Stats = require("../src/shared/logic/Stats")

local function feed(state: ArenaState.State, dt: number): ArenaState.Events
	local events = ArenaState.newEvents()
	Feeding.step(state, events, dt)
	return events
end

local function withMutation(id: string): ArenaState.State
	local state = arena.empty()
	state.owned[id] = 1
	Picks.refreshStats(state)
	return state
end

return {
	["a larva eats pollen and nothing bigger"] = function()
		local state = arena.empty()
		arena.place(state, "pollen", 1, 0)
		arena.place(state, "grass", -1, 0)
		local events = feed(state, 0.01)
		harness.equal(#events.removed, 1)
		harness.equal(ArenaState.countOf(state, "grass"), 1)
	end,
	["a golden bite is worth several times more"] = function()
		local plain, golden = arena.empty(), arena.empty()
		plain.formId, golden.formId = "ladybug", "ladybug"
		arena.place(plain, "grass", 1, 0)
		arena.place(golden, "grass", 1, 0).shiny = true
		feed(plain, 0.01)
		feed(golden, 0.01)
		harness.equal(golden.size, plain.size * Run.shiny.rewardMultiplier)
	end,
	["each form adds new things to the menu"] = function()
		local state = arena.empty()
		state.formId = "ladybug"
		arena.place(state, "grass", 1, 0)
		arena.place(state, "aphid", -1, 0)
		arena.place(state, "soldierAnt", 0, 1)
		feed(state, 0.01)
		harness.equal(ArenaState.countOf(state, "grass"), 0)
		harness.equal(ArenaState.countOf(state, "aphid"), 0)
		harness.equal(ArenaState.countOf(state, "soldierAnt"), 1)
	end,
	["eating without stopping multiplies the size gained"] = function()
		local state = arena.empty()
		for _ = 1, Run.combo.bitesPerStep do
			arena.place(state, "pollen", 1, 0)
		end
		local events = feed(state, 0.01)
		harness.equal(Feeding.multiplier(state), 2)
		harness.truthy(events.comboChanged)
		harness.truthy(events.gained > Run.combo.bitesPerStep)
		harness.truthy(Feeding.walkSpeed(state) > state.stats.walkSpeed)
		feed(state, state.stats.comboWindow)
		harness.equal(Feeding.multiplier(state), 1)
	end,
	["nearby snacks slide towards the bug"] = function()
		local state = arena.empty()
		local morsel = arena.place(state, "pollen", 4.8, 0)
		state.stats.reachMultiplier = 0.1
		feed(state, 0.05)
		harness.truthy(morsel.x < 4.8 and morsel.moved)
	end,
	["firefly gulp swallows what is around and then rests"] = function()
		local state = withMutation("fireflyPulse")
		state.stats.magnetRadius = 0
		arena.place(state, "pollen", 12, 0)
		harness.truthy(feed(state, 0.01).pulsed)
		arena.place(state, "pollen", 12, 0)
		harness.equal(feed(state, 0.01).pulsed, false)
	end,
	["synergies and the permanent tree change the stats"] = function()
		local plain = Stats.resolve({ nectar = 1 }, 1, {})
		local combined = Stats.resolve({ nectar = 1, mandibles = 1 }, 1, {})
		harness.truthy(combined.sizeGain > plain.sizeGain)
		local swift = Stats.resolve({}, 1, { swiftness = 2, appetite = 2 })
		harness.truthy(swift.walkSpeed > plain.walkSpeed)
		harness.truthy(swift.sizeGain > 1)
	end,
}
