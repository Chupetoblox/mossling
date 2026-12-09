--!strict
-- Lógica pura de escala visual y formas.

local Balance = require("../config/Balance")
local Forms = require("../config/Forms")

local Progression = {}

function Progression.visualScale(size: number): number
	local curve = Balance.visualScale
	local clamped = math.max(size, 0)
	local progress = clamped / (clamped + curve.halfSize)
	return curve.minScale + (curve.maxScale - curve.minScale) * progress
end

function Progression.formById(id: Forms.FormId): Forms.Form
	for _, form in Forms.ordered do
		if form.id == id then
			return form
		end
	end
	return Forms.ordered[1]
end

-- Posición de la forma en la escalera: define qué puede comer.
function Progression.tier(id: Forms.FormId): number
	for index, form in Forms.ordered do
		if form.id == id then
			return index
		end
	end
	return 1
end

-- Escala total del bicho: crece con el Size y salta con cada transformación.
function Progression.bodyScale(size: number, formId: Forms.FormId): number
	return Progression.visualScale(size) * Progression.formById(formId).bodyScale
end

-- La próxima forma a conseguir; con todas conseguidas, la última.
function Progression.formGoal(size: number): Forms.Form
	for _, form in Forms.ordered do
		if form.requiredSize > size then
			return form
		end
	end
	return Forms.ordered[#Forms.ordered]
end

function Progression.formForSize(size: number): Forms.Form
	local result = Forms.ordered[1]
	for _, form in Forms.ordered do
		if size >= form.requiredSize then
			result = form
		end
	end
	return result
end

return Progression
