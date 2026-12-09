--!strict
-- Oferta para levantarse: lo que se conserva, el plazo y la salida sin comprar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared.config.Store)
local Progression = require(Shared.logic.Progression)
local Payloads = require(Shared.net.Payloads)
local Catalog = require(script.Parent.Parent.store.Catalog)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type ReviveCard = {
	frame: Frame,
	-- Frena la cuenta mientras la compra está abierta, o la reinicia.
	setBuying: (buying: boolean) -> (),
}

local ReviveCard = {}

local function line(parent: Instance, content: string, size: number, y: number)
	local label = Widgets.label(parent, content, size)
	label.Position = UDim2.fromOffset(16, y)
	label.Size = UDim2.new(1, -32, 0, size + 8)
	label.TextWrapped = true
end

local function countdown(parent: Instance): Frame
	local track = Widgets.panel(parent, UDim2.new(1, -60, 0, 20), Theme.colors.cocoa)
	track.Position = UDim2.fromOffset(30, 168)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Theme.colors.honey
	fill.Parent = track
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = fill
	return fill
end

local function beat(button: GuiObject)
	local scale = Instance.new("UIScale")
	scale.Parent = button
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(scale, info, { Scale = 1.07 }):Play()
end

function ReviveCard.build(
	parent: Instance,
	offer: Payloads.ReviveOffer,
	onRevive: () -> (),
	onDecline: () -> ()
): ReviveCard
	local card = Widgets.panel(parent, UDim2.fromOffset(440, 380), Theme.colors.cream)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	local corner = card:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 32)

	local form = Progression.formById(offer.formId :: any).displayName
	line(card, "💫 Knocked out!", 42, 12)
	line(card, `Keep your {form} and your Size {offer.size}`, 24, 78)
	line(card, "Full health, enemies pushed away", 20, 118)
	local fill = countdown(card)

	local saved = offer.tokens > 0
	local caption = if saved
		then `{Store.revive.icon} Use Second Chance ({offer.tokens})`
		else `{Store.revive.icon} REVIVE  {Catalog.priceText(Store.revive)}`
	local size = UDim2.fromOffset(360, 82)
	local revive = Widgets.button(card, caption, size, Theme.colors.leaf, onRevive)
	revive.AnchorPoint = Vector2.new(0.5, 0)
	revive.Position = UDim2.new(0.5, 0, 0, 206)
	beat(revive)

	local small = UDim2.fromOffset(200, 48)
	local decline = Widgets.button(card, "No thanks", small, Theme.colors.cocoa, onDecline)
	decline.AnchorPoint = Vector2.new(0.5, 1)
	decline.Position = UDim2.new(0.5, 0, 1, -18)

	local tween: Tween? = nil
	local function setBuying(buying: boolean)
		if tween then
			tween:Cancel()
		end
		fill.Size = UDim2.fromScale(1, 1)
		if not buying then
			local info = TweenInfo.new(offer.seconds, Enum.EasingStyle.Linear)
			local current = TweenService:Create(fill, info, { Size = UDim2.fromScale(0, 1) })
			tween = current
			current:Play()
		end
	end
	setBuying(false)
	return { frame = card, setBuying = setBuying }
end

return ReviveCard
