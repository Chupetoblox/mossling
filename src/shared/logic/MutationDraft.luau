--!strict
-- Sorteo 1-de-3 de mutaciones: ponderado, sin repetidos y sin las que están al máximo.

local Mutations = require("../config/Mutations")

export type Choice = {
	id: string,
	nextLevel: number,
}

-- Devuelve un número en [0, 1); se inyecta para poder testear.
export type Random = () -> number

local MutationDraft = {}

local function eligible(owned: { [string]: number }): { Mutations.Mutation }
	local pool = {}
	for _, mutation in Mutations.list do
		if mutation.enabled and (owned[mutation.id] or 0) < Mutations.maxLevel then
			table.insert(pool, mutation)
		end
	end
	return pool
end

local function pickIndex(pool: { Mutations.Mutation }, random: Random): number
	local totalWeight = 0
	for _, mutation in pool do
		totalWeight += mutation.weight
	end
	local roll = random() * totalWeight
	for index, mutation in pool do
		roll -= mutation.weight
		if roll < 0 then
			return index
		end
	end
	return #pool
end

function MutationDraft.draft(owned: { [string]: number }, count: number, random: Random): { Choice }
	local pool = eligible(owned)
	local choices: { Choice } = {}
	while #choices < count and #pool > 0 do
		local mutation = table.remove(pool, pickIndex(pool, random)) :: Mutations.Mutation
		table.insert(choices, { id = mutation.id, nextLevel = (owned[mutation.id] or 0) + 1 })
	end
	return choices
end

-- El server solo acepta una elección que estaba entre las ofrecidas.
function MutationDraft.findOffered(offered: { Choice }, id: string): Choice?
	for _, choice in offered do
		if choice.id == id then
			return choice
		end
	end
	return nil
end

return MutationDraft
