--!strict
local harness = require("./harness")
local arena = require("./arena")
local Enemies = require("../src/shared/config/Enemies")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Director = require("../src/shared/logic/Director")
local Health = require("../src/shared/logic/Health")
local Leveling = require("../src/shared/logic/Leveling")

local STEP = 1 / Run.simulationRate

local function place(state: ArenaState.State, id: string, x: number): ArenaState.Entity
	return ArenaState.add(state, ArenaState.newEvents(), Enemies.byId[id].netId, x, 0)
end

local function run(state: ArenaState.State, seconds: number): { ArenaState.Telegraph }
	local telegraphs = {}
	for _ = 1, math.floor(seconds / STEP) do
		for _, warning in arena.step(state, STEP).telegraphs do
			table.insert(telegraphs, warning)
		end
	end
	return telegraphs
end

local function atBossTime(): ArenaState.State
	local state = arena.empty()
	state.elapsed = arena.biome.bossAt
	arena.step(state, STEP)
	return state
end

return {
	["soldier ants walk to the player and hurt on contact"] = function()
		local state = arena.empty()
		local ant = place(state, "soldierAnt", 12)
		ant.health = 1000
		run(state, 2)
		harness.truthy(ant.x < 4)
		harness.truthy(state.health < state.maxHealth)
	end,
	["a wasp warns before it charges"] = function()
		local state = arena.empty()
		local wasp = place(state, "wasp", 16)
		wasp.health = 1000
		local telegraphs = run(state, STEP * 2)
		harness.equal(#telegraphs, 1)
		local x = wasp.x
		run(state, 0.4)
		harness.near(wasp.x, x)
		run(state, 0.8)
		harness.truthy(wasp.x < x - 10)
	end,
	["a crowd does not stack on one point"] = function()
		local state = arena.empty()
		local first = place(state, "soldierAnt", 40)
		local second = place(state, "soldierAnt", 40)
		arena.step(state, STEP)
		harness.truthy(math.abs(first.x - second.x) + math.abs(first.z - second.z) > 1)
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
		Leveling.refreshStats(state)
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
	["later phases raise the cap to a hundred or more"] = function()
		local phases = arena.biome.phases
		local last = Director.phaseAt(arena.biome, phases[#phases].startsAt)
		harness.truthy(last.maxAlive >= 100)
		harness.equal(Director.phaseAt(arena.biome, 0).maxAlive, phases[1].maxAlive)
	end,
	["the boss arrives once and calls ants"] = function()
		local state = atBossTime()
		local boss = state.entities[state.bossId :: number]
		harness.truthy(boss)
		arena.step(state, STEP)
		harness.equal(state.entities[state.bossId :: number], boss)
		local before = state.enemyCount
		state.health, state.maxHealth = 1e6, 1e6
		run(state, (Enemies.byId.wolfSpider.summon :: Enemies.Summon).everySeconds)
		harness.truthy(state.enemyCount > before)
	end,
	["defeating the boss wins the run"] = function()
		local state = atBossTime()
		local events = ArenaState.newEvents()
		local boss = state.entities[state.bossId :: number]
		ArenaState.damage(state, events, boss, boss.health)
		harness.equal(events.finished, "victory")
		harness.equal(state.size, Enemies.byId.wolfSpider.sizeReward)
	end,
}
