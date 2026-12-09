--!strict
-- Forma secreta en el hub: una sombra tentadora hasta que se compra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared.config.Store)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local Catalog = require(script.Parent.Parent.store.Catalog)
local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Parent.world.Props)
local FormShowcase = require(script.Parent.FormShowcase)
local MeshLibrary = require(script.Parent.MeshLibrary)
local Models = require(script.Parent.Models)
local Rig = require(script.Parent.Rig)
local Sparkle = require(script.Parent.Sparkle)

local TOP = 2.4
local STATUE_SCALE = 1.25

export type SecretPedestal = {
	model: Model,
	rig: Rig.Rig,
	base: Vector3,
}

local SecretPedestal = {}

local function addPrompt(parent: Instance, spot: Vector3, owned: boolean, worn: boolean)
	local post = Props.ellipsoid(parent, Vector3.one, CFrame.new(spot), Theme.colors.honey)
	post.Transparency = 1
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = if owned then Store.trex.revealedName :: string else Store.trex.name
	prompt.ActionText = if not owned
		then `Unlock  {Catalog.priceText(Store.trex)}`
		elseif worn then "Take off"
		else "Wear"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 12
	prompt.Triggered:Connect(function()
		if owned then
			ClientNet.send(Remotes.toggleSkin)
		else
			Catalog.buy(Store.trex)
		end
	end)
	prompt.Parent = post
end

function SecretPedestal.build(
	parent: Instance,
	spot: Vector3,
	owned: boolean,
	worn: boolean
): SecretPedestal
	local model = Instance.new("Model")
	model.Name = "SecretPedestal"
	MeshLibrary.prop(model, "pebble", CFrame.new(spot), 3.4, 1.6)
	local rig = Rig.build("trex", Models.pieces("trex"))
	Rig.setScale(rig, STATUE_SCALE)
	if not owned then
		FormShowcase.shade(rig)
	end
	rig.model.Parent = model
	for side = -1, 1, 2 do
		Sparkle.attach(model).Position = spot + Vector3.new(side * 3.5, 4, 0)
	end
	local name = if owned then Store.trex.revealedName :: string else "???"
	local detail = if owned then "Yours!" else `Exclusive look • {Catalog.priceText(Store.trex)}`
	FormShowcase.sign(model, spot + Vector3.new(0, 1.5, 0), name, detail)
	addPrompt(model, spot, owned, worn)
	model.Parent = parent
	return { model = model, rig = rig, base = spot + Vector3.new(0, TOP, 0) }
end

-- Gira despacio para lucir la silueta desde todos lados.
function SecretPedestal.animate(
	pedestal: SecretPedestal,
	time: number,
	parts: { BasePart },
	cframes: { CFrame }
)
	local yaw = math.pi * 0.75 + math.sin(time * 0.5) * 0.9
	local breathe = math.sin(time * 2) * 0.15
	local root = CFrame.new(pedestal.base + Vector3.new(0, breathe, 0)) * CFrame.Angles(0, yaw, 0)
	Rig.place(pedestal.rig, root, parts, cframes)
end

return SecretPedestal
