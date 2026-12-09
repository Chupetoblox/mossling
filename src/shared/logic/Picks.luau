--!strict
-- La elección 1-de-3: una por cada transformación.

local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local MutationDraft = require("./MutationDraft")
local Progression = require("./Progression")
local Stats = require("./Stats")

type State = ArenaState.State

local Picks = {}

local function makeOffer(state: State, random: ArenaState.Random)
	if state.offer or state.pendingPicks <= 0 then
		return
	end
	local choices = MutationDraft.draft(state.owned, Run.mutationChoices, random)
	if #choices == 0 then
		state.pendingPicks = 0
		return
	end
	state.offer = choices
	state.offerSerial += 1
end

function Picks.grant(state: State, random: ArenaState.Random)
	state.pendingPicks += 1
	makeOffer(state, random)
end

function Picks.refreshStats(state: State)
	local form = Progression.formById(state.formId)
	state.stats = Stats.resolve(state.owned, form.speedMultiplier, state.evolution)
end

-- Solo vale una de las cartas ofrecidas.
function Picks.choose(state: State, id: string, random: ArenaState.Random): boolean
	local offer = state.offer
	local choice = offer and MutationDraft.findOffered(offer, id)
	if not choice or state.metamorphosis > 0 or state.outcome then
		return false
	end
	state.owned[choice.id] = choice.nextLevel
	state.offer = nil
	state.pendingPicks -= 1
	Picks.refreshStats(state)
	makeOffer(state, random)
	return true
end

return Picks
