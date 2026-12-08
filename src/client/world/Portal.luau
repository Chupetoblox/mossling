--!strict
-- Portal de la hub: arco de pétalos con un velo luminoso.

local Props = require(script.Parent.Props)

local Portal = {}

local function arch(parent: Instance, base: Vector3)
	local segments = 15
	for index = 0, segments do
		local angle = math.pi * index / segments
		local position = base + Vector3.new(math.cos(angle) * 6, math.sin(angle) * 8, 0)
		local color = if index % 2 == 0
			then Color3.fromRGB(255, 166, 190)
			else Color3.fromRGB(255, 212, 120)
		local petal = Props.ellipsoid(parent, Vector3.new(2.6, 2.6, 2), CFrame.new(position), color)
		petal.CanCollide = index <= 2 or index >= segments - 2
	end
end

local function veil(parent: Instance, base: Vector3)
	local size = Vector3.new(10, 14, 0.4)
	local light = Props.ellipsoid(parent, size, CFrame.new(base), Color3.fromRGB(255, 236, 170))
	light.Material = Enum.Material.Neon
	light.Transparency = 0.45

	local glow = Instance.new("PointLight")
	glow.Color = light.Color
	glow.Range = 22
	glow.Brightness = 1.5
	glow.Parent = light

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(14, 3)
	billboard.StudsOffset = Vector3.new(0, 11, 0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = 220
	billboard.Parent = light

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.Text = "Start Run"
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeColor3 = Color3.fromRGB(120, 70, 60)
	label.TextStrokeTransparency = 0
	label.Parent = billboard
end

function Portal.build(parent: Instance, base: Vector3)
	arch(parent, base)
	veil(parent, base)
end

return Portal
