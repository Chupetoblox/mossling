--!strict
-- Modelo visual de elipsoides que se mueve y escala como una sola pieza.

local Props = require(script.Parent.Parent.world.Props)

export type Piece = {
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material?,
	transparency: number?,
	-- Piezas que se pueden ocultar juntas (las patas del jefe).
	group: number?,
}

export type Rig = {
	model: Model,
	parts: { BasePart },
	pieces: { Piece },
	scale: number,
}

local Rig = {}

function Rig.build(name: string, pieces: { Piece }): Rig
	local model = Instance.new("Model")
	model.Name = name
	local parts: { BasePart } = {}
	for index, piece in pieces do
		local part = Props.ellipsoid(model, piece.size, piece.offset, piece.color)
		part.Material = piece.material or Enum.Material.SmoothPlastic
		part.Transparency = piece.transparency or 0
		-- Solo las piezas grandes dan sombra: cada sombra que se mueve se recalcula.
		part.CastShadow = piece.size.Magnitude > 2.4
		parts[index] = part
	end
	return { model = model, parts = parts, pieces = pieces, scale = 1 }
end

function Rig.setScale(rig: Rig, scale: number)
	if math.abs(scale - rig.scale) < 0.001 then
		return
	end
	rig.scale = scale
	for index, part in rig.parts do
		part.Size = rig.pieces[index].size * scale
	end
end

-- Mezcla los colores con otro tono; 0 los devuelve a los originales.
function Rig.tint(rig: Rig, color: Color3, amount: number)
	for index, part in rig.parts do
		part.Color = rig.pieces[index].color:Lerp(color, amount)
	end
end

-- Oculta los grupos hasta el número dado y muestra los demás.
function Rig.hideGroups(rig: Rig, upTo: number)
	for index, part in rig.parts do
		local piece = rig.pieces[index]
		if piece.group then
			part.Transparency = if piece.group <= upTo then 1 else piece.transparency or 0
		end
	end
end

-- Medio tamaño de una pieza sobre los ejes del modelo, contando su giro.
local function halfExtent(piece: Piece): Vector3
	local half = piece.size / 2
	local offset = piece.offset
	return offset.RightVector:Abs() * half.X
		+ offset.UpVector:Abs() * half.Y
		+ offset.LookVector:Abs() * half.Z
end

-- Centro y tamaño de la caja que envuelve al modelo con su escala actual.
function Rig.bounds(rig: Rig): (Vector3, Vector3)
	local low = Vector3.one * math.huge
	local high = -low
	for _, piece in rig.pieces do
		local half = halfExtent(piece)
		low = low:Min(piece.offset.Position - half)
		high = high:Max(piece.offset.Position + half)
	end
	return (low + high) / 2 * rig.scale, (high - low) * rig.scale
end

-- Agrega las posiciones al lote que se mueve una vez por cuadro.
function Rig.place(rig: Rig, root: CFrame, parts: { BasePart }, cframes: { CFrame })
	for index, part in rig.parts do
		local offset = rig.pieces[index].offset
		table.insert(parts, part)
		table.insert(cframes, root * (offset.Rotation + offset.Position * rig.scale))
	end
end

return Rig
