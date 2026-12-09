--!strict
-- Aspecto de los bichos. Redondos y con ojos grandes; miran hacia -Z, apoyados en y = 0.

local MeshLibrary = require(script.Parent.MeshLibrary)
local Rig = require(script.Parent.Rig)

local Models = {}

local BLACK = Color3.fromRGB(44, 32, 40)
local WHITE = Color3.fromRGB(255, 255, 255)

local function piece(size: Vector3, position: Vector3, color: Color3): Rig.Piece
	return { size = size, offset = CFrame.new(position), color = color }
end

-- Par de ojos grandes con brillo, simétricos respecto del centro.
local function addEyes(pieces: { Rig.Piece }, center: Vector3, size: number)
	for side = -1, 1, 2 do
		local eye = center + Vector3.new(side * size * 0.62, 0, 0)
		table.insert(pieces, piece(Vector3.one * size, eye, WHITE))
		local pupil = eye + Vector3.new(0, 0, -size * 0.36)
		table.insert(pieces, piece(Vector3.one * size * 0.62, pupil, BLACK))
		local glint = pupil + Vector3.new(size * 0.12, size * 0.14, -size * 0.27)
		table.insert(pieces, piece(Vector3.one * size * 0.2, glint, WHITE))
	end
end

local function addAntennae(pieces: { Rig.Piece }, base: Vector3, tip: Color3)
	for side = -1, 1, 2 do
		local root = base + Vector3.new(side * 0.35, 0, 0)
		local lean = CFrame.new(root) * CFrame.Angles(math.rad(-20), 0, math.rad(-side * 22))
		table.insert(pieces, {
			size = Vector3.new(0.16, 0.9, 0.16),
			offset = lean * CFrame.new(0, 0.4, 0),
			color = BLACK,
		})
		table.insert(pieces, {
			size = Vector3.one * 0.38,
			offset = lean * CFrame.new(0, 0.9, 0),
			color = tip,
		})
	end
end

function Models.larva(): { Rig.Piece }
	local body = Color3.fromRGB(176, 216, 98)
	local belly = Color3.fromRGB(150, 196, 82)
	local pieces = {
		piece(Vector3.new(1.9, 1.8, 1.8), Vector3.new(0, 1.05, -0.9), body),
		piece(Vector3.new(1.7, 1.55, 1.3), Vector3.new(0, 0.85, 0.25), belly),
		piece(Vector3.new(1.45, 1.3, 1.15), Vector3.new(0, 0.72, 1.1), body),
		piece(Vector3.new(1.05, 0.95, 0.95), Vector3.new(0, 0.55, 1.85), belly),
	}
	for side = -1, 1, 2 do
		local cheek = Vector3.new(side * 0.72, 0.82, -1.55)
		table.insert(
			pieces,
			piece(Vector3.new(0.34, 0.26, 0.2), cheek, Color3.fromRGB(255, 160, 160))
		)
	end
	addEyes(pieces, Vector3.new(0, 1.32, -1.55), 0.74)
	addAntennae(pieces, Vector3.new(0, 1.8, -1), Color3.fromRGB(255, 196, 80))
	return pieces
end

-- Punto y normal sobre un elipsoide, para pegar manchas al caparazón.
local function onSurface(center: Vector3, semiAxes: Vector3, direction: Vector3): CFrame
	local unit = direction.Unit
	local point = center + unit * semiAxes
	local normal = unit / semiAxes
	return CFrame.lookAt(point, point + normal)
end

local function addShell(pieces: { Rig.Piece })
	local red = Color3.fromRGB(232, 66, 58)
	local center = Vector3.new(0, 1.35, 0.4)
	local semiAxes = Vector3.new(1.45, 1.12, 1.55)
	table.insert(pieces, piece(semiAxes * 2, center, red))
	-- La línea entre los dos élitros asoma apenas por arriba.
	table.insert(pieces, piece(Vector3.new(0.12, 2.28, 3.14), center, BLACK))
	for side = -1, 1, 2 do
		for _, direction in
			{
				Vector3.new(0.55, 0.8, -0.35),
				Vector3.new(0.95, 0.35, 0.15),
				Vector3.new(0.45, 0.6, 0.7),
			}
		do
			local mirrored = Vector3.new(direction.X * side, direction.Y, direction.Z)
			table.insert(pieces, {
				size = Vector3.new(0.68, 0.68, 0.2),
				offset = onSurface(center, semiAxes, mirrored),
				color = BLACK,
			})
		end
	end
end

