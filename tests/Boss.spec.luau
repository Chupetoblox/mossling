--!strict
local arena = require("./arena")
local harness = require("./harness")
local Boss = require("../src/shared/config/Boss")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")

local STEP = arena.step_seconds

local function summoned(): (ArenaState.State, ArenaState.Entity)
	local state = arena.empty()
	state.formId = "mantis"
	state.size = 3500
	state.finalFormTime = arena.biome.bossDelay
	arena.step(state, STEP)
	state.health, state.maxHealth = 1e6, 1e6
	return state, state.entities[(state.boss :: ArenaState.Boss).id]
end

local function waitFor(state: ArenaState.State, boss: ArenaState.Entity, mode: string): number
	local warnings = 0
	for _ = 1, 300 do
		if boss.mode == mode then
			return warnings
		end
		warnings += #arena.step(state, STEP).telegraphs
	end
	error(`the boss never reached {mode}`)
end

-- Embiste al jefe mareado desde al lado.
local function strike(state: ArenaState.State, boss: ArenaState.Entity): ArenaState.Events
	state.x, state.z = boss.x + 13, boss.z
	state.dashCooldown = 0
	ArenaSim.dash(state)
	return arena.step(state, STEP)
end

return {
	["the boss arrives a while after becoming the last form"] = function()
		local state = arena.empty()
		state.formId, state.size = "mantis", 3500
		arena.step(state, STEP)
		harness.equal(state.boss, nil)
		arena.step(state, arena.biome.bossDelay)
		harness.truthy(state.boss)
	end,
	["it marks the floor, leaps and ends up dizzy"] = function()
		local state, boss = summoned()
		harness.equal(waitFor(state, boss, "stunned"), 1)
	end,
	["standing in the mark hurts"] = function()
		local state, boss = summoned()
		waitFor(state, boss, "stunned")
		harness.truthy(state.health < state.maxHealth)
	end,
	["only a dash on the dizzy boss lands a hit"] = function()
		local state, boss = summoned()
		strike(state, boss)
		harness.equal((state.boss :: ArenaState.Boss).hits, 0)
		waitFor(state, boss, "stunned")
		state.x, state.z = boss.x + 13, boss.z
		arena.step(state, STEP)
		harness.equal((state.boss :: ArenaState.Boss).hits, 0)
		strike(state, boss)
		harness.equal((state.boss :: ArenaState.Boss).hits, 1)
		harness.equal(boss.mode, "recoil")
	end,
	["it leaps more times as it gets angry"] = function()
		local state, boss = summoned()
		local fight = state.boss :: ArenaState.Boss
		fight.hits = Boss.hits - 2
		waitFor(state, boss, "stunned")
		strike(state, boss)
		waitFor(state, boss, "move")
		harness.truthy(fight.leapsLeft > 1)
	end,
	["the last hit wins the run"] = function()
		local state, boss = summoned()
		local events = ArenaState.newEvents()
		for _ = 1, Boss.hits do
			waitFor(state, boss, "stunned")
			events = strike(state, boss)
		end
		harness.equal(events.finished, "victory")
		harness.equal(state.boss, nil)
	end,
}
