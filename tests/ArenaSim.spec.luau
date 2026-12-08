--!strict
local arena = require("./arena")
local harness = require("./harness")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Leveling = require("../src/shared/logic/Leveling")
local Director = require("../src/shared/logic/Director")
local SlotPool = require("../src/shared/logic/SlotPool")

-- Camina hacia un punto eligiendo la primera carta cuando aparece.
local function walk(state: ArenaState.State, x: number, z: number, seconds: number): number
	local gained = 0
	local roll = arena.random()
	for _ = 1, math.floor(seconds * Run.simulationRate) do
		if state.offer then
			Leveling.choose(state, state.offer[1].id, roll)
		end
		local input = { x = x, z = z }
		gained += ArenaSim.step(state, arena.biome, input, 1 / Run.simulationRate, roll).gained
	end
	return gained
end

return {
	["starts with food, including bites right ahead"] = function()
		local state, events = ArenaSim.new(arena.biome, {}, arena.random())
		harness.equal(state.foodCount, arena.biome.foodCount)
		harness.equal(#events.spawned, arena.biome.foodCount)
		harness.equal(events.spawned[1].z, -Run.starterFoodDistances[1])
	end,
	["walking onto food grows the bug"] = function()
		local state = ArenaSim.new(arena.biome, {}, arena.random())
		local gained = walk(state, 0, -20, 3)
		harness.truthy(gained >= #Run.starterFoodDistances)
		harness.equal(state.size, gained)
	end,
	["a teleporting client cannot reach faraway food"] = function()
		local state = ArenaSim.new(arena.biome, {}, arena.random())
		walk(state, 1000, 0, 1 / Run.simulationRate)
		local limit = state.stats.walkSpeed * Run.speedTolerance / Run.simulationRate
		harness.truthy(state.x <= limit + 1e-6)
	end,
	["a dash is accepted at once with wings, and only once per cooldown"] = function()
		local state = arena.empty()
		state.owned.wings = 1
		Leveling.refreshStats(state)
		arena.step(state, state.stats.dashCooldown)
		local jump = Run.dash.speed * Run.dash.seconds
		local dt = 1 / Run.simulationRate
		ArenaSim.step(state, arena.biome, { x = jump, z = 0 }, dt, arena.random())
		harness.truthy(state.x >= jump - 1e-6)
		ArenaSim.step(state, arena.biome, { x = jump * 2, z = 0 }, dt, arena.random())
		harness.truthy(state.x < jump * 1.5)
	end,
	["enemies never exceed the phase cap"] = function()
		local state = ArenaSim.new(arena.biome, {}, arena.random())
		walk(state, 0, 0, 90)
		harness.truthy(state.enemyCount > 0)
		harness.truthy(state.enemyCount <= Director.phaseAt(arena.biome, state.elapsed).maxAlive)
	end,
	["released slots are reused"] = function()
		local pool = SlotPool.new()
		harness.equal(pool.acquire(), 1)
		harness.equal(pool.acquire(), 2)
		pool.release(1)
		harness.equal(pool.acquire(), 1)
	end,
}