function Models.ladybug(): { Rig.Piece }
	local pieces = {
		piece(Vector3.new(2.5, 1.1, 2.7), Vector3.new(0, 0.85, 0.4), BLACK),
		piece(Vector3.new(1.75, 1.55, 1.35), Vector3.new(0, 1.2, -1.25), BLACK),
	}
	addShell(pieces)
	for side = -1, 1, 2 do
		for step = -1, 1 do
			local foot = Vector3.new(side * 1.2, 0.26, step * 0.85 + 0.3)
			table.insert(pieces, piece(Vector3.new(0.42, 0.52, 0.42), foot, BLACK))
		end
		local cheek = Vector3.new(side * 0.66, 0.98, -1.78)
		table.insert(
			pieces,
			piece(Vector3.new(0.32, 0.24, 0.2), cheek, Color3.fromRGB(255, 140, 150))
		)
	end
	addEyes(pieces, Vector3.new(0, 1.45, -1.78), 0.68)
	addAntennae(pieces, Vector3.new(0, 1.9, -1.35), Color3.fromRGB(232, 66, 58))
	return pieces
end

-- Segmento redondeado entre dos puntos (patas, brazos, cuernos).
local function limb(from: Vector3, to: Vector3, width: number, color: Color3): Rig.Piece
	local length = (to - from).Magnitude
	return {
		size = Vector3.new(width, width, length + width * 0.5),
		offset = CFrame.lookAt(from:Lerp(to, 0.5), to),
		color = color,
	}
end

-- Escarabajo rinoceronte: macizo, azul brillante y con un gran cuerno.
function Models.rhinoBeetle(): { Rig.Piece }
	local shell = Color3.fromRGB(86, 96, 196)
	local dark = shell:Lerp(BLACK, 0.55)
	local horn = Color3.fromRGB(255, 196, 80)
	local pieces = {
		piece(Vector3.new(3, 2.4, 3.2), Vector3.new(0, 1.75, 0.7), shell),
		piece(Vector3.new(0.14, 2.46, 3.26), Vector3.new(0, 1.75, 0.7), dark),
		piece(Vector3.new(2.6, 1.9, 1.7), Vector3.new(0, 1.65, -0.8), shell:Lerp(BLACK, 0.2)),
		piece(Vector3.new(1.9, 1.5, 1.4), Vector3.new(0, 1.3, -1.8), dark),
		piece(Vector3.new(0.9, 0.5, 0.9), Vector3.new(0.7, 2.7, 0.2), shell:Lerp(WHITE, 0.5)),
		limb(Vector3.new(0, 1.5, -2.35), Vector3.new(0, 2.7, -3.2), 0.55, horn),
		limb(Vector3.new(0, 2.7, -3.2), Vector3.new(0, 3.8, -3.05), 0.4, horn),
		limb(Vector3.new(0, 2.45, -1.1), Vector3.new(0, 3.15, -1.75), 0.38, horn),
	}
	for side = -1, 1, 2 do
		for step = -1, 1 do
			local hip = Vector3.new(side * 1, 1.2, step * 1.05 + 0.2)
			local foot = Vector3.new(side * 2, 0.2, step * 1.5 + 0.2)
			table.insert(pieces, limb(hip, foot, 0.42, dark))
		end
	end
	addEyes(pieces, Vector3.new(0, 1.5, -2.35), 0.72)
	return pieces
end

