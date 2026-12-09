--!strict
-- Un terrario del hub: cantero redondo con sus bichos paseando.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TerrariumLayout = require(Shared.config.TerrariumLayout)
local Progression = require(Shared.logic.Progression)
local Terrarium = require(Shared.logic.Terrarium)
local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Parent.world.Props)
local Models = require(script.Parent.Models)
local Rig = require(script.Parent.Rig)

local SOIL = Color3.fromRGB(150, 104, 80)
local MOSS = Color3.fromRGB(142, 184, 88)
local PEBBLE = Color3.fromRGB(236, 222, 204)
local PEBBLE_COUNT = 20
local WANDER_RADIUS = 1.3

type Walker = {
	rig: Rig.Rig,
	home: Vector3,
	phase: number,
}

export type TerrariumPlot = {
	model: Model,
	center: Vector3,
	walkers: { Walker },
}

local TerrariumPlot = {}

local function bed(parent: Instance, center: Vector3)
	local width = TerrariumLayout.plotRadius * 2
	Props.ellipsoid(parent, Vector3.new(width, 1.2, width), CFrame.new(center), SOIL)
	local moss = Vector3.new(width - 2.4, 1.5, width - 2.4)
	Props.ellipsoid(parent, moss, CFrame.new(center), MOSS)
	for index = 1, PEBBLE_COUNT do
		local angle = index / PEBBLE_COUNT * math.pi * 2
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * TerrariumLayout.plotRadius
		local size = Vector3.new(1.8, 1.4, 1.8) * (if index % 2 == 0 then 1 else 0.75)
		Props.ellipsoid(parent, size, CFrame.new(center + offset), PEBBLE)
	end
end

local function caption(parent: Instance, text: string, height: number, scale: number)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0, height)
	label.Size = UDim2.fromScale(1, scale)
	label.Font = Theme.font
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = Theme.colors.cream
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	label.Parent = parent
end

local function sign(parent: Instance, center: Vector3, title: string, subtitle: string)
	local post = Props.ellipsoid(parent, Vector3.one, CFrame.new(center), SOIL)
	post.Transparency = 1
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(14, 3.6)
	billboard.StudsOffset = Vector3.new(0, 15, 0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = 110
	billboard.Parent = post
	caption(billboard, title, 0, 0.58)
	caption(billboard, subtitle, 0.6, 0.4)
end

local function walker(parent: Model, center: Vector3, resident: Terrarium.Resident, index: number)
	local layout = TerrariumLayout
	local rig = Rig.build(`Resident{index}`, Models.pieces(resident.formId))
	local growth = Progression.visualScale(resident.size)
	local scale = layout.residentBaseScale + layout.residentScalePerGrowth * growth
	Rig.setScale(rig, scale * Progression.formById(resident.formId :: any).bodyScale)
	rig.model.Parent = parent
	-- Los primeros cuatro en cada cuarto; los del pase, intercalados más afuera.
	local extra = index > 4
	local angle = index * math.pi / 2 + (if extra then 0 else math.pi / 4)
	local reach = layout.plotRadius * (if extra then 0.68 else 0.45)
	local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * reach
	return { rig = rig, home = center + offset + Vector3.new(0, 0.6, 0), phase = index * 1.9 }
end

-- Paseo en círculo chico con rebote, mirando hacia donde camina.
function TerrariumPlot.animate(
	plot: TerrariumPlot,
	time: number,
	parts: { BasePart },
	cframes: { CFrame }
)
	for _, bug in plot.walkers do
		local angle = time * 0.6 + bug.phase
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * WANDER_RADIUS
		local forward = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local hop = Vector3.new(0, math.abs(math.sin(time * 4 + bug.phase)) * 0.25, 0)
		local position = bug.home + offset + hop
		local swing = math.sin(time * 8 + bug.phase) * 0.6
		Rig.place(bug.rig, CFrame.lookAt(position, position + forward), parts, cframes, swing)
	end
end

function TerrariumPlot.build(
	parent: Instance,
	center: Vector3,
	title: string,
	residents: { Terrarium.Resident },
	slots: number
): TerrariumPlot
	local model = Instance.new("Model")
	model.Name = "Terrarium"
	bed(model, center)
	local subtitle = if #residents > 0 then `{#residents}/{slots} bugs` else "Empty"
	sign(model, center, title, subtitle)
	local walkers: { Walker } = {}
	for index, resident in residents do
		table.insert(walkers, walker(model, center, resident, index))
	end
	model.Parent = parent
	return { model = model, center = center, walkers = walkers }
end

return TerrariumPlot
