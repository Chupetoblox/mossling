--!strict
-- Suelo de terreno suave con lomas en el borde.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Scenery = require(Shared.config.Scenery)

local THICKNESS = 12
-- Roblox dibuja la superficie del terreno 2 studs por encima del relleno (grilla de 4).
local VOXEL_OFFSET = 2

type Hill = {
	center: Vector3,
	radius: number,
}

export type HeightAt = (position: Vector3) -> Vector3

local Ground = {}

local function raiseHills(fillTop: Vector3, innerRadius: number, random: Random): { Hill }
	local hills = {}
	for index = 1, Scenery.hillCount do
		local angle = (index / Scenery.hillCount) * math.pi * 2
		local distance = random:NextNumber(innerRadius + 45, Scenery.groundRadius)
		local radius = random:NextNumber(24, 55)
		local depth = radius * random:NextNumber(0.55, 0.75)
		local offset = Vector3.new(math.cos(angle) * distance, -depth, math.sin(angle) * distance)
		workspace.Terrain:FillBall(fillTop + offset, radius, Enum.Material.Grass)
		table.insert(hills, { center = fillTop + offset, radius = radius })
	end
	return hills
end

-- Manchas redondas de un material, repartidas al azar dentro de la zona de juego.
local function paintPatches(
	fillTop: Vector3,
	inner: number,
	reach: number,
	material: Enum.Material,
	count: number,
	random: Random
)
	for _ = 1, count do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = random:NextNumber(inner, reach)
		local position = Vector3.new(math.cos(angle) * distance, -2, math.sin(angle) * distance)
		local radius = random:NextNumber(5, 12)
		workspace.Terrain:FillCylinder(CFrame.new(fillTop + position), 4, radius, material)
	end
end

-- El pasto alto taparía lo comestible: se juega sobre hojas bajas, con matas sueltas.
local function paintPlayArea(fillTop: Vector3, playRadius: number, clearing: number, random: Random)
	local floor = CFrame.new(fillTop - Vector3.new(0, 2, 0))
	workspace.Terrain:FillCylinder(floor, 4, playRadius * 0.95, Enum.Material.LeafyGrass)
	paintPatches(fillTop, clearing, playRadius * 0.9, Enum.Material.Grass, 16, random)
	paintPatches(fillTop, clearing, playRadius * 0.85, Enum.Material.Ground, 12, random)
end

--[[
	La altura se calcula con la misma geometría con la que se rellena: un raycast
	justo después de rellenar todavía devuelve el terreno anterior.
]]
local function heightSampler(surfaceY: number, hills: { Hill }): HeightAt
	return function(position: Vector3): Vector3
		local height = surfaceY
		for _, hill in hills do
			local dx, dz = position.X - hill.center.X, position.Z - hill.center.Z
			local squared = hill.radius * hill.radius - dx * dx - dz * dz
			if squared > 0 then
				height = math.max(height, hill.center.Y + math.sqrt(squared))
			end
		end
		return Vector3.new(position.X, height, position.Z)
	end
end

-- La superficie jugable queda plana a la altura de `origin` (múltiplo de 4, más 2).
function Ground.build(
	origin: Vector3,
	playRadius: number,
	clearing: number,
	random: Random
): HeightAt
	local terrain = workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Grass, Scenery.palette.grass)
	terrain:SetMaterialColor(Enum.Material.LeafyGrass, Scenery.palette.grass)
	terrain:SetMaterialColor(Enum.Material.Ground, Scenery.palette.soil)
	local fillTop = origin - Vector3.new(0, VOXEL_OFFSET, 0)
	local center = CFrame.new(fillTop - Vector3.new(0, THICKNESS / 2, 0))
	terrain:FillCylinder(center, THICKNESS, Scenery.groundRadius, Enum.Material.Grass)
	paintPlayArea(fillTop, playRadius, clearing, random)
	return heightSampler(origin.Y, raiseHills(fillTop, playRadius, random))
end

return Ground
