--!strict
-- Descarga las mallas una vez y entrega copias. Si alguna falla, se usan elipsoides.

local AssetService = game:GetService("AssetService")

local MeshAssets = require(script.Parent.MeshAssets)

-- Pasado este tiempo el juego arranca con lo que haya llegado.
local TIMEOUT_SECONDS = 12

local MeshLibrary = {}

local templates: { [number]: MeshPart } = {}

local function createTemplate(spec: MeshAssets.Part): MeshPart
	local part = AssetService:CreateMeshPartAsync(
		Content.fromUri(`rbxassetid://{spec.mesh}`),
		{ CollisionFidelity = Enum.CollisionFidelity.Box }
	)
	part.TextureID = `rbxassetid://{spec.texture}`
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function pendingParts(): { [number]: MeshAssets.Part }
	local pending = {}
	for _, model in MeshAssets do
		for _, spec in model.parts do
			pending[spec.mesh] = spec
		end
	end
	return pending
end

function MeshLibrary.preload()
	local waiting = 0
	for mesh, spec in pendingParts() do
		waiting += 1
		task.spawn(function()
			local ok, result = pcall(createTemplate, spec)
			if ok then
				templates[mesh] = result
			else
				warn(`[Meshes] could not load {mesh}: {result}`)
			end
			waiting -= 1
		end)
	end
	local deadline = os.clock() + TIMEOUT_SECONDS
	while waiting > 0 and os.clock() < deadline do
		task.wait()
	end
end

-- El modelo solo se usa si llegaron todas sus partes.
function MeshLibrary.find(id: string): MeshAssets.MeshModel?
	local model = MeshAssets[id]
	if not model then
		return nil
	end
	for _, spec in model.parts do
		if not templates[spec.mesh] then
			return nil
		end
	end
	return model
end

function MeshLibrary.clone(mesh: number): MeshPart
	return templates[mesh]:Clone()
end

-- Decorado de una sola malla apoyado en `base`, con ancho y alto estirados por separado.
function MeshLibrary.prop(
	parent: Instance,
	id: string,
	base: CFrame,
	wide: number,
	tall: number
): MeshPart?
	local model = MeshLibrary.find(id)
	if not model then
		return nil
	end
	local spec = model.parts[1]
	local turn = model.turn or CFrame.identity
	-- En las mallas acostadas el alto del mundo es la profundidad local.
	local stretch = if model.turn
		then Vector3.new(wide, wide, tall)
		else Vector3.new(wide, tall, wide)
	local part = MeshLibrary.clone(spec.mesh)
	part.Size = spec.size * stretch
	part.CFrame = base * CFrame.new(0, model.height * tall / 2, 0) * turn
	part.Parent = parent
	return part
end

return MeshLibrary
