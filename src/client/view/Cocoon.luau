--!strict
-- Capullo de seda que envuelve al bicho, late, brilla y estalla.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Props = require(script.Parent.Parent.world.Props)

local SILK = Color3.fromRGB(255, 240, 214)
local BAND = Color3.fromRGB(236, 214, 170)
local GLOW = Color3.fromRGB(255, 196, 90)

type Layer = {
	part: Part,
	size: Vector3,
	offset: CFrame,
	color: Color3,
}

export type Cocoon = {
	-- grow: 0..1 envuelve; swell: latido; glow: 0..1 de luz.
	update: (base: CFrame, scale: number, grow: number, swell: number, glow: number) -> (),
	burst: () -> (),
	destroy: () -> (),
}

local Cocoon = {}

local function buildLayers(model: Model): { Layer }
	local layers: { Layer } = {}
	local function add(size: Vector3, offset: CFrame, color: Color3)
		local part = Props.ellipsoid(model, size, CFrame.identity, color)
		part.CastShadow = false
		table.insert(layers, { part = part, size = size, offset = offset, color = color })
	end
	add(Vector3.new(3.8, 3.6, 5), CFrame.new(0, 1.55, 0.2), SILK)
	for index = -2, 2 do
		local taper = 1 - math.abs(index) * 0.14
		local tilt = CFrame.Angles(math.rad(index * 7), math.rad(index % 2 * 14 - 7), 0)
		local offset = CFrame.new(0, 1.55, 0.2 + index * 0.85) * tilt
		add(Vector3.new(3.98 * taper, 3.78 * taper, 0.5), offset, BAND)
	end
	return layers
end

local function scatter(layer: Layer, center: Vector3)
	local away = layer.part.Position
		- center
		+ Vector3.new(math.random() - 0.5, 1, math.random() - 0.5)
	local goal = {
		CFrame = (layer.part.CFrame + away.Unit * 9)
			* CFrame.Angles(math.random() * 3, 0, math.random() * 3),
		Size = layer.part.Size * 0.15,
		Transparency = 1,
	}
	local info = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(layer.part, info, goal):Play()
end

function Cocoon.build(): Cocoon
	local model = Instance.new("Model")
	model.Name = "Cocoon"
	local layers = buildLayers(model)
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 18
	light.Brightness = 0
	light.Parent = layers[1].part
	model.Parent = workspace

	local function update(base: CFrame, scale: number, grow: number, swell: number, glow: number)
		for _, layer in layers do
			local size = scale * grow * (1 + swell)
			layer.part.Size = layer.size * math.max(size, 0.01)
			layer.part.CFrame = base * (layer.offset.Rotation + layer.offset.Position * scale)
			layer.part.Color = layer.color:Lerp(GLOW, glow)
			layer.part.Material = if glow > 0.55
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
		end
		light.Brightness = glow * 6
	end

	local function burst()
		local center = layers[1].part.Position
		for _, layer in layers do
			scatter(layer, center)
		end
		light.Brightness = 0
		Debris:AddItem(model, 0.6)
	end

	return {
		update = update,
		burst = burst,
		destroy = function()
			model:Destroy()
		end,
	}
end

return Cocoon