-- Mantis: alta y esbelta, con los brazos plegados y ojos enormes.
function Models.mantis(): { Rig.Piece }
	local green = Color3.fromRGB(84, 196, 128)
	local pale = green:Lerp(WHITE, 0.35)
	local dark = green:Lerp(BLACK, 0.35)
	local pieces = {
		{
			size = Vector3.new(1.8, 1.4, 3.8),
			offset = CFrame.new(0, 1.7, 1.5) * CFrame.Angles(math.rad(14), 0, 0),
			color = green,
		},
		{
			size = Vector3.new(0.9, 0.5, 3.4),
			offset = CFrame.new(0, 2.45, 1.7) * CFrame.Angles(math.rad(14), 0, 0),
			color = pale,
		},
		limb(Vector3.new(0, 1.9, 0), Vector3.new(0, 3.9, -1.2), 0.95, green),
		piece(Vector3.new(2.3, 1.5, 1.2), Vector3.new(0, 4.35, -1.35), pale),
		piece(Vector3.new(0.9, 0.8, 0.8), Vector3.new(0, 3.85, -1.6), pale),
	}
	for side = -1, 1, 2 do
		local shoulder = Vector3.new(side * 0.5, 3.2, -1)
		local elbow = Vector3.new(side * 1.05, 2.2, -1.9)
		local claw = Vector3.new(side * 0.75, 3.35, -2.5)
		table.insert(pieces, limb(shoulder, elbow, 0.4, green))
		table.insert(pieces, limb(elbow, claw, 0.52, dark))
		for step = 0, 1 do
			local hip = Vector3.new(side * 0.5, 1.6, step * 1.5 + 0.1)
			local knee = Vector3.new(side * 1.8, 2.1, step * 2.1 - 0.2)
			local foot = Vector3.new(side * 2.2, 0.15, step * 2.9 - 0.5)
			table.insert(pieces, limb(hip, knee, 0.28, dark))
			table.insert(pieces, limb(knee, foot, 0.24, dark))
		end
		table.insert(
			pieces,
			limb(Vector3.new(side * 0.4, 5, -1.4), Vector3.new(side * 1.1, 6.2, -1.9), 0.14, dark)
		)
	end
	addEyes(pieces, Vector3.new(0, 4.5, -1.85), 0.98)
	return pieces
end

-- T-Rex de respaldo, por si la malla no llega.
function Models.trex(): { Rig.Piece }
	local green = Color3.fromRGB(62, 160, 76)
	local spike = Color3.fromRGB(226, 110, 52)
	local pieces = {
		piece(Vector3.new(2.2, 2.6, 2.4), Vector3.new(0, 2, 0.4), green),
		piece(Vector3.new(2.5, 2.2, 2.7), Vector3.new(0, 4.1, -0.7), green),
		limb(Vector3.new(0, 1.7, 1.2), Vector3.new(0, 1, 3.4), 0.9, green),
	}
	for side = -1, 1, 2 do
		local hip = Vector3.new(side * 0.8, 1.5, 0.4)
		table.insert(pieces, limb(hip, Vector3.new(side * 0.9, 0.35, 0), 0.8, green))
	end
	for index = 0, 2 do
		local back = Vector3.new(0, 4.9 - index * 1.2, 0.5 + index * 0.7)
		table.insert(pieces, piece(Vector3.new(0.3, 0.9, 0.7), back, spike))
	end
	addEyes(pieces, Vector3.new(0, 4.5, -1.9), 0.8)
	return pieces
end

-- Los enemigos usan pocas piezas: puede haber más de cien a la vez.
local function addSimpleEyes(pieces: { Rig.Piece }, center: Vector3, size: number)
	for side = -1, 1, 2 do
		local eye = center + Vector3.new(side * size * 0.62, 0, 0)
		table.insert(pieces, piece(Vector3.one * size, eye, WHITE))
		local pupil = eye + Vector3.new(0, 0, -size * 0.36)
		table.insert(pieces, piece(Vector3.one * size * 0.6, pupil, BLACK))
	end
end

-- Una sola pieza achatada por par de patas.
local function addLegBars(pieces: { Rig.Piece }, width: number, height: number, depths: { number })
	for _, z in depths do
		table.insert(
			pieces,
			piece(Vector3.new(width, 0.28, 0.32), Vector3.new(0, height, z), BLACK)
		)
	end
end

function Models.aphid(): { Rig.Piece }
	local body = Color3.fromRGB(240, 156, 176)
	local pieces = {
		piece(Vector3.new(2, 1.7, 2.3), Vector3.new(0, 1.1, 0.35), body),
		piece(Vector3.new(1.35, 1.3, 1.2), Vector3.new(0, 1, -0.85), body:Lerp(WHITE, 0.25)),
	}
	addLegBars(pieces, 2.3, 0.25, { -0.4, 0.35, 1.1 })
	addSimpleEyes(pieces, Vector3.new(0, 1.25, -1.35), 0.52)
	return pieces
end

function Models.soldierAnt(): { Rig.Piece }
	local shell = Color3.fromRGB(176, 74, 58)
	local pieces = {
		piece(Vector3.new(2, 1.8, 2.3), Vector3.new(0, 1.2, 1.1), shell),
		piece(Vector3.new(1.1, 1, 1.3), Vector3.new(0, 1, -0.3), shell:Lerp(BLACK, 0.3)),
		piece(Vector3.new(1.9, 1.6, 1.6), Vector3.new(0, 1.2, -1.4), shell),
	}
	for side = -1, 1, 2 do
		local jaw = CFrame.new(side * 0.45, 0.7, -2.35) * CFrame.Angles(0, math.rad(side * 28), 0)
		table.insert(pieces, { size = Vector3.new(0.34, 0.3, 1), offset = jaw, color = BLACK })
	end
	addLegBars(pieces, 3, 0.35, { -0.7, 0.2, 1.1 })
	addSimpleEyes(pieces, Vector3.new(0, 1.55, -2.05), 0.6)
	return pieces
