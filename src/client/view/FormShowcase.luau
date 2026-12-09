--!strict
-- Museo del hub: cada forma sobre su piedra; las que faltan se ven como sombra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Forms = require(Shared.config.Forms)
local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Parent.world.Props)
local MeshLibrary = require(script.Parent.MeshLibrary)
local Models = require(script.Parent.Models)
local Rig = require(script.Parent.Rig)

-- Dos a cada lado del camino, en el orden de las formas.
local SPOTS = {
	Vector3.new(-11, 0, -8),
	Vector3.new(11, 0, -8),
	Vector3.new(-22, 0, -20),
	Vector3.new(22, 0, -20),
}
local PEDESTAL_TOP = 1.5
local STATUE_SCALE = 0.9
local SHADOW = Color3.fromRGB(52, 36, 48)

type Statue = {
	rig: Rig.Rig,
	base: Vector3,
	phase: number,
}

export type FormShowcase = {
	model: Model,
	statues: { Statue },
}

local FormShowcase = {}

local function caption(parent: Instance, text: string, y: number, height: number)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0, y)
	label.Size = UDim2.fromScale(1, height)
	label.Font = Theme.font
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = Theme.colors.cream
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	label.Parent = parent
end

function FormShowcase.sign(parent: Instance, spot: Vector3, name: string, detail: string)
	local post = Props.ellipsoid(parent, Vector3.one, CFrame.new(spot), Theme.colors.cream)
	post.Transparency = 1
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(8, 2)
	billboard.StudsOffset = Vector3.new(0, 8, 0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = 60
	billboard.Parent = post
	caption(billboard, name, 0, 0.58)
	caption(billboard, detail, 0.6, 0.4)
end

-- Sin textura y en un solo color queda la silueta.
function FormShowcase.shade(rig: Rig.Rig)
	for _, part in rig.parts do
		if part:IsA("MeshPart") then
			part.TextureID = ""
		end
		part.Color = SHADOW
	end
end

local function statue(model: Model, form: Forms.Form, spot: Vector3, unlocked: boolean): Statue
	MeshLibrary.prop(model, "pebble", CFrame.new(spot), 2.4, 1)
	local rig = Rig.build(form.id, Models.pieces(form.id))
	Rig.setScale(rig, STATUE_SCALE * form.bodyScale)
	if not unlocked then
		FormShowcase.shade(rig)
	end
	rig.model.Parent = model
	local detail = if unlocked then "Unlocked" else `Reach size {form.requiredSize}`
	FormShowcase.sign(model, spot, if unlocked then form.displayName else "???", detail)
	return { rig = rig, base = spot + Vector3.new(0, PEDESTAL_TOP, 0), phase = spot.X + spot.Z }
end

-- unlockedTier: cuántas formas, en orden, ya consiguió el jugador.
function FormShowcase.build(parent: Instance, origin: Vector3, unlockedTier: number): FormShowcase
	local model = Instance.new("Model")
	model.Name = "FormShowcase"
	local statues = {}
	for tier, form in Forms.ordered do
		local spot = SPOTS[tier]
		if spot then
			table.insert(statues, statue(model, form, origin + spot, tier <= unlockedTier))
		end
	end
	model.Parent = parent
	return { model = model, statues = statues }
end

-- Se mecen mirando hacia el camino.
function FormShowcase.animate(
	showcase: FormShowcase,
	time: number,
	parts: { BasePart },
	cframes: { CFrame }
)
	for _, current in showcase.statues do
		-- El frente de los modelos es -Z: media vuelta para mirar a quien llega.
		local yaw = math.pi + math.sin(time * 0.7 + current.phase) * 0.5
		local breathe = math.sin(time * 2 + current.phase) * 0.12
		local root = CFrame.new(current.base + Vector3.new(0, breathe, 0))
			* CFrame.Angles(0, yaw, 0)
		Rig.place(current.rig, root, parts, cframes)
	end
end

return FormShowcase
