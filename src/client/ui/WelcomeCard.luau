--!strict
-- Aviso de lo que el terrario juntó mientras el jugador no estaba.

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local WelcomeCard = {}

local function line(parent: Instance, text: string, textSize: number, y: number)
	local label = Widgets.label(parent, text, textSize)
	label.Position = UDim2.fromOffset(0, y)
	label.Size = UDim2.new(1, 0, 0, textSize + 8)
end

function WelcomeCard.build(parent: Instance, dna: number, onClose: () -> ()): Frame
	local card = Widgets.panel(parent, UDim2.fromOffset(420, 280), Theme.colors.cream)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	local corner = card:FindFirstChildOfClass("UICorner") :: UICorner
	corner.CornerRadius = UDim.new(0, 28)
	line(card, "Welcome back!", 38, 20)
	line(card, "Your terrarium made", 24, 82)
	line(card, `+{math.floor(dna)} 🧬`, 52, 120)
	local size = UDim2.fromOffset(220, 62)
	local button = Widgets.button(card, "Nice!", size, Theme.colors.leaf, onClose)
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -20)
	return card
end

return WelcomeCard
