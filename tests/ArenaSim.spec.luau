--!strict
local arena = require("./arena")
local harness = require("./harness")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local SlotPool = require("../src/shared/logic/SlotPool")

local function walk(state: ArenaState.State, x: number, z: number, seconds: number): number
	local gained = 0
	local roll = arena.random()
	for _ = 1, math.floor(seconds * Run.simulationRate) do
		local input = { x = x, z = z }
		gained += ArenaSim.step(state, arena.biome, input, arena.step_seconds, roll).gained
	end
	return gained
end

return {
	["the arena starts full, with bites right ahead"] = function()
		local state, events = ArenaSim.new(arena.biome, {}, arena.random())
		harness.truthy(ArenaState.countOf(state, "pollen") >= arena.biome.pickups.pollen)
		harness.equal(ArenaState.countOf(state, "pebble"), arena.biome.pickups.pebble)
		harness.equal(events.spawned[1].z, -Run.starterFoodDistances[1])
	end,
	["walking onto pollen grows the bug"] = function()
		local state = ArenaSim.new(arena.biome, {}, arena.random())
		local gained = walk(state, 0, -30, 2)
		harness.truthy(gained >= #Run.starterFoodDistances)
		harness.equal(state.size, gained)
	end,
	["a teleporting client cannot reach faraway food"] = function()
		local state = ArenaSim.new(arena.biome, {}, arena.random())
		walk(state, 1000, 0, arena.step_seconds)
		local limit = state.stats.walkSpeed * Run.speedTolerance * arena.step_seconds
		harness.truthy(state.x <= limit + Run.dash.speed * Run.dash.seconds * 0.1)
	end,
	["a dash is allowed once per cooldown"] = function()
		local state = arena.empty()
		harness.truthy(ArenaSim.dash(state))
		harness.equal(ArenaSim.dash(state), false)
		arena.step(state, state.stats.dashCooldown)
		harness.truthy(ArenaSim.dash(state))
	end,
	["released slots are reused"] = function()
		local pool = SlotPool.new()
		harness.equal(pool.acquire(), 1)
		harness.equal(pool.acquire(), 2)
		pool.release(1)
		harness.equal(pool.acquire(), 1)
	end,
}
