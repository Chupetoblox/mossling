--!strict
-- Vida del bicho: golpes por contacto, escudo del caparazón y curación.

local Run = require("../config/Run")
local ArenaState = require("./ArenaState")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events

-- El jefe en el aire, mareado o recién golpeado no lastima al tocarlo.
local HARMLESS: { [string]: boolean } = { leap = true, stunned = true, recoil = true }

local Health = {}

function Health.heal(state: State, amount: number)
	state.health = math.min(state.health + amount, state.maxHealth)
end

-- El escudo absorbe primero; después de un golpe hay un respiro.
function Health.hurt(state: State, events: Events, amount: number)
	if amount <= 0 or state.invulnerable > 0 or state.outcome or state.downed then
		return
	end
	state.invulnerable = Run.hurtCooldownSeconds
	state.shieldDelay = state.stats.shieldRecharge
	local absorbed = math.min(state.shield, amount)
	state.shield -= absorbed
	state.health = math.max(state.health - (amount - absorbed), 0)
	events.hurt += amount
	if state.health > 0 then
		return
	end
	if state.canRevive then
		state.canRevive, state.downed, events.downed = false, true, true
	else
		state.outcome, events.finished = "defeat", "defeat"
	end
end

-- Lastima lo que tiene daño y todavía no se puede comer.
function Health.contact(state: State, events: Events)
	local reach = Run.hitRadius * Progression.visualScale(state.size)
	local tier = Progression.tier(state.formId)
	for _, entity in state.entities do
		local species = ArenaState.speciesOf(entity)
		if species.contactDamage > 0 and species.tier > tier and not HARMLESS[entity.mode] then
			local dx, dz = entity.x - state.x, entity.z - state.z
			local touch = reach + species.radius
			if dx * dx + dz * dz <= touch * touch then
				Health.hurt(state, events, species.contactDamage)
			end
		end
	end
end

function Health.tick(state: State, dt: number)
	state.invulnerable = math.max(state.invulnerable - dt, 0)
	state.shieldDelay = math.max(state.shieldDelay - dt, 0)
	if state.shieldDelay == 0 then
		state.shield = state.stats.shield
	end
end

return Health
