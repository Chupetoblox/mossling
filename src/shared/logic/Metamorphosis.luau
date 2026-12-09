--!strict
-- Cambio de forma al alcanzar el umbral de Size.

local Forms = require("../config/Forms")
local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local Economy = require("./Economy")
local Picks = require("./Picks")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events

local Metamorphosis = {}

function Metamorphosis.begin(state: State, events: Events)
	local target: Forms.FormId = Progression.formForSize(state.size).id
	if target ~= state.formId then
		events.evolvedFrom = state.formId
		state.formId = target
		state.metamorphosis = Run.metamorphosisSeconds
		events.evolving = target
	end
end

-- Al terminar se aplican las mejoras de la forma y se ofrecen las cartas.
function Metamorphosis.tick(state: State, events: Events, dt: number, random: ArenaState.Random)
	state.metamorphosis = math.max(state.metamorphosis - dt, 0)
	if state.metamorphosis > 0 then
		return
	end
	Picks.refreshStats(state)
	-- Renacer cura del todo.
	local form = Progression.formById(state.formId)
	state.maxHealth = Run.baseHealth
		* Economy.statMultiplier(state.evolution, "maxHealth")
		* form.healthMultiplier
	state.health = state.maxHealth
	events.evolved = true
	Picks.grant(state, random)
end

return Metamorphosis
