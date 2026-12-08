--!strict
-- Utilidades compartidas por los specs de la arena.
local Biomes = require("../src/shared/config/Biomes")
local Enemies = require("../src/shared/config/Enemies")
local Run = require("../src/shared/config/Run")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")

local arena = {}

arena.biome = Biomes.byId[Run.biomeId]

function arena.random(): () -> number
	local state = 7
	return function()
		state = (state * 48271) % 2147483647
		return state / 2147483647
	end
end

function arena.empty(): ArenaState.State
	local state = ArenaSim.new(arena.biome, {}, arena.random())
	state.entities = {}
	state.foodCount = 0
	return state
end

-- Coloca un pulgón quieto en la posición dada.
function arena.aphid(state: ArenaState.State, x: number, z: number): ArenaState.Entity
	local entity = ArenaState.add(state, ArenaState.newEvents(), Enemies.byId.aphid.netId, x, z)
	entity.turnIn = 1000
	entity.health = 1000
	return entity
end

function arena.step(state: ArenaState.State, dt: number): ArenaState.Events
	return ArenaSim.step(state, arena.biome, { x = 0, z = 0 }, dt, arena.random())
end

return arena
