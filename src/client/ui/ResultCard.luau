--!strict
-- Resumen de la run: resultado, Size, forma, tiempo y mutaciones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Mutations = require(Shared.config.Mutations)
local Progression = require(Shared.logic.Progression)
local Payloads = require(Shared.net.Payloads)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local ResultCard = {}

local function line(parent: Instance, text: string, textSize: number, y: number)
	local label = Widgets.label(parent, text, textSize)
	label.Position = UDim2.fromOffset(16, y)
	label.Size = UDim2.new(1, -32, 0, textSize + 8)
	label.TextWrapped = true
end

-- Iconos con su nivel, en el orden del catálogo.
local function buildSummary(owned: { [string]: number }): string
	local entries = {}
	for _, mutation in Mutations.list do
		local level = owned[mutation.id]
		if level then
			table.insert(entries, `{mutation.icon}{level}`)
		end
	end
	return if #entries > 0 then table.concat(entries, "  ") else "No mutations"
end

function ResultCard.build(parent: Instance, result: Payloads.RunResult, onContinue: () -> ()): Frame
	local card = Widgets.panel(parent, UDim2.fromOffset(460, 420), Theme.colors.cream)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	local corner = card:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 32)

	local seconds = math.floor(result.elapsed)
	local form = Progression.formById(result.formId :: any).displayName
	line(card, if result.victory then "🏆 Victory!" else "💫 Squished!", 46, 12)
	line(card, `Size {result.size}`, 38, 76)
	line(card, `{form}  •  {string.format("%d:%02d", seconds // 60, seconds % 60)}`, 26, 128)
	line(card, buildSummary(result.owned), 28, 170)
	line(card, `+{result.dna} 🧬 DNA`, 40, 216)
	local home = if result.joinedTerrarium
		then "Your bug moved into the terrarium!"
		else "Your terrarium has stronger bugs"
	line(card, home, 20, 272)

	local size = UDim2.fromOffset(300, 68)
	local button = Widgets.button(card, "Back to garden", size, Theme.colors.leaf, onContinue)
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -18)
	return card
end

return ResultCard
