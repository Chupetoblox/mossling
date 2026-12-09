--!strict
local arena = require("./arena")
local harness = require("./harness")
local Balance = require("../src/shared/config/Balance")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")
local Health = require("../src/shared/logic/Health")
local Perks = require("../src/shared/logic/Perks")
local ProfileSchema = require("../src/shared/logic/ProfileSchema")
local Receipts = require("../src/shared/logic/Receipts")
local Terrarium = require("../src/shared/logic/Terrarium")

local RUN = { size = 1000, formId = "ladybug", victory = false, owned = {} }

local function knockOut(state: ArenaState.State): ArenaState.Events
	local events = ArenaState.newEvents()
	Health.hurt(state, events, state.maxHealth + state.shield + 1)
	return events
end

return {
	["a receipt grants its revive only once"] = function()
		local data = ProfileSchema.default()
		harness.truthy(Receipts.grantRevive(data, "abc"))
		harness.equal(Receipts.grantRevive(data, "abc"), false)
		harness.equal(data.reviveTokens, 1)
	end,
	["a knocked out bug can revive once"] = function()
		local state = arena.empty()
		state.canRevive = true
		local events = knockOut(state)
		harness.truthy(events.downed)
		harness.equal(state.outcome, nil)
		harness.truthy(ArenaSim.isFrozen(state))
		harness.truthy(ArenaSim.revive(state))
		harness.equal(state.health, state.maxHealth)
		state.invulnerable = 0
		knockOut(state)
		harness.equal(state.outcome, "defeat")
	end,
	["reviving clears nearby enemies"] = function()
		local state = arena.empty()
		state.canRevive = true
		arena.place(state, "wasp", 5, 0)
		knockOut(state)
		ArenaSim.revive(state)
		harness.equal(ArenaState.countOf(state, "wasp"), 0)
	end,
	["giving up ends the run in defeat"] = function()
		local state = arena.empty()
		state.canRevive = true
		knockOut(state)
		harness.truthy(ArenaSim.giveUp(state))
		harness.equal(state.outcome, "defeat")
		harness.equal(ArenaSim.revive(state), false)
	end,
	["the 2x pass doubles the run reward"] = function()
		local plain = Terrarium.settleRun(ProfileSchema.default(), RUN, 1)
		local double = Terrarium.settleRun(ProfileSchema.default(), RUN, 1, Perks.from(true, false))
		harness.equal(double.dna, plain.dna * 2)
		harness.truthy(double.doubled)
	end,
	["extra homes count only while the pass is active"] = function()
		local data = ProfileSchema.default()
		local big = Perks.from(false, true)
		for index = 1, big.terrariumSlots do
			Terrarium.settleRun(data, RUN, index, big)
		end
		harness.equal(#data.terrarium, big.terrariumSlots)
		harness.equal(Terrarium.settleRun(data, RUN, 99).joined, false)
		harness.equal(#data.terrarium, big.terrariumSlots)
		local shown = Terrarium.decode(Terrarium.encode(data.terrarium))
		harness.equal(#shown, Balance.terrarium.slots)
	end,
}
