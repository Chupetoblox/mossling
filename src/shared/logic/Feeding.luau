--!strict
-- Comer: alcance, combo, imán y el trago de la luciérnaga.

local Run = require("../config/Run")
local Species = require("../config/Species")
local ArenaState = require("./ArenaState")
local Health = require("./Health")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events
type Entity = ArenaState.Entity

local Feeding = {}

function Feeding.canEat(state: State, species: Species.Species): boolean
	return species.tier <= Progression.tier(state.formId)
end

function Feeding.multiplier(state: State): number
	local combo = Run.combo
	return math.min(1 + state.combo // combo.bitesPerStep, combo.maxMultiplier)
end

-- Velocidad real: la de la build más el impulso del combo.
function Feeding.walkSpeed(state: State): number
	local boost = (Feeding.multiplier(state) - 1) * Run.combo.speedPerStep
	return state.stats.walkSpeed * (1 + boost)
end

local function reach(state: State): number
	local scale = Progression.bodyScale(state.size, state.formId)
	return Run.eatRadius * scale * state.stats.reachMultiplier
end

-- El Size es entero: las fracciones se acumulan para el próximo bocado.
local function grow(state: State, events: Events, amount: number)
	state.sizeCarry += amount
	local whole = math.floor(state.sizeCarry)
	state.sizeCarry -= whole
	state.size += whole
	events.gained += whole
end

local function consume(state: State, events: Events, entity: Entity)
	local before = Feeding.multiplier(state)
	ArenaState.remove(state, events, entity)
	state.combo += 1
	state.comboTime = state.stats.comboWindow
	events.comboChanged = events.comboChanged or Feeding.multiplier(state) ~= before
	local reward = ArenaState.speciesOf(entity).reward
	if entity.shiny then
		reward *= Run.shiny.rewardMultiplier
	end
	grow(state, events, reward * Feeding.multiplier(state) * state.stats.sizeGain)
	Health.heal(state, Run.healPerBite)
end

-- Come todo lo comestible cuyo borde esté dentro del radio.
local function gulp(state: State, events: Events, radius: number): number
	local eaten = 0
	for _, entity in state.entities do
		local species = ArenaState.speciesOf(entity)
		if Feeding.canEat(state, species) then
			local dx, dz = entity.x - state.x, entity.z - state.z
			local touch = radius + species.radius
			if dx * dx + dz * dz <= touch * touch then
				consume(state, events, entity)
				eaten += 1
			end
		end
	end
	return eaten
end

local function attract(state: State, entity: Entity, dt: number)
	local dx, dz = state.x - entity.x, state.z - entity.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > state.stats.magnetRadius or distance < 0.01 then
		return
	end
	local step = math.min(Run.magnetPullSpeed * dt, distance) / distance
	entity.x += dx * step
	entity.z += dz * step
	entity.moved = true
end

-- Solo lo quieto se deja arrastrar; los bichos escapan por su cuenta.
local function magnet(state: State, dt: number)
	for _, entity in state.entities do
		local species = ArenaState.speciesOf(entity)
		if species.behaviour == "still" and Feeding.canEat(state, species) then
			attract(state, entity, dt)
		end
	end
end

local function pulse(state: State, events: Events, dt: number)
	state.pulseCooldown = math.max(state.pulseCooldown - dt, 0)
	if state.stats.pulseRadius <= 0 or state.pulseCooldown > 0 then
		return
	end
	if gulp(state, events, state.stats.pulseRadius) > 0 then
		state.pulseCooldown = state.stats.pulseCooldown
		events.pulsed = true
	end
end

local function fadeCombo(state: State, events: Events, dt: number)
	state.comboTime = math.max(state.comboTime - dt, 0)
	if state.comboTime == 0 and state.combo > 0 then
		events.comboChanged = events.comboChanged or Feeding.multiplier(state) > 1
		state.combo = 0
	end
end

function Feeding.step(state: State, events: Events, dt: number)
	fadeCombo(state, events, dt)
	magnet(state, dt)
	gulp(state, events, reach(state))
	pulse(state, events, dt)
end

return Feeding