end

function Models.wasp(): { Rig.Piece }
	local yellow = Color3.fromRGB(255, 196, 52)
	local pieces = {
		piece(Vector3.new(1.9, 1.8, 2.6), Vector3.new(0, 1.2, 1.1), yellow),
		piece(Vector3.new(1.96, 1.86, 0.5), Vector3.new(0, 1.2, 0.7), BLACK),
		piece(Vector3.new(1.7, 1.6, 0.45), Vector3.new(0, 1.2, 1.7), BLACK),
		piece(Vector3.new(0.3, 0.3, 0.9), Vector3.new(0, 1.1, 2.65), BLACK),
		piece(Vector3.new(1.75, 1.65, 1.5), Vector3.new(0, 1.35, -0.9), yellow),
	}
	for side = -1, 1, 2 do
		local wing = CFrame.new(side * 1.5, 2.3, 0.4) * CFrame.Angles(0, 0, math.rad(side * 22))
		table.insert(pieces, {
			size = Vector3.new(2.4, 0.12, 1.3),
			offset = wing,
			color = Color3.fromRGB(235, 245, 255),
			transparency = 0.45,
		})
	end
	addSimpleEyes(pieces, Vector3.new(0, 1.55, -1.55), 0.68)
	return pieces
end

-- Jefe: grande, redonda y con muchos ojos; asusta sin ser desagradable.
function Models.wolfSpider(): { Rig.Piece }
	local fur = Color3.fromRGB(122, 90, 112)
	local dark = fur:Lerp(BLACK, 0.45)
	local pieces = {
		piece(Vector3.new(10, 8.5, 11), Vector3.new(0, 6.5, 4.5), fur),
		piece(Vector3.new(4, 1.2, 6), Vector3.new(0, 10.4, 4.5), fur:Lerp(WHITE, 0.3)),
		piece(Vector3.new(8, 6, 6.5), Vector3.new(0, 5, -2.5), dark),
	}
	for side = -1, 1, 2 do
		for index = 0, 3 do
			local z = -3.5 + index * 2.2
			local hip = Vector3.new(side * 3, 4.8, z)
			local knee = Vector3.new(side * 8.5, 8, z + (index - 1.5) * 1.6)
			local foot = Vector3.new(side * 11, 0.4, z + (index - 1.5) * 3)
			-- Se pierden de a una, alternando lados, con cada golpe.
			local order = index * 2 + (if side < 0 then 1 else 2)
			for _, segment in { limb(hip, knee, 1.2, dark), limb(knee, foot, 0.9, fur) } do
				segment.group = order
				table.insert(pieces, segment)
			end
		end
		table.insert(
			pieces,
			piece(Vector3.new(1, 2.4, 1), Vector3.new(side * 1.2, 2.6, -5.2), WHITE)
		)
		local small = Vector3.new(side * 2.9, 7, -4.9)
		table.insert(pieces, piece(Vector3.one * 1.1, small, Color3.fromRGB(255, 120, 130)))
	end
	addSimpleEyes(pieces, Vector3.new(0, 6, -5.6), 2.4)
	return pieces
end

-- Cría de araña: la misma silueta del jefe en chico.
function Models.spiderling(): { Rig.Piece }
	local fur = Color3.fromRGB(156, 112, 150)
	local pieces = {
		piece(Vector3.new(2.2, 1.9, 2.3), Vector3.new(0, 1.3, 0.8), fur),
		piece(Vector3.new(1.7, 1.4, 1.5), Vector3.new(0, 1.1, -0.8), fur:Lerp(BLACK, 0.3)),
	}
	for side = -1, 1, 2 do
		for step = -1, 1 do
			local hip = Vector3.new(side * 0.7, 1.1, step * 0.8)
			local foot = Vector3.new(side * 2, 0.2, step * 1.4)
			table.insert(pieces, limb(hip, foot, 0.3, BLACK))
		end
	end
	addSimpleEyes(pieces, Vector3.new(0, 1.4, -1.4), 0.62)
	return pieces
end

