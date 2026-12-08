--!strict
-- Aspecto de los bichos. Redondos y con ojos grandes; miran hacia -Z, apoyados en y = 0.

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

function Models.aphid(): { Rig.Piece }
	local body = Color3.fromRGB(240, 156, 176)
	local pieces = {
		piece(Vector3.new(2, 1.7, 2.3), Vector3.new(0, 1.1, 0.35), body),
		piece(Vector3.new(1.35, 1.3, 1.2), Vector3.new(0, 1, -0.85), body:Lerp(WHITE, 0.25)),
	}
	for side = -1, 1, 2 do
		for step = -1, 1 do
			local foot = Vector3.new(side * 0.95, 0.2, step * 0.65 + 0.2)
			table.insert(pieces, piece(Vector3.new(0.4, 0.4, 0.4), foot, BLACK))
		end
	end
	addEyes(pieces, Vector3.new(0, 1.25, -1.35), 0.52)
	addAntennae(pieces, Vector3.new(0, 1.55, -0.9), body)
	return pieces
end

-- Bocado: grano de polen brillante.
function Models.morsel(): { Rig.Piece }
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

return Models
