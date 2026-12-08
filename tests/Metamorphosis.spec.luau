--!strict
local harness = require("./harness")
local arena = require("./arena")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Leveling = require("../src/shared/logic/Leveling")
local Progression = require("../src/shared/logic/Progression")

local function grown(): (ArenaState.State, ArenaState.Events)
	local state = arena.empty()
	state.size = Progression.formById("ladybug").requiredSize
	return state, arena.step(state, 1 / Run.simulationRate)
end

return {
	["reaching the threshold starts the metamorphosis and freezes the arena"] = function()
		local state, events = grown()
		harness.equal(events.evolving, "ladybug")
		harness.truthy(ArenaSim.isFrozen(state))
		local elapsed = state.elapsed
		arena.step(state, 1)
		harness.equal(state.elapsed, elapsed)
	end,
	["the new form's bonus applies when it ends, once"] = function()
		local state = grown()
		local speed = state.stats.walkSpeed
		local events = arena.step(state, Run.metamorphosisSeconds)
		harness.truthy(events.evolved)
		harness.truthy(state.stats.walkSpeed > speed)
		harness.equal(arena.step(state, 1 / Run.simulationRate).evolving, nil)
	end,
	["each later bug is tougher and starts at full health"] = function()
		local state = grown()
		arena.step(state, Run.metamorphosisSeconds)
		local health, damage = state.maxHealth, state.stats.biteDamage
		state.size = Progression.formById("rhinoBeetle").requiredSize
		local events = arena.step(state, 1 / Run.simulationRate)
		harness.equal(events.evolvedFrom, "ladybug")
		arena.step(state, Run.metamorphosisSeconds)
		harness.truthy(state.maxHealth > health and state.stats.biteDamage > damage)
		harness.equal(state.health, state.maxHealth)
	end,
	["cards cannot be chosen during the metamorphosis"] = function()
		local state = grown()
		Leveling.grant(state, 100, arena.random())
		local offer = state.offer
		harness.truthy(offer)
		local id = (offer :: any)[1].id
		harness.equal(Leveling.choose(state, id, arena.random()), false)
		arena.step(state, Run.metamorphosisSeconds)
		harness.equal(Leveling.choose(state, id, arena.random()), true)
	end,
}
