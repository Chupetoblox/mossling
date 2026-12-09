--!strict
-- El jefe: acercarse, marcar, saltar, marearse y recibir la embestida.

local Boss = require("../config/Boss")
local Run = require("../config/Run")
local Species = require("../config/Species")
local ArenaState = require("./ArenaState")
local Health = require("./Health")
local Progression = require("./Progression")

type State = ArenaState.State
type Events = ArenaState.Events
type Entity = ArenaState.Entity
type Fight = ArenaState.Boss

local BossFight = {}

-- Cada golpe recibido lo vuelve más rápido.
local function scaled(range: { number }, hits: number): number
	local progress = hits / math.max(Boss.hits - 1, 1)
	return range[1] + (range[2] - range[1]) * progress
end

local function distanceTo(state: State, x: number, z: number): number
	local dx, dz = state.x - x, state.z - z
	return math.sqrt(dx * dx + dz * dz)
end

local function enter(events: Events, boss: Entity, mode: ArenaState.Mode, seconds: number)
	boss.mode, boss.timer = mode, seconds
	events.bossChanged = true
end

-- Marca en el piso dónde está el jugador ahora: ahí va a caer.
local function aim(state: State, events: Events, boss: Entity, fight: Fight)
	local windup = scaled(Boss.windupSeconds, fight.hits)
	boss.targetX, boss.targetZ = state.x, state.z
	enter(events, boss, "windup", windup)
	table.insert(events.telegraphs, {
		x = state.x,
		z = state.z,
		radius = Boss.landingRadius,
		seconds = windup + Boss.leapSeconds,
	})
end

local function approach(state: State, events: Events, boss: Entity, fight: Fight, dt: number)
	local species = ArenaState.speciesOf(boss)
	boss.heading = math.atan2(state.z - boss.z, state.x - boss.x)
	local distance = distanceTo(state, boss.x, boss.z)
	if distance > species.radius then
		boss.x += math.cos(boss.heading) * species.speed * dt
		boss.z += math.sin(boss.heading) * species.speed * dt
	end
	if boss.timer <= 0 or distance <= Boss.leapRange and boss.timer <= Boss.chaseSeconds / 2 then
		aim(state, events, boss, fight)
	end
end

local function land(state: State, events: Events, boss: Entity, fight: Fight)
	boss.x, boss.z = boss.targetX, boss.targetZ
	if distanceTo(state, boss.x, boss.z) <= Boss.landingRadius then
		Health.hurt(state, events, Boss.landingDamage)
	end
	fight.leapsLeft -= 1
	if fight.leapsLeft > 0 then
		aim(state, events, boss, fight)
	else
		enter(events, boss, "stunned", scaled(Boss.stunSeconds, fight.hits))
	end
end

-- Recorre en el aire lo que le falta hasta la marca.
local function fly(state: State, events: Events, boss: Entity, fight: Fight, dt: number)
	if boss.timer <= 0 then
		land(state, events, boss, fight)
		return
	end
	local share = math.min(dt / (boss.timer + dt), 1)
	boss.x += (boss.targetX - boss.x) * share
	boss.z += (boss.targetZ - boss.z) * share
end

local function recover(events: Events, boss: Entity, fight: Fight)
	fight.leapsLeft = 1 + fight.hits // Boss.hitsPerExtraLeap
	enter(events, boss, "move", Boss.chaseSeconds)
end

local function summon(state: State, events: Events, boss: Entity, fight: Fight, dt: number)
	local call = Boss.summon
	fight.summonTimer += dt
	if fight.summonTimer < call.everySeconds then
		return
	end
	fight.summonTimer = 0
	local radius = ArenaState.speciesOf(boss).radius
	for index = 1, call.count do
		local angle = index / call.count * math.pi * 2
		local x = boss.x + math.cos(angle) * radius
		local z = boss.z + math.sin(angle) * radius
		ArenaState.add(state, events, Species.byId[call.speciesId].netId, x, z)
	end
end

local function defeat(state: State, events: Events, boss: Entity)
	ArenaState.remove(state, events, boss)
	state.boss = nil
	local reward = ArenaState.speciesOf(boss).reward
	state.size += reward
	events.gained += reward
	state.outcome, events.finished = "victory", "victory"
end

-- Una embestida sobre el jefe mareado le saca un golpe.
function BossFight.strike(state: State, events: Events)
	local fight = state.boss
	local boss = fight and state.entities[fight.id]
	if not fight or not boss or boss.mode ~= "stunned" or state.dashTime <= 0 then
		return
	end
	local reach = ArenaState.speciesOf(boss).radius
		+ Run.hitRadius * Progression.visualScale(state.size)
		+ Boss.hitReach
	if distanceTo(state, boss.x, boss.z) > reach then
		return
	end
	fight.hits += 1
	state.dashTime = 0
	events.bossChanged = true
	if fight.hits >= Boss.hits then
		defeat(state, events, boss)
	else
		enter(events, boss, "recoil", Boss.recoilSeconds)
	end
end

function BossFight.step(state: State, events: Events, boss: Entity, dt: number)
	local fight = state.boss :: Fight
	boss.timer -= dt
	if boss.mode == "move" then
		approach(state, events, boss, fight, dt)
	elseif boss.mode == "windup" then
		if boss.timer <= 0 then
			enter(events, boss, "leap", Boss.leapSeconds)
		end
	elseif boss.mode == "leap" then
		fly(state, events, boss, fight, dt)
	elseif boss.timer <= 0 then
		recover(events, boss, fight)
	end
	summon(state, events, boss, fight, dt)
end

return BossFight
