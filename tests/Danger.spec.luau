--!strict
local arena = require("./arena")
local harness = require("./harness")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Director = require("../src/shared/logic/Director")
local Health = require("../src/shared/logic/Health")
local Picks = require("../src/shared/logic/Picks")

local STEP = arena.step_seconds

local function run(state: ArenaState.State, seconds: number): { ArenaState.Telegraph }
	local telegraphs = {}
	for _ = 1, math.floor(seconds / STEP) do
		for _, warning in arena.step(state, STEP).telegraphs do
			table.insert(telegraphs, warning)
		end
	end
	return telegraphs
end

return {
	["soldier ants walk to a larva and hurt on contact"] = function()
		local state = arena.empty()
		local ant = arena.place(state, "soldierAnt", 12, 0)
		run(state, 2)
		harness.truthy(ant.x < 4)
		harness.truthy(state.health < state.maxHealth)
	end,
	["what you can eat runs away from you"] = function()
		local state = arena.empty()
		state.formId = "rhinoBeetle"
		local ant = arena.place(state, "soldierAnt", 14, 0)
		arena.step(state, STEP)
		harness.truthy(ant.x > 14)
	end,
	["a wasp warns before it charges"] = function()
		local state = arena.empty()
		local wasp = arena.place(state, "wasp", 16, 0)
		local telegraphs = run(state, STEP * 2)
		harness.equal(#telegraphs, 1)
		local x = wasp.x
		run(state, 0.4)
		harness.near(wasp.x, x)
		run(state, 0.8)
		harness.truthy(wasp.x < x - 10)
	end,
	["a dash makes the bug safe for a moment"] = function()
		local state = arena.empty()
		ArenaSim.dash(state)
		Health.hurt(state, ArenaState.newEvents(), 10)
		harness.equal(state.health, state.maxHealth)
	end,
	["one breather between hits"] = function()
		local state = arena.empty()
		Health.hurt(state, ArenaState.newEvents(), 10)
		Health.hurt(state, ArenaState.newEvents(), 10)
		harness.equal(state.health, state.maxHealth - 10)
	end,
	["the shell absorbs damage and grows back"] = function()
		local state = arena.empty()
		state.owned.shell = 1
		Picks.refreshStats(state)
		Health.tick(state, STEP)
		Health.hurt(state, ArenaState.newEvents(), 8)
		harness.equal(state.health, state.maxHealth)
		harness.truthy(state.shield < state.stats.shield)
		Health.tick(state, state.stats.shieldRecharge)
		harness.equal(state.shield, state.stats.shield)
	end,
	["losing all health ends the run and freezes the arena"] = function()
		local state = arena.empty()
		local events = ArenaState.newEvents()
		Health.hurt(state, events, state.maxHealth)
		harness.equal(events.finished, "defeat")
		harness.truthy(ArenaSim.isFrozen(state))
	end,
	["the critters of the arena follow the player's form"] = function()
		local state = arena.empty()
		harness.equal(Director.critters(state, arena.biome), arena.biome.stages[1])
		state.formId = "mantis"
		harness.equal(Director.critters(state, arena.biome), arena.biome.stages[4])
	end,
}
