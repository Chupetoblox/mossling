--!strict
-- Puesto dorado del hub que invita a abrir la tienda.

local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Parent.world.Props)
local MeshLibrary = require(script.Parent.MeshLibrary)
local Sparkle = require(script.Parent.Sparkle)

local ShopStand = {}

local function sign(post: BasePart)
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(4.4, 1.4)
	billboard.StudsOffset = Vector3.new(0, 2.4, 0)
	billboard.LightInfluence = 0
	billboard.MaxDistance = 90
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Theme.font
	label.Text = "🛒 SHOP"
	label.TextScaled = true
	label.TextColor3 = Theme.colors.honey
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	label.Parent = billboard
	billboard.Parent = post
end

function ShopStand.build(parent: Instance, spot: Vector3, onOpen: () -> ())
	MeshLibrary.prop(parent, "mushroom", CFrame.new(spot), 2.2, 1.5)
	local heart = Sparkle.attach(parent)
	heart.Position = spot + Vector3.new(0, 5.5, 0)
	sign(heart)
	local base = Props.ellipsoid(parent, Vector3.one, CFrame.new(spot), Theme.colors.honey)
	base.Transparency = 1
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = "Shop"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 11
	prompt.HoldDuration = 0
	prompt.Triggered:Connect(onOpen)
	prompt.Parent = base
end

return ShopStand
