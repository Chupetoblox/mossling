--!strict
-- Simulación autoritativa de una arena. Pura: recibe posición y azar, devuelve eventos.
-- Las coordenadas son relativas al centro de la arena (plano x/z).

local Biomes = require("../config/Biomes")
local Run = require("../config/Run")
local Store = require("../config/Store")
local Species = require("../config/Species")
local ArenaState = require("./ArenaState")
local Behaviours = require("./Behaviours")
local BossFight = require("./BossFight")
local Director = require("./Director")
local Feeding = require("./Feeding")
local Health = require("./Health")
local Metamorphosis = require("./Metamorphosis")

type State = ArenaState.State
type Events = ArenaState.Events
type Random = ArenaState.Random

export type Input = {
	x: number,
	z: number,
}

local ArenaSim = {}

function ArenaSim.new(
	biome: Biomes.Biome,
	evolution: { [string]: number },
	random: Random
): (State, Events)
	local state = ArenaState.new(evolution)
	local events = ArenaState.newEvents()
	for _, distance in Run.starterFoodDistances do
		ArenaState.add(state, events, Species.byId.pollen.netId, 0, -distance)
	end
	Director.populate(state, events, biome, random)
	return state, events
end

-- Con cartas, metamorfosis, el bicho caído o la run terminada, la arena queda quieta.
function ArenaSim.isFrozen(state: State): boolean
	local waiting = state.offer ~= nil or state.metamorphosis > 0 or state.downed
	return waiting or state.outcome ~= nil
end

-- Se levanta con la vida llena, a salvo un momento y sin enemigos encima.
function ArenaSim.revive(state: State): (boolean, Events)
	local events = ArenaState.newEvents()
	if not state.downed then
		return false, events
	end
	state.downed = false
	state.health = state.maxHealth
	state.invulnerable = Store.offer.invulnerableSeconds
	local radius = Store.offer.clearRadius
	for _, entity in state.entities do
		local species = ArenaState.speciesOf(entity)
		local dx, dz = entity.x - state.x, entity.z - state.z
		local near = dx * dx + dz * dz <= radius * radius
		if near and species.contactDamage > 0 and species.behaviour ~= "boss" then
			ArenaState.remove(state, events, entity)
		end
	end
	return true, events
end

-- No quiso (o no llegó a) revivir: la run termina.
function ArenaSim.giveUp(state: State): boolean
	if not state.downed then
		return false
	end
	state.downed = false
	state.outcome = "defeat"
	return true
end

-- El cliente pide embestir; el server decide si ya puede y da un instante a salvo.
function ArenaSim.dash(state: State): boolean
	-- Tolerancia por la diferencia de reloj entre cliente y server.
	if ArenaSim.isFrozen(state) or state.dashCooldown > 0.15 then
		return false
	end
	state.dashCooldown = state.stats.dashCooldown
	state.dashTime = Run.dash.seconds + Run.dash.graceSeconds
	state.invulnerable = math.max(state.invulnerable, Run.dash.safeSeconds)
	return true
end

local function tickDash(state: State, dt: number)
	state.dashCooldown = math.max(state.dashCooldown - dt, 0)
	state.dashTime = math.max(state.dashTime - dt, 0)
	-- Distancia extra que puede dar un impulso; se recarga al ritmo de su cooldown.
	local full = Run.dash.speed * Run.dash.seconds
	state.dashSlack = math.min(state.dashSlack + full * dt / state.stats.dashCooldown, full)
end

-- El jugador "validado" avanza hacia donde dice estar, nunca más rápido de lo posible.
local function trackPlayer(state: State, input: Input, dt: number)
	local dx, dz = input.x - state.x, input.z - state.z
	local distance = math.sqrt(dx * dx + dz * dz)
	local reach = Feeding.walkSpeed(state) * Run.speedTolerance * dt
	local extra = math.clamp(distance - reach, 0, state.dashSlack)
	state.dashSlack -= extra
	reach += extra
	local ratio = if distance > reach then reach / distance else 1
	state.x += dx * ratio
	state.z += dz * ratio
end

function ArenaSim.step(
	state: State,
	biome: Biomes.Biome,
	input: Input,
	dt: number,
	random: Random
): Events
	local events = ArenaState.newEvents()
	if state.metamorphosis > 0 then
		Metamorphosis.tick(state, events, dt, random)
		return events
	end
	if ArenaSim.isFrozen(state) then
		return events
	end
	state.elapsed += dt
	tickDash(state, dt)
	trackPlayer(state, input, dt)
	Director.step(state, events, biome, dt, random)
	Behaviours.step(state, events, biome.arenaRadius * 0.95, dt, random)
	Health.tick(state, dt)
	BossFight.strike(state, events)
	Health.contact(state, events)
	if not state.outcome and not state.downed then
		Feeding.step(state, events, dt)
		Metamorphosis.begin(state, events)
	end
	return events
end

return ArenaSim
