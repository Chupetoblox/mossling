--!strict
-- Esquema de datos persistentes, versionado y migrable.

export type TerrariumEntry = {
	formId: string,
	size: number,
	dominantMutation: string?,
	createdAt: number,
}

export type ProfileData = {
	version: number,
	dna: number,
	-- Nivel comprado de cada nodo del árbol permanente.
	evolution: { [string]: number },
	terrarium: { TerrariumEntry },
	-- Marca de tiempo (os.time) usada para la ganancia offline.
	lastSeenAt: number,
	-- Revivir comprados y todavía sin usar.
	reviveTokens: number,
	-- PurchaseId de las compras ya entregadas.
	receipts: { string },
	-- Tiene un aspecto comprado pero prefiere no usarlo.
	skinHidden: boolean,
}

-- Un paso lleva los datos de la versión N a la N+1. Nunca editar uno ya publicado.
export type MigrationStep = (data: { [string]: any }) -> ()

local ProfileSchema = {}

ProfileSchema.currentVersion = 2

-- Índice = versión de origen + 1 (el primero migra de 0 a 1).
ProfileSchema.steps = {
	function(data)
		data.dna = data.dna or 0
		data.evolution = data.evolution or {}
		data.terrarium = data.terrarium or {}
		data.lastSeenAt = data.lastSeenAt or 0
	end,
	function(data)
		data.reviveTokens = data.reviveTokens or 0
		data.receipts = data.receipts or {}
		data.skinHidden = data.skinHidden or false
	end,
} :: { MigrationStep }

function ProfileSchema.default(): ProfileData
	return {
		version = ProfileSchema.currentVersion,
		dna = 0,
		evolution = {},
		terrarium = {},
		lastSeenAt = 0,
		reviveTokens = 0,
		receipts = {},
		skinHidden = false,
	}
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value do
		copy[key] = deepCopy(child)
	end
	return copy
end

--[[
	Devuelve una copia migrada. Si no se puede migrar devuelve nil y el motivo:
	los datos originales quedan intactos y no deben sobrescribirse.
]]
function ProfileSchema.migrate(
	raw: unknown,
	steps: { MigrationStep }?,
	targetVersion: number?
): ({ [string]: any }?, string?)
	if type(raw) ~= "table" then
		return nil, "profile data is not a table"
	end
	local migrationSteps = steps or ProfileSchema.steps
	local target = targetVersion or ProfileSchema.currentVersion
	local data = deepCopy(raw)
	local version = data.version or 0
	if type(version) ~= "number" or version % 1 ~= 0 or version < 0 then
		return nil, "invalid schema version"
	end
	if version > target then
		return nil, "profile was saved by a newer version of the game"
	end
	for from = version, target - 1 do
		local step = migrationSteps[from + 1]
		if not step then
			return nil, `missing migration from version {from}`
		end
		local ok, message = pcall(step :: any, data)
		if not ok then
			return nil, `migration from version {from} failed: {message}`
		end
		data.version = from + 1
	end
	return data, nil
end

local function nonNegative(value: unknown): number
	if type(value) ~= "number" or value ~= value or value == math.huge or value < 0 then
		return 0
	end
	return value
end

local function sanitizeEvolution(value: unknown): { [string]: number }
	local result: { [string]: number } = {}
	if type(value) == "table" then
		for key, level in value :: { [unknown]: unknown } do
			if type(key) == "string" then
				result[key] = math.floor(nonNegative(level))
			end
		end
	end
	return result
end

local function sanitizeTerrarium(value: unknown): { TerrariumEntry }
	local result: { TerrariumEntry } = {}
	if type(value) ~= "table" then
		return result
	end
	for _, item in value :: { [unknown]: unknown } do
		local entry = item :: any
		if type(entry) == "table" and type(entry.formId) == "string" then
			local mutation = entry.dominantMutation
			table.insert(result, {
				formId = entry.formId,
				size = nonNegative(entry.size),
				dominantMutation = if type(mutation) == "string" then mutation else nil,
				createdAt = nonNegative(entry.createdAt),
			})
		end
	end
	return result
end

local function sanitizeReceipts(value: unknown): { string }
	local result: { string } = {}
	if type(value) == "table" then
		for _, item in value :: { unknown } do
			if type(item) == "string" then
				table.insert(result, item)
			end
		end
	end
	return result
end

-- Migra y normaliza los valores antes de usarlos en el juego.
function ProfileSchema.load(raw: unknown): (ProfileData?, string?)
	local data, problem = ProfileSchema.migrate(raw)
	if not data then
		return nil, problem
	end
	data.dna = nonNegative(data.dna)
	data.reviveTokens = math.floor(nonNegative(data.reviveTokens))
	data.receipts = sanitizeReceipts(data.receipts)
	data.skinHidden = data.skinHidden == true
	data.evolution = sanitizeEvolution(data.evolution)
	data.terrarium = sanitizeTerrarium(data.terrarium)
	data.lastSeenAt = nonNegative(data.lastSeenAt)
	return (data :: any) :: ProfileData, nil
end

return ProfileSchema
