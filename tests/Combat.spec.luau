--!strict
local arena = require("./arena")
local harness = require("./harness")
local ArenaState = require("../src/shared/logic/ArenaState")
local Leveling = require("../src/shared/logic/Leveling")

local function withMutation(id: string, level: number): ArenaState.State
	local state = arena.empty()
	state.owned[id] = level
	Leveling.refreshStats(state)
	-- Sin mordisco, para medir una sola fuente de daño.
	state.biteCooldown = 1000
	return state
end

return {
	["auto bite defeats a nearby enemy and drops its reward"] = function()
		local state = arena.empty()
		local aphid = arena.aphid(state, 4, 0)
		aphid.health = state.stats.biteDamage
		local events = arena.step(state, 0.01)
		harness.equal(events.bitten, aphid.id)
		harness.equal(events.removed[1].reason, "defeated")
		harness.equal(state.enemyCount, 0)
		harness.equal(events.spawned[#events.spawned].kind, ArenaState.foodKind)
	end,
	["venom hurts everything inside its aura over time"] = function()
		local state = withMutation("venom", 1)
		local near, far = arena.aphid(state, 5, 0), arena.aphid(state, 40, 0)
		arena.step(state, 0.5)
		harness.near(near.health, 1000 - state.stats.venomDps * 0.5)
		harness.near(far.health, 1000)
	end,
	["pollen hits as many targets as it has projectiles"] = function()
		local state = withMutation("pollenShot", 2)
		for index = 1, 3 do
			arena.aphid(state, 10 + index, 0)
		end
		local events = arena.step(state, 0.01)
		harness.equal(#events.shots, state.stats.pollenCount)
		harness.equal(#arena.step(state, 0.01).shots, 0)
	end,
	["firefly pulse waits for a target and then cools down"] = function()
		local state = withMutation("fireflyPulse", 1)
		harness.equal(arena.step(state, 0.01).pulsed, false)
		arena.aphid(state, 8, 0)
		harness.truthy(arena.step(state, 0.01).pulsed)
		harness.equal(arena.step(state, 0.01).pulsed, false)
	end,
	["antennae pull food towards the bug"] = function()
		local state = withMutation("antennae", 1)
		local morsel = ArenaState.add(state, ArenaState.newEvents(), ArenaState.foodKind, 7.5, 0)
		arena.step(state, 0.05)
		harness.truthy(morsel.x < 7.5)
		harness.truthy(morsel.moved)
	end,
}
