--!strict
-- Camino de piedras hasta el portal, alumbrado por hongos farol.

local MeshLibrary = require(script.Parent.Parent.view.MeshLibrary)
local Props = require(script.Parent.Props)

local STONE_SPACING = 3.8
local LANTERN_DEPTHS = { -7, -16, -25 }
local LANTERN_GLOW = Color3.fromRGB(255, 205, 120)

local HubPath = {}

local function stones(parent: Instance, origin: Vector3, length: number)
	local count = math.floor(length / STONE_SPACING)
	for index = 1, count do
		local side = if index % 2 == 0 then 0.8 else -0.8
		local spot = origin + Vector3.new(side, -0.15, -index * STONE_SPACING)
		local turn = CFrame.Angles(0, index * 1.7, 0)
		MeshLibrary.prop(parent, "pebble", CFrame.new(spot) * turn, 1.3, 0.22)
	end
end

local function lantern(parent: Instance, spot: Vector3)
	MeshLibrary.prop(parent, "mushroom", CFrame.new(spot), 1, 1.2)
	local bulbSpot = CFrame.new(spot + Vector3.new(0, 2.3, 0))
	local bulb = Props.ellipsoid(parent, Vector3.one * 0.6, bulbSpot, LANTERN_GLOW)
	bulb.Material = Enum.Material.Neon
	bulb.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = LANTERN_GLOW
	light.Range = 9
	light.Brightness = 0.7
	light.Parent = bulb
end

function HubPath.build(parent: Instance, origin: Vector3, length: number)
	stones(parent, origin, length)
	for _, depth in LANTERN_DEPTHS do
		for side = -1, 1, 2 do
			lantern(parent, origin + Vector3.new(side * 6, 0, depth))
		end
	end
end

return HubPath
