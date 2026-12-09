--!strict
local arena = require("./arena")
local harness = require("./harness")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Picks = require("../src/shared/logic/Picks")
local Progression = require("../src/shared/logic/Progression")

local function grown(): (ArenaState.State, ArenaState.Events)
	local state = arena.empty()
	state.size = Progression.formById("ladybug").requiredSize
	return state, arena.step(state, arena.step_seconds)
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
	["the new form's bonus applies when it ends, with three cards"] = function()
		local state = grown()
		local speed = state.stats.walkSpeed
		harness.equal(state.offer, nil)
		local events = arena.step(state, Run.metamorphosisSeconds)
		harness.truthy(events.evolved)
		harness.truthy(state.stats.walkSpeed > speed)
		harness.equal(#(state.offer :: any), Run.mutationChoices)
		harness.truthy(ArenaSim.isFrozen(state))
	end,
	["only an offered card can be chosen"] = function()
		local state = grown()
		arena.step(state, Run.metamorphosisSeconds)
		local id = (state.offer :: any)[1].id
		harness.equal(Picks.choose(state, "nothing", arena.random()), false)
		harness.truthy(Picks.choose(state, id, arena.random()))
		harness.equal(state.owned[id], 1)
		harness.equal(ArenaSim.isFrozen(state), false)
	end,
	["each later bug is tougher and starts at full health"] = function()
		local state = grown()
		arena.step(state, Run.metamorphosisSeconds)
		Picks.choose(state, (state.offer :: any)[1].id, arena.random())
		local health = state.maxHealth
		state.health = 1
		state.size = Progression.formById("rhinoBeetle").requiredSize
		local events = arena.step(state, arena.step_seconds)
		harness.equal(events.evolvedFrom, "ladybug")
		arena.step(state, Run.metamorphosisSeconds)
		harness.truthy(state.maxHealth > health)
		harness.equal(state.health, state.maxHealth)
	end,
}
