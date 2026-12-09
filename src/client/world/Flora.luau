--!strict
-- Elementos de la pradera. Cada función construye uno apoyado en `base`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Scenery = require(Shared.config.Scenery)
local MeshLibrary = require(script.Parent.Parent.view.MeshLibrary)
local Props = require(script.Parent.Props)

local palette = Scenery.palette

local Flora = {}

local function pick(random: Random, colors: { Color3 }): Color3
	return colors[random:NextInteger(1, #colors)]
end

-- Malla decorativa con giro al azar; si no cargó, quien llama arma la de piezas.
local function meshProp(
	parent: Instance,
	id: string,
	base: Vector3,
	wide: number,
	tall: number,
	random: Random
): MeshPart?
	local turn = CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	return MeshLibrary.prop(parent, id, CFrame.new(base) * turn, wide, tall)
end

local function daisyHead(parent: Instance, head: CFrame, scale: number, color: Color3)
	local petals = 13
	for index = 1, petals do
		local turn = CFrame.Angles(0, math.rad(index * 360 / petals), 0)
		-- Alternar la inclinación evita que los pétalos se superpongan en el mismo plano.
		local lift = CFrame.Angles(math.rad(if index % 2 == 0 then 8 else 16), 0, 0)
		local size = Vector3.new(3.6, 0.7, 10) * scale
		local cframe = head * turn * lift * CFrame.new(0, 0, -6 * scale)
		Props.ellipsoid(parent, size, cframe, color)
	end
	Props.ellipsoid(parent, Vector3.new(6.4, 3.4, 6.4) * scale, head, palette.pollen)
end

function Flora.daisy(parent: Instance, base: Vector3, scale: number, random: Random)
	local height = random:NextNumber(22, 36) * scale
	local kind = if random:NextNumber() < 0.3 then "cosmos" else "flower"
	if meshProp(parent, kind, base, 10 * scale, height / 2.6, random) then
		return
	end
	local lean = Vector3.new(random:NextNumber(-5, 5), 0, random:NextNumber(-5, 5)) * scale
	local middle = base + Vector3.new(0, height * 0.55, 0) + lean * 0.35
	local top = base + Vector3.new(0, height, 0) + lean

	Props.rod(parent, base, middle, 1.5 * scale, palette.stem)
	Props.rod(parent, middle, top, 1.25 * scale, palette.stem)

	for side = -1, 1, 2 do
		local turn = CFrame.Angles(0, math.rad(random:NextNumber(0, 180) + side * 90), 0)
		local cframe = CFrame.new(base:Lerp(middle, random:NextNumber(0.25, 0.7)))
			* turn
			* CFrame.Angles(math.rad(24), 0, 0)
			* CFrame.new(0, 0, -4 * scale)
		Props.ellipsoid(parent, Vector3.new(3.4, 0.5, 8.5) * scale, cframe, palette.leaf)
	end

	local tilt = CFrame.Angles(math.rad(lean.Z / scale * 3), 0, math.rad(-lean.X / scale * 3))
	daisyHead(parent, CFrame.new(top) * tilt, scale, pick(random, palette.petals))
end

-- Brizna en dos tramos: el de abajo sube y la punta se dobla hacia afuera.
local function bentBlade(
	parent: Instance,
	root: CFrame,
	height: number,
	width: number,
	color: Color3
)
	local thickness = width * 0.18
	local lower = root * CFrame.Angles(math.rad(-8), 0, 0) * CFrame.new(0, height * 0.28, 0)
	Props.slab(
		parent,
		Vector3.new(thickness, height * 0.6, width),
		lower,
		color:Lerp(palette.stem, 0.35)
	)
	local joint = lower * CFrame.new(0, height * 0.28, 0)
	local tip = joint * CFrame.Angles(math.rad(-24), 0, 0) * CFrame.new(0, height * 0.23, 0)
	Props.blade(parent, Vector3.new(thickness, height * 0.48, width), tip, color)
end

function Flora.grassTuft(parent: Instance, base: Vector3, scale: number, random: Random)
	local height = random:NextNumber(7, 14) * scale
	local tuft = meshProp(parent, "grass", base, 2.4 * scale, height / 1.67, random)
	if tuft then
		tuft.CastShadow = false
		return
	end
	local color = pick(random, palette.blades)
	for index = 1, 3 do
		local turn = CFrame.Angles(0, math.rad(index * 120 + random:NextNumber(-30, 30)), 0)
		local root = CFrame.new(base) * turn * CFrame.new(0, 0, -0.8 * scale)
		bentBlade(parent, root, random:NextNumber(7, 14) * scale, 1.7 * scale, color)
	end
end

function Flora.clover(parent: Instance, base: Vector3, scale: number, random: Random)
	local leaves = meshProp(parent, "clover", base, 4 * scale, 3 * scale, random)
	if leaves then
		leaves.CastShadow = false
		return
	end
	local color = pick(random, palette.clover)
	local start = random:NextNumber(0, 120)
	for index = 1, 3 do
		local turn = CFrame.Angles(0, math.rad(start + index * 120), 0)
		local cframe = CFrame.new(base + Vector3.new(0, 0.4 * scale, 0))
			* turn
			* CFrame.new(0, 0, -1.1 * scale)
		local leaf = Props.ellipsoid(parent, Vector3.new(2, 0.35, 2.4) * scale, cframe, color)
		leaf.CastShadow = false
	end
end

function Flora.blossom(parent: Instance, base: Vector3, scale: number, random: Random)
	local kind = if random:NextNumber() < 0.6 then "cosmos" else "flower"
	local height = random:NextNumber(1.8, 4) * scale
	if meshProp(parent, kind, base, 1.3 * scale, height / 2.6, random) then
		return
	end
	local top = base + Vector3.new(0, random:NextNumber(1.8, 4) * scale, 0)
	Props.rod(parent, base, top, 0.3 * scale, palette.stem)
	local color = pick(random, palette.blossoms)
	for index = 1, 5 do
		local turn = CFrame.Angles(0, math.rad(index * 72), 0)
		local cframe = CFrame.new(top)
			* turn
			* CFrame.Angles(math.rad(18), 0, 0)
			* CFrame.new(0, 0, -0.9 * scale)
		Props.ellipsoid(parent, Vector3.new(1.1, 0.3, 1.7) * scale, cframe, color)
	end
	Props.ellipsoid(parent, Vector3.new(0.9, 0.7, 0.9) * scale, CFrame.new(top), palette.pollen)
end

function Flora.mushroom(parent: Instance, base: Vector3, scale: number, random: Random)
	local tall = random:NextNumber(2.2, 3.2) * scale
	if meshProp(parent, "mushroom", base, 3.1 * scale, tall, random) then
		return
	end
	local height = random:NextNumber(4, 7) * scale
	local top = base + Vector3.new(0, height, 0)
	Props.rod(parent, base, top, 2.2 * scale, palette.mushroomStem)
	local capSize = Vector3.new(8, 4.6, 8) * scale
	Props.ellipsoid(parent, capSize, CFrame.new(top), palette.mushroomCap)
	for index = 1, 5 do
		local angle = math.rad(index * 72 + random:NextNumber(-20, 20))
		local offset = Vector3.new(math.cos(angle) * 2.5, 1.55, math.sin(angle) * 2.5) * scale
		local dotSize = Vector3.new(1.4, 0.8, 1.4) * scale
		Props.ellipsoid(parent, dotSize, CFrame.new(top + offset), palette.mushroomStem)
	end
end

function Flora.pebble(parent: Instance, base: Vector3, scale: number, random: Random)
	local wide = random:NextNumber(0.55, 1) * scale
	local sunk = base - Vector3.new(0, 0.3 * wide, 0)
	if meshProp(parent, "pebble", sunk, wide, wide * random:NextNumber(0.8, 1.2), random) then
		return
	end
	local size = Vector3.new(random:NextNumber(1.6, 3), random:NextNumber(0.9, 1.6), 2.2) * scale
	local turn = CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local cframe = CFrame.new(base + Vector3.new(0, size.Y * 0.25, 0)) * turn
	Props.ellipsoid(parent, size, cframe, pick(random, palette.pebbles))
end

function Flora.dewDrop(parent: Instance, base: Vector3, scale: number, _random: Random)
	local size = Vector3.new(1.6, 1.25, 1.6) * scale
	local cframe = CFrame.new(base + Vector3.new(0, size.Y * 0.42, 0))
	local drop = Props.ellipsoid(parent, size, cframe, palette.dew)
	drop.Material = Enum.Material.Glass
	drop.Transparency = 0.35
	drop.Reflectance = 0.15
	drop.CastShadow = false
end

return Flora
