--!strict
local harness = require("./harness")
local Biomes = require("../src/shared/config/Biomes")
local Enemies = require("../src/shared/config/Enemies")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local SlotPool = require("../src/shared/logic/SlotPool")

local biome = Biomes.byId[Run.biomeId]

local function random(): () -> number
	local state = 7
	return function()
		state = (state * 48271) % 2147483647
		return state / 2147483647
	end
end

local function walk(state: ArenaSim.State, x: number, z: number, seconds: number): number
	local gained = 0
	local roll = random()
	for _ = 1, math.floor(seconds * Run.simulationRate) do
		local input = { x = x, z = z, walkSpeed = Run.baseWalkSpeed }
		gained += ArenaSim.step(state, biome, input, 1 / Run.simulationRate, roll).gained
	end
	return gained
end

local function emptyArena(): ArenaSim.State
	local state = ArenaSim.new(biome, random())
	state.entities = {}
	state.foodCount = 0
	return state
end

return {
	["starts with food, including bites right ahead"] = function()
		local state, events = ArenaSim.new(biome, random())
		harness.equal(state.foodCount, biome.foodCount)
		harness.equal(#events.spawned, biome.foodCount)
		harness.equal(events.spawned[1].z, -Run.starterFoodDistances[1])
	end,
	["walking onto food grows the bug"] = function()
		local state = ArenaSim.new(biome, random())
		local gained = walk(state, 0, -20, 3)
		harness.truthy(gained >= #Run.starterFoodDistances)
		harness.equal(state.size, gained)
	end,
	["a teleporting client cannot reach faraway food"] = function()
		local state = ArenaSim.new(biome, random())
		walk(state, 1000, 0, 1 / Run.simulationRate)
		harness.truthy(
			state.x <= Run.baseWalkSpeed * Run.speedTolerance / Run.simulationRate + 1e-6
		)
	end,
	["auto bite defeats a nearby enemy and drops its reward"] = function()
		local state = emptyArena()
		local aphid = Enemies.byId.aphid
		state.entities[1] = {
			id = 1,
			kind = aphid.netId,
			x = 4,
			z = 0,
			health = Run.bite.damage,
			value = aphid.sizeReward,
			heading = 0,
			turnIn = 100,
		}
		state.enemyCount = 1
		state.nextId = 1
		local events = ArenaSim.step(state, biome, { x = 0, z = 0, walkSpeed = 0 }, 0.01, random())
		harness.equal(events.bitten, 1)
		harness.equal(events.removed[1].reason, "defeated")
		harness.equal(state.enemyCount, 0)
		harness.equal(events.spawned[#events.spawned].kind, ArenaSim.foodKind)
	end,
	["enemies never exceed the phase cap"] = function()
		local state = ArenaSim.new(biome, random())
		walk(state, 0, 0, 90)
		harness.truthy(state.enemyCount > 0)
		harness.truthy(state.enemyCount <= biome.phases[1].maxAlive)
	end,
	["released slots are reused"] = function()
		local pool = SlotPool.new()
		harness.equal(pool.acquire(), 1)
		harness.equal(pool.acquire(), 2)
		pool.release(1)
		harness.equal(pool.acquire(), 1)
	end,
}