-- Mata de pasto tierno.
function Models.grass(): { Rig.Piece }
	local green = Color3.fromRGB(132, 214, 84)
	local pieces = {}
	for index = -1, 1 do
		local lean = CFrame.new(index * 0.55, 0, 0) * CFrame.Angles(0, 0, math.rad(-index * 24))
		table.insert(pieces, {
			size = Vector3.new(0.55, 2.4 - math.abs(index) * 0.5, 0.32),
			offset = lean * CFrame.new(0, 1.1, 0),
			color = if index == 0 then green else green:Lerp(BLACK, 0.12),
		})
	end
	return pieces
end

-- Pétalo caído.
function Models.petal(): { Rig.Piece }
	local pink = Color3.fromRGB(255, 168, 196)
	local blade = CFrame.new(0, 0.45, 0) * CFrame.Angles(math.rad(16), 0, 0)
	return {
		{ size = Vector3.new(1.7, 0.35, 2.7), offset = blade, color = pink },
		{
			size = Vector3.new(0.5, 0.2, 1.6),
			offset = blade * CFrame.new(0, 0.16, 0.2),
			color = pink:Lerp(WHITE, 0.55),
		},
	}
end

function Models.flower(): { Rig.Piece }
	local petal = Color3.fromRGB(255, 255, 250)
	local pieces = {
		piece(Vector3.new(0.4, 2.4, 0.4), Vector3.new(0, 1.1, 0), Color3.fromRGB(104, 170, 70)),
		piece(Vector3.new(1.3, 0.9, 1.3), Vector3.new(0, 2.7, 0), Color3.fromRGB(255, 190, 52)),
	}
	for index = 1, 5 do
		local turn = CFrame.new(0, 2.5, 0) * CFrame.Angles(0, index * math.pi * 2 / 5, 0)
		table.insert(pieces, {
			size = Vector3.new(1, 0.32, 1.7),
			offset = turn * CFrame.new(0, 0, -1.1),
			color = petal,
		})
	end
	return pieces
end

function Models.mushroom(): { Rig.Piece }
	local cap = Color3.fromRGB(232, 90, 84)
	local pieces = {
		piece(Vector3.new(1.1, 2, 1.1), Vector3.new(0, 0.9, 0), Color3.fromRGB(245, 232, 205)),
		piece(Vector3.new(3, 1.7, 3), Vector3.new(0, 2.2, 0), cap),
	}
	for index = 1, 3 do
		local angle = index * math.pi * 2 / 3
		local dot = Vector3.new(math.cos(angle) * 0.85, 2.85, math.sin(angle) * 0.85)
		table.insert(pieces, piece(Vector3.new(0.55, 0.3, 0.55), dot, WHITE))
	end
	return pieces
end

function Models.pebble(): { Rig.Piece }
	local stone = Color3.fromRGB(168, 176, 200)
	return {
		piece(Vector3.new(3, 1.9, 2.6), Vector3.new(0, 0.85, 0), stone),
		piece(Vector3.new(1.4, 1, 1.3), Vector3.new(0.9, 1.4, 0.4), stone:Lerp(WHITE, 0.3)),
	}
end

-- Bocado: grano de polen brillante.
function Models.pollen(): { Rig.Piece }
	local pollen = Color3.fromRGB(255, 205, 70)
	local core = piece(Vector3.one * 1.1, Vector3.new(0, 0, 0), pollen)
	core.material = Enum.Material.Neon
	local pieces = { core }
	for index = 1, 3 do
		local angle = index * math.pi * 2 / 3
		local bump = Vector3.new(math.cos(angle) * 0.48, 0.2, math.sin(angle) * 0.48)
		table.insert(pieces, piece(Vector3.one * 0.55, bump, pollen:Lerp(WHITE, 0.35)))
	end
	return pieces
end

local function fromMesh(model: any): { Rig.Piece }
	local pieces = {}
	local turn = model.turn or CFrame.identity
	local lift = Vector3.new(0, model.height / 2, 0)
	for _, spec in model.parts do
		local position = (turn * spec.center + lift) * model.scale
		table.insert(pieces, {
			size = spec.size * model.scale,
			offset = turn + position,
			color = WHITE,
			mesh = spec.mesh,
			stride = spec.stride,
			group = spec.group,
		})
	end
	return pieces
end

-- La malla si está disponible; si no, la versión armada con elipsoides.
function Models.pieces(id: string): { Rig.Piece }
	local mesh = MeshLibrary.find(id)
	if mesh then
		return fromMesh(mesh)
	end
	local build = (Models :: any)[id] or Models.larva
	return build()
end

return Models
