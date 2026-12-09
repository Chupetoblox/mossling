--!strict
-- Utilidades compartidas por los specs de la arena.
local Biomes = require("../src/shared/config/Biomes")
local Run = require("../src/shared/config/Run")
local Species = require("../src/shared/config/Species")
local ArenaSim = require("../src/shared/logic/ArenaSim")
local ArenaState = require("../src/shared/logic/ArenaState")

local arena = {}

arena.biome = Biomes.byId[Run.biomeId]
arena.step_seconds = 1 / Run.simulationRate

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
	state.counts = {}
	return state
end

-- Pone una entidad quieta en la posición dada.
function arena.place(state: ArenaState.State, id: string, x: number, z: number): ArenaState.Entity
	local kind = Species.byId[id].netId
	local entity = ArenaState.add(state, ArenaState.newEvents(), kind, x, z)
	entity.turnIn = 1000
	return entity
end

function arena.step(state: ArenaState.State, dt: number): ArenaState.Events
	return ArenaSim.step(state, arena.biome, { x = state.x, z = state.z }, dt, arena.random())
end

return arena
