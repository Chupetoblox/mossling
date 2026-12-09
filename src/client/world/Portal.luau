--!strict
-- Portal del hub: arco de flores entre dos hongos gigantes, con un remolino de luz.

local MeshLibrary = require(script.Parent.Parent.view.MeshLibrary)
local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Props)

-- Alto del centro del remolino sobre el suelo.
local CENTER_HEIGHT = 5
local ARCH_FLOWERS = 11
local PETAL_COUNT = 18
local VEILS = {
	{ size = Vector3.new(12, 15, 0.3), color = Color3.fromRGB(236, 130, 180), fade = 0.45 },
	{ size = Vector3.new(9, 11.5, 0.5), color = Color3.fromRGB(255, 190, 90), fade = 0.3 },
	{ size = Vector3.new(5.5, 7, 0.7), color = Color3.fromRGB(255, 236, 180), fade = 0.45 },
}

type Petal = {
	part: BasePart,
	phase: number,
}

export type Portal = {
	center: Vector3,
	-- Mueve el remolino; se llama una vez por cuadro.
	animate: (time: number, parts: { BasePart }, cframes: { CFrame }) -> (),
}

local Portal = {}

function Portal.centerFor(base: Vector3): Vector3
	return base + Vector3.new(0, CENTER_HEIGHT, 0)
end

local function arch(parent: Instance, base: Vector3)
	for index = 0, ARCH_FLOWERS - 1 do
		local angle = math.pi * index / (ARCH_FLOWERS - 1)
		local position = base + Vector3.new(math.cos(angle) * 7.5, math.sin(angle) * 11.5 + 0.8, 0)
		-- Las flores miran hacia quien llega.
		local facing = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)
		local kind = if index % 2 == 0 then "flower" else "cosmos"
		MeshLibrary.prop(parent, kind, facing, 1.7, 0.7)
	end
	for side = -1, 1, 2 do
		local foot = CFrame.new(base + Vector3.new(side * 12, 0, -1))
		MeshLibrary.prop(parent, "mushroom", foot, 3, 3.6)
	end
end

local function veils(parent: Instance, center: Vector3)
	for index, veil in VEILS do
		local depth = Vector3.new(0, 0, (index - 2) * 0.4)
		local disc = Props.ellipsoid(parent, veil.size, CFrame.new(center + depth), veil.color)
		-- Solo el corazón brilla: con todos en neón el resplandor tapaba el portal.
		disc.Material = if index == #VEILS then Enum.Material.Neon else Enum.Material.SmoothPlastic
		disc.Transparency = veil.fade
		disc.CastShadow = false
		if index == 2 then
			local glow = Instance.new("PointLight")
			glow.Color = veil.color
			glow.Range = 18
			glow.Brightness = 0.8
			glow.Parent = disc
		end
	end
end

local function swirlPetals(parent: Instance): { Petal }
	local petals: { Petal } = {}
	for index = 1, PETAL_COUNT do
		local color = if index % 2 == 0 then Theme.colors.honey else Theme.colors.cream
		local part = Props.ellipsoid(parent, Vector3.new(0.5, 1.1, 0.3), CFrame.identity, color)
		part.Material = Enum.Material.Neon
		part.CastShadow = false
		table.insert(petals, { part = part :: BasePart, phase = index / PETAL_COUNT })
	end
	return petals
end

local function caption(parent: Instance, text: string, y: number, height: number, color: Color3)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0, y)
	label.Size = UDim2.fromScale(1, height)
	label.Font = Theme.font
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	label.Parent = parent
end

local function title(parent: Instance, center: Vector3)
	local post = Props.ellipsoid(parent, Vector3.one, CFrame.new(center), Theme.colors.cream)
	post.Transparency = 1
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(22, 6)
	billboard.StudsOffset = Vector3.new(0, 13, 0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = 220
	billboard.Parent = post
	caption(billboard, "MOSSLING", 0, 0.65, Theme.colors.honey)
	caption(billboard, "Walk in to play!", 0.66, 0.34, Theme.colors.cream)
end

-- Cada pétalo cae en espiral hacia el centro y vuelve a salir por el borde.
local function swirl(petals: { Petal }, center: Vector3): typeof(({} :: Portal).animate)
	return function(time: number, parts: { BasePart }, cframes: { CFrame })
		for index, petal in petals do
			local life = (petal.phase + time * 0.22) % 1
			local angle = index * 2.4 + time * 1.6 + life * 5
			local radius = (1 - life) * 6.2 + 0.4
			local offset =
				Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius * 1.2, 0.9)
			table.insert(parts, petal.part)
			table.insert(cframes, CFrame.new(center + offset) * CFrame.Angles(0, 0, angle))
		end
	end
end

function Portal.build(parent: Instance, base: Vector3): Portal
	local center = Portal.centerFor(base)
	arch(parent, base)
	veils(parent, center)
	title(parent, center)
	return { center = center, animate = swirl(swirlPetals(parent), center) }
end

return Portal
