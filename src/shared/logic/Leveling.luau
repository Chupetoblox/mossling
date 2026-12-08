--!strict
-- XP, niveles y la elección 1-de-3.

local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local MutationDraft = require("./MutationDraft")
local Progression = require("./Progression")
local Stats = require("./Stats")

type State = ArenaState.State

local Leveling = {}

local function makeOffer(state: State, random: ArenaState.Random)
	if state.offer or state.pendingLevels <= 0 then
		return
	end
	local choices = MutationDraft.draft(state.owned, Run.mutationChoices, random)
	if #choices == 0 then
		-- Todo al máximo: los niveles se acumulan sin carta.
		state.pendingLevels = 0
		return
	end
	state.offer = choices
	state.offerSerial += 1
end

function Leveling.grant(state: State, amount: number, random: ArenaState.Random)
	local level, xp, gained =
		Progression.applyXp(state.level, state.xp, amount * state.stats.xpGain)
	state.level, state.xp = level, xp
	state.pendingLevels += gained
	makeOffer(state, random)
end

function Leveling.refreshStats(state: State)
	local form = Progression.formById(state.formId)
	state.stats =
		Stats.resolve(state.owned, form.damageMultiplier, form.speedMultiplier, state.evolution)
end

-- Solo vale una de las cartas ofrecidas.
function Leveling.choose(state: State, id: string, random: ArenaState.Random): boolean
	local offer = state.offer
	local choice = offer and MutationDraft.findOffered(offer, id)
	-- Durante la metamorfosis las cartas todavía no se mostraron.
	if state.metamorphosis > 0 or state.outcome then
		return false
	end
	if not choice then
		return false
	end
	state.owned[choice.id] = choice.nextLevel
	state.offer = nil
	state.pendingLevels -= 1
	Leveling.refreshStats(state)
	makeOffer(state, random)
	return true
end

return Leveling
