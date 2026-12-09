--!strict
-- Primitivas de escenografía: todo anclado y sin colisión salvo que se pida.

local Props = {}

local function basePart(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Parent = parent
	return part
end

-- Elipsoide: la base redondeada de pétalos, hojas, hongos y piedras.
function Props.ellipsoid(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = basePart(parent, size, cframe, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

-- Cilindro entre dos puntos (tallos).
function Props.rod(parent: Instance, from: Vector3, to: Vector3, width: number, color: Color3): Part
	local length = (to - from).Magnitude
	local cframe = CFrame.lookAt(from:Lerp(to, 0.5), to) * CFrame.Angles(0, math.rad(90), 0)
	local part = basePart(parent, Vector3.new(length + width * 0.4, width, width), cframe, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- Lámina recta (tramo bajo de las briznas).
function Props.slab(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = basePart(parent, size, cframe, color)
	part.CastShadow = false
	return part
end

-- Brizna: cuña fina que termina en punta.
function Props.blade(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Anchored = true
	wedge.CanCollide = false
	wedge.CanTouch = false
	wedge.CanQuery = false
	wedge.CastShadow = false
	wedge.Material = Enum.Material.SmoothPlastic
	wedge.Size = size
	wedge.CFrame = cframe
	wedge.Color = color
	wedge.Parent = parent
	return wedge
end

return Props
