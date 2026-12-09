--!strict
-- Resumen de la run: resultado, Size, forma, tiempo y mutaciones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Mutations = require(Shared.config.Mutations)
local Store = require(Shared.config.Store)
local Progression = require(Shared.logic.Progression)
local Payloads = require(Shared.net.Payloads)
local Catalog = require(script.Parent.Parent.store.Catalog)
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

type Pitch = {
	item: Store.Item,
	caption: string,
}

-- Una sola invitación, la que tiene que ver con lo que acaba de pasar.
local function pitchFor(result: Payloads.RunResult): Pitch?
	if not result.joinedTerrarium and Catalog.canOffer(Store.bigTerrarium) then
		return { item = Store.bigTerrarium, caption = "🏡 Terrarium full? +4 homes" }
	end
	if not result.doubled and result.dna > 0 and Catalog.canOffer(Store.doubleDna) then
		return { item = Store.doubleDna, caption = `🧬 2x DNA: this was +{result.dna * 2}` }
	end
	return nil
end

local function addPitch(card: Frame, pitch: Pitch)
	local caption = `{pitch.caption}  •  {Catalog.priceText(pitch.item)}`
	local size = UDim2.fromOffset(420, 60)
	local button = Widgets.button(card, caption, size, Theme.colors.honey, function()
		Catalog.buy(pitch.item)
	end)
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.new(0.5, 0, 0, 310)
	local label = button:FindFirstChildOfClass("TextLabel") :: TextLabel
	label.TextSize = 23
end

function ResultCard.build(parent: Instance, result: Payloads.RunResult, onContinue: () -> ()): Frame
	local pitch = pitchFor(result)
	local height = if pitch then 480 else 420
	local card = Widgets.panel(parent, UDim2.fromOffset(460, height), Theme.colors.cream)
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
	local bonus = if result.doubled then " (2x!)" else ""
	line(card, `+{result.dna} 🧬 DNA{bonus}`, 40, 216)
	local home = if result.joinedTerrarium
		then "Your bug moved into the terrarium!"
		else "Your terrarium has stronger bugs"
	line(card, home, 20, 272)
	if pitch then
		addPitch(card, pitch)
	end

	local size = UDim2.fromOffset(300, 68)
	local button = Widgets.button(card, "Back to garden", size, Theme.colors.leaf, onContinue)
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -18)
	return card
end

return ResultCard
