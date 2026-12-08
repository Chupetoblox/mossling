--!strict
-- Escenografía de la Pradera de margaritas: paleta cálida pastel y densidades.

export type Scatter = {
	count: number,
	-- Distancia al centro, en studs.
	minRadius: number,
	maxRadius: number,
	minScale: number,
	maxScale: number,
}

local Scenery = {}

Scenery.seed = 20261208

-- Radio del suelo; la zona jugable la define el bioma.
Scenery.groundRadius = 300
Scenery.hillCount = 26

Scenery.palette = {
	grass = Color3.fromRGB(134, 168, 80),
	soil = Color3.fromRGB(150, 112, 82),
	stem = Color3.fromRGB(112, 150, 74),
	leaf = Color3.fromRGB(134, 172, 86),
	blades = {
		Color3.fromRGB(98, 142, 66),
		Color3.fromRGB(124, 164, 74),
		Color3.fromRGB(156, 178, 82),
	},
	petals = {
		Color3.fromRGB(255, 246, 232),
		Color3.fromRGB(255, 232, 238),
		Color3.fromRGB(255, 240, 206),
	},
	blossoms = {
		Color3.fromRGB(206, 170, 236),
		Color3.fromRGB(255, 166, 178),
		Color3.fromRGB(255, 220, 110),
	},
	clover = {
		Color3.fromRGB(102, 150, 78),
		Color3.fromRGB(128, 170, 88),
	},
	pollen = Color3.fromRGB(255, 192, 62),
	mushroomCap = Color3.fromRGB(226, 112, 92),
	mushroomStem = Color3.fromRGB(246, 232, 208),
	pebbles = {
		Color3.fromRGB(176, 164, 150),
		Color3.fromRGB(196, 180, 160),
	},
	dew = Color3.fromRGB(214, 240, 255),
}

Scenery.scatter = {
	-- Margaritas chicas dentro de la arena, gigantes en el borde y el fondo.
	arenaDaisies = { count = 14, minRadius = 34, maxRadius = 120, minScale = 0.45, maxScale = 0.8 },
	ringDaisies = { count = 34, minRadius = 135, maxRadius = 185, minScale = 0.9, maxScale = 1.5 },
	backdropDaisies = {
		count = 22,
		minRadius = 200,
		maxRadius = 280,
		minScale = 1.8,
		maxScale = 2.8,
	},
	arenaGrass = { count = 170, minRadius = 14, maxRadius = 135, minScale = 0.25, maxScale = 0.55 },
	ringGrass = { count = 130, minRadius = 135, maxRadius = 240, minScale = 0.9, maxScale = 2.2 },
	clovers = { count = 150, minRadius = 8, maxRadius = 140, minScale = 0.4, maxScale = 0.8 },
	blossoms = { count = 80, minRadius = 16, maxRadius = 150, minScale = 0.6, maxScale = 1.3 },
	mushrooms = { count = 12, minRadius = 45, maxRadius = 170, minScale = 0.6, maxScale = 1.8 },
	pebbles = { count = 45, minRadius = 20, maxRadius = 170, minScale = 0.6, maxScale = 2.6 },
	dewDrops = { count = 40, minRadius = 12, maxRadius = 125, minScale = 0.5, maxScale = 1.4 },
} :: { [string]: Scatter }

return Scenery
