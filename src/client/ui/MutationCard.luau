--!strict
-- Carta de mutación: icono, nombre, nivel y efecto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Mutations = require(Shared.config.Mutations)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local MutationCard = {}

MutationCard.size = UDim2.fromOffset(230, 300)

local function find(id: string): Mutations.Mutation
	for _, mutation in Mutations.list do
		if mutation.id == id then
			return mutation
		end
	end
	error(`unknown mutation {id}`)
end

local function line(parent: Instance, text: string, textSize: number, y: number, height: number)
	local label = Widgets.label(parent, text, textSize)
	label.Position = UDim2.fromOffset(12, y)
	label.Size = UDim2.new(1, -24, 0, height)
	label.TextWrapped = true
end

-- Puntos llenos = nivel que quedaría al elegirla.
local function levelPips(parent: Instance, level: number)
	for index = 1, Mutations.maxLevel do
		local color = if index <= level then Theme.colors.honey else Theme.colors.cream
		local pip = Widgets.panel(parent, UDim2.fromOffset(26, 26), color)
		pip.AnchorPoint = Vector2.new(0.5, 0)
		local offset = (index - (Mutations.maxLevel + 1) / 2) * 36
		pip.Position = UDim2.new(0.5, offset, 0, 176)
	end
end

function MutationCard.build(
	parent: Instance,
	id: string,
	nextLevel: number,
	onPick: () -> ()
): TextButton
	local mutation = find(id)
	local card = Widgets.button(parent, "", MutationCard.size, Theme.colors.cream, onPick)
	-- El redondeo relativo de los botones deforma una carta alta.
	local corner = card:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 28)
	line(card, mutation.icon, 72, 14, 88)
	line(card, mutation.displayName, 30, 108, 60)
	levelPips(card, nextLevel)
	line(card, mutation.description, 22, 212, 76)
	return card
end

return MutationCard
