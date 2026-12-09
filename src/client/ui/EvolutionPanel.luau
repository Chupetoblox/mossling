--!strict
-- Árbol permanente: una fila por nodo, con su nivel y el precio del siguiente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EvolutionTree = require(Shared.config.EvolutionTree)
local Economy = require(Shared.logic.Economy)
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local ROW_HEIGHT = 84
local LOCKED_COLOR = Color3.fromRGB(180, 160, 150)

export type EvolutionPanel = {
	update: (data: ProfileSchema.ProfileData) -> (),
	destroy: () -> (),
}

type Row = {
	node: EvolutionTree.Node,
	title: TextLabel,
	button: TextButton,
	price: TextLabel,
}

local EvolutionPanel = {}

local function text(parent: Instance, content: string, textSize: number, y: number): TextLabel
	local label = Widgets.label(parent, content, textSize)
	label.Position = UDim2.fromOffset(18, y)
	label.Size = UDim2.new(1, -190, 0, textSize + 6)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

local function buildRow(
	parent: Instance,
	node: EvolutionTree.Node,
	index: number,
	onBuy: (string) -> ()
): Row
	local size = UDim2.new(1, -32, 0, ROW_HEIGHT - 10)
	local frame = Widgets.panel(parent, size, Theme.colors.cream)
	frame.Position = UDim2.fromOffset(16, 76 + (index - 1) * ROW_HEIGHT)
	local title = text(frame, node.displayName, 26, 8)
	text(frame, node.description, 18, 42)
	local buttonSize = UDim2.fromOffset(150, 54)
	local button = Widgets.button(frame, "", buttonSize, Theme.colors.leaf, function()
		onBuy(node.id)
	end)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -10, 0.5, 0)
	local price = button:FindFirstChildOfClass("TextLabel") :: TextLabel
	return { node = node, title = title, button = button, price = price }
end

local function updateRow(row: Row, data: ProfileSchema.ProfileData)
	local level = data.evolution[row.node.id] or 0
	local maxed = level >= row.node.maxLevel
	local cost = Economy.upgradeCost(row.node, level)
	row.title.Text = `{row.node.displayName}  {level}/{row.node.maxLevel}`
	row.price.Text = if maxed then "MAX" else `🧬 {cost}`
	local affordable = not maxed and data.dna >= cost
	row.button.BackgroundColor3 = if affordable then Theme.colors.leaf else LOCKED_COLOR
end

function EvolutionPanel.create(
	parent: Instance,
	onBuy: (string) -> (),
	onClose: () -> ()
): EvolutionPanel
	local height = 92 + #EvolutionTree.nodes * ROW_HEIGHT
	local panel = Widgets.panel(parent, UDim2.fromOffset(540, height), Theme.colors.honey)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	local corner = panel:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 28)

	local balance = text(panel, "", 34, 20)
	local closeSize = UDim2.fromOffset(52, 52)
	local close = Widgets.button(panel, "X", closeSize, Theme.colors.berry, onClose)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -14, 0, 12)

	local rows: { Row } = {}
	for index, node in EvolutionTree.nodes do
		table.insert(rows, buildRow(panel, node, index, onBuy))
	end

	return {
		update = function(data)
			balance.Text = `🧬 {math.floor(data.dna)} DNA`
			for _, row in rows do
				updateRow(row, data)
			end
		end,
		destroy = function()
			panel:Destroy()
		end,
	}
end

return EvolutionPanel
