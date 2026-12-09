--!strict
-- Tienda: una tarjeta por artículo, con lo que da y su precio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared.config.Store)
local Catalog = require(script.Parent.Parent.store.Catalog)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local ROW_HEIGHT = 108
local WIDTH = 540

local ShopPanel = {}

local function text(parent: Instance, content: string, size: number, y: number): TextLabel
	local label = Widgets.label(parent, content, size)
	label.Position = UDim2.fromOffset(92, y)
	label.Size = UDim2.new(1, -262, 0, size + 4)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local function row(parent: Instance, item: Store.Item, y: number)
	local card = Widgets.panel(parent, UDim2.new(1, -32, 0, ROW_HEIGHT - 12), Theme.colors.cream)
	card.Position = UDim2.fromOffset(16, y)
	local owned = Catalog.owns(item)
	local icon = Widgets.label(card, owned and item.revealedIcon or item.icon, 52)
	icon.Size = UDim2.fromOffset(88, ROW_HEIGHT - 12)
	text(card, owned and item.revealedName or item.name, 28, 12)
	local pitch = text(card, item.pitch, 17, 46)
	pitch.TextWrapped = true
	pitch.Size = UDim2.new(1, -262, 0, 44)
	pitch.TextYAlignment = Enum.TextYAlignment.Top

	local color = if owned then Theme.colors.cocoa else Theme.colors.leaf
	local caption = if owned then "Owned ✓" else Catalog.priceText(item)
	local button = Widgets.button(card, caption, UDim2.fromOffset(146, 60), color, function()
		if not Catalog.owns(item) then
			Catalog.buy(item)
		end
	end)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -14, 0.5, 0)
end

function ShopPanel.build(parent: Instance, onClose: () -> ()): Frame
	local items = {}
	for _, item in Store.ordered do
		if Store.isAvailable(item) then
			table.insert(items, item)
		end
	end
	local height = 90 + #items * ROW_HEIGHT
	local panel = Widgets.panel(parent, UDim2.fromOffset(WIDTH, height), Theme.colors.honey)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	local corner = panel:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 28)

	local title = Widgets.label(panel, "🛒 Shop", 40)
	title.Size = UDim2.new(1, 0, 0, 70)
	for index, item in items do
		row(panel, item, 78 + (index - 1) * ROW_HEIGHT)
	end

	local size = UDim2.fromOffset(56, 56)
	local close = Widgets.button(panel, "X", size, Theme.colors.berry, onClose)
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.new(1, -8, 0, 8)
	return panel
end

return ShopPanel
