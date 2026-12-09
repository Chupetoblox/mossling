--!strict
-- Mallas generadas para cada bicho y objeto. Miran hacia -Z.

export type Part = {
	mesh: number,
	texture: number,
	size: Vector3,
	-- Centro respecto de la caja que envuelve al modelo entero.
	center: Vector3,
	-- Patas que caminan: 1 y -1 van a contratiempo.
	stride: number?,
	-- Partes que se pueden ocultar (las patas del jefe).
	group: number?,
}

export type MeshModel = {
	scale: number,
	-- Alto de la caja original, para apoyarla en el suelo.
	height: number,
	-- Giro para las mallas que salieron en otra postura.
	turn: CFrame?,
	parts: { Part },
}

local function single(mesh: number, texture: number, size: Vector3, scale: number): MeshModel
	return {
		scale = scale,
		height = size.Y,
		parts = { { mesh = mesh, texture = texture, size = size, center = Vector3.zero } },
	}
end

local function part(
	mesh: number,
	texture: number,
	size: Vector3,
	center: Vector3,
	stride: number?
): Part
	return { mesh = mesh, texture = texture, size = size, center = center, stride = stride }
end

local function leg(
	mesh: number,
	texture: number,
	size: Vector3,
	center: Vector3,
	group: number
): Part
	return { mesh = mesh, texture = texture, size = size, center = center, group = group }
end

-- La cría de araña es la misma malla del jefe, en miniatura.
local spiderParts: { Part } = {
	part(
		89447457761759,
		109179095883398,
		Vector3.new(5.87, 8.41, 14.08),
		Vector3.new(0, 0.82, 1.96)
	),
	leg(
		125464113298517,
		101984960509751,
		Vector3.new(8.37, 6.81, 8.1),
		Vector3.new(-5.07, -1.6, -4.94),
		1
	),
	leg(
		119180211156293,
		112264457189200,
		Vector3.new(8.4, 6.83, 8.1),
		Vector3.new(5.05, -1.61, -4.95),
		2
	),
	leg(
		93936744228282,
		76180774801802,
		Vector3.new(7.57, 7.67, 8.6),
		Vector3.new(-5.14, -0.94, 3.72),
		3
	),
	leg(
		121819345269179,
		76301677308116,
		Vector3.new(7.52, 7.67, 8.61),
		Vector3.new(5.1, -0.93, 3.7),
		4
	),
}

local flatPetal = single(107493817763663, 126836273673831, Vector3.new(0.83, 0.7, 0.44), 2.8)
flatPetal.turn = CFrame.Angles(math.rad(-90), 0, 0)
flatPetal.height = 0.44

local flatClover = single(109184573023695, 121696676274454, Vector3.new(1.08, 1, 0.23), 1)
flatClover.turn = CFrame.Angles(math.rad(-90), 0, 0)
flatClover.height = 0.23

local MeshAssets: { [string]: MeshModel } = {
	-- Solo decorado.
	clover = flatClover,
	cosmos = single(80434286478947, 115889346408422, Vector3.new(2.18, 2.6, 2.14), 1),
	larva = single(84524669909347, 112138311691902, Vector3.new(1.31, 2.6, 2.42), 1.25),
	ladybug = {
		scale = 1.15,
		height = 2.6,
		parts = {
			part(138769515634772, 119110309026387, Vector3.new(3.06, 2.6, 2.96), Vector3.zero),
			part(
				88024947337311,
				119110309026387,
				Vector3.new(2.71, 0.42, 1.29),
				Vector3.new(0.06, -1.09, 0.16),
				1
			),
			part(
				134494018250953,
				119110309026387,
				Vector3.new(1.82, 0.58, 1.12),
				Vector3.new(-0.27, -1, -0.74),
				-1
			),
		},
	},
	rhinoBeetle = {
		scale = 1.1,
		height = 4,
		parts = {
			part(
				114555433225547,
				126317786645730,
				Vector3.new(3.32, 3.92, 4.32),
				Vector3.new(0, 0.04, 0)
			),
			part(
				93389128131943,
				126317786645730,
				Vector3.new(1.42, 1.06, 3.59),
				Vector3.new(1.38, -1.46, 0.24),
				1
			),
			part(
				138927061467684,
				126317786645730,
				Vector3.new(1.41, 1.07, 3.58),
				Vector3.new(-1.38, -1.46, 0.23),
				-1
			),
		},
	},
	mantis = {
		scale = 1.05,
		height = 6,
		parts = {
			part(
				114744903380690,
				108384856846477,
				Vector3.new(2.88, 6, 3.43),
				Vector3.new(0, 0, 0.19)
			),
			part(
				135994238225642,
				108384856846477,
				Vector3.new(1.82, 3.61, 1.43),
				Vector3.new(1.16, -1.15, -1.19),
				1
			),
			part(
				84909653827904,
				108384856846477,
				Vector3.new(1.82, 1.86, 1.43),
				Vector3.new(-1.16, -2.02, -1.19),
				-1
			),
		},
	},
	-- Forma de pago: solo aspecto.
	trex = {
		scale = 0.65,
		height = 6,
		parts = {
			part(
				136873609664161,
				82731648485822,
				Vector3.new(2.91, 5.43, 6.04),
				Vector3.new(0.01, 0.27, 0.01)
			),
			part(
				78971759170172,
				82731648485822,
				Vector3.new(1.15, 1.74, 1.36),
				Vector3.new(0.99, -2.14, -0.35),
				1
			),
			part(
				86141001969949,
				82731648485822,
				Vector3.new(1.1, 1.73, 1.35),
				Vector3.new(-1, -2.14, -0.35),
				-1
			),
		},
	},
	aphid = single(121411281169234, 94710584303843, Vector3.new(1.8, 2.2, 1.52), 1.15),
	soldierAnt = single(100400071277452, 91025731107192, Vector3.new(1.51, 2.4, 1.89), 1.35),
	wasp = single(139195661177301, 135709628042904, Vector3.new(3.1, 2.8, 1.35), 1.2),
	wolfSpider = { scale = 1.02, height = 10.05, parts = spiderParts },
	spiderling = { scale = 0.22, height = 10.05, parts = spiderParts },
	grass = single(100344873443231, 138314577169736, Vector3.new(2, 1.67, 2), 1.35),
	petal = flatPetal,
	flower = single(137755407434673, 103278913179844, Vector3.new(2.38, 2.6, 2.42), 1.4),
	mushroom = single(133408463009375, 111918207434635, Vector3.new(2.59, 3, 2.63), 1.1),
	pebble = single(106475114391735, 121006057886996, Vector3.new(3, 1.78, 1.99), 1.1),
}

return MeshAssets
