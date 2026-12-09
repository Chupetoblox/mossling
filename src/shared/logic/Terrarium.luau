--!strict
-- Lógica pura del terrario: quién entra, cuánto rinde y dónde está cada uno.

local Balance = require("../config/Balance")
local Mutations = require("../config/Mutations")
local TerrariumLayout = require("../config/TerrariumLayout")
local Economy = require("./Economy")
local Perks = require("./Perks")
local ProfileSchema = require("./ProfileSchema")

export type RunSummary = {
	size: number,
	formId: string,
	victory: boolean,
	owned: { [string]: number },
}

export type Reward = {
	dna: number,
	-- El bicho de la run quedó viviendo en el terrario.
	joined: boolean,
	-- Se cobró con el pase 2x DNA.
	doubled: boolean,
}

-- Lo mínimo que otro jugador necesita para dibujar un habitante.
export type Resident = {
	formId: string,
	size: number,
}

local Terrarium = {}

-- La mutación de mayor nivel; con empate, la primera del catálogo.
function Terrarium.dominantMutation(owned: { [string]: number }): string?
	local best: string? = nil
	local bestLevel = 0
	for _, mutation in Mutations.list do
		local level = owned[mutation.id] or 0
		if level > bestLevel then
			best, bestLevel = mutation.id, level
		end
	end
	return best
end

-- Los más productivos quedan primero: son los que ocupan los lugares disponibles.
local function sortByYield(entries: { ProfileSchema.TerrariumEntry })
	table.sort(entries, function(first, second)
		return Economy.entryDnaPerSecond(first) > Economy.entryDnaPerSecond(second)
	end)
end

-- Con el terrario lleno solo entra si rinde más que el peor de los que lo ocupan.
function Terrarium.admit(
	entries: { ProfileSchema.TerrariumEntry },
	entry: ProfileSchema.TerrariumEntry,
	slots: number?
): boolean
	local capacity = slots or Balance.terrarium.slots
	sortByYield(entries)
	if #entries >= capacity then
		local weakest = entries[capacity]
		if Economy.entryDnaPerSecond(entry) <= Economy.entryDnaPerSecond(weakest) then
			return false
		end
		-- Si el pase venció puede haber más de los que entran: esos no se borran.
		if #entries == capacity then
			table.remove(entries)
		end
	end
	table.insert(entries, entry)
	sortByYield(entries)
	return true
end

-- Cobra la run y ofrece al bicho final un lugar en el terrario.
function Terrarium.settleRun(
	data: ProfileSchema.ProfileData,
	run: RunSummary,
	now: number,
	perks: Perks.Perks?
): Reward
	local active = perks or Perks.none
	local earned = Economy.runReward({
		maxSize = run.size,
		formId = run.formId,
		victory = run.victory,
	})
	local dna = earned * active.dnaMultiplier
	data.dna += dna
	local joined = Terrarium.admit(data.terrarium, {
		formId = run.formId,
		size = run.size,
		dominantMutation = Terrarium.dominantMutation(run.owned),
		createdAt = now,
	}, active.terrariumSlots)
	return { dna = dna, joined = joined, doubled = active.dnaMultiplier > 1 }
end

function Terrarium.accrue(data: ProfileSchema.ProfileData, seconds: number, perks: Perks.Perks?)
	data.dna += Economy.terrariumDnaPerSecond(data, perks) * seconds
end

-- Se llama una vez al cargar: marca el momento para no cobrar dos veces.
function Terrarium.collectOffline(
	data: ProfileSchema.ProfileData,
	now: number,
	perks: Perks.Perks?
): number
	local rate = Economy.terrariumDnaPerSecond(data, perks)
	local earned = Economy.offlineEarnings(rate, data.lastSeenAt, now)
	data.dna += earned
	data.lastSeenAt = now
	return earned
end

-- Texto compacto para replicar como atributo del jugador.
function Terrarium.encode(entries: { ProfileSchema.TerrariumEntry }, slots: number?): string
	local capacity = slots or Balance.terrarium.slots
	local parts = {}
	for index, entry in entries do
		if index > capacity then
			break
		end
		table.insert(parts, `{entry.formId}:{math.floor(entry.size)}`)
	end
	return table.concat(parts, ";")
end

function Terrarium.decode(text: string): { Resident }
	local residents: { Resident } = {}
	for formId, size in string.gmatch(text, "(%a+):(%d+)") do
		table.insert(residents, { formId = formId, size = tonumber(size) or 0 })
	end
	return residents
end

-- Lugares libres de un anillo a cada lado del portal.
local function slotsPerSide(radius: number): number
	local step = TerrariumLayout.spacing / radius
	local usable = math.pi - TerrariumLayout.portalGap - step / 2
	return math.floor(usable / step) + 1
end

--[[
	Posición (x, z) del terrario número index, relativa al centro del hub.
	Se reparten en anillos, alternando lados y dejando libre el frente del portal (-Z).
]]
function Terrarium.plotPosition(index: number): (number, number)
	local layout = TerrariumLayout
	local radius = layout.firstRadius
	local remaining = index - 1
	while remaining >= slotsPerSide(radius) * 2 do
		remaining -= slotsPerSide(radius) * 2
		radius += layout.spacing
	end
	local side = if remaining % 2 == 0 then 1 else -1
	local angle = layout.portalGap + (remaining // 2) * layout.spacing / radius
	return side * math.sin(angle) * radius, -math.cos(angle) * radius
end

return Terrarium
