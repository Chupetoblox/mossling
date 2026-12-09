--!strict
-- Tarjeta del hub: ADN acumulado, ritmo del terrario y acceso al árbol.

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type DnaPanel = {
	set: (dna: number, perMinute: number, canEvolve: boolean) -> (),
	setVisible: (visible: boolean) -> (),
}

local DnaPanel = {}

local function line(parent: Instance, textSize: number, y: number): TextLabel
	local label = Widgets.label(parent, "", textSize)
	label.Position = UDim2.fromOffset(0, y)
	label.Size = UDim2.new(1, 0, 0, textSize + 4)
	return label
end

function DnaPanel.create(parent: Instance, onEvolve: () -> ()): DnaPanel
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, 16, 0.42, 0)
	holder.Size = UDim2.fromOffset(190, 176)
	holder.Parent = parent

	local card = Widgets.panel(holder, UDim2.fromOffset(190, 96), Theme.colors.cream)
	local amount = line(card, 36, 14)
	local rate = line(card, 20, 60)

	local size = UDim2.fromOffset(190, 64)
	local button = Widgets.button(holder, "Evolve", size, Theme.colors.honey, onEvolve)
	button.Position = UDim2.fromOffset(0, 112)
	local caption = button:FindFirstChildOfClass("TextLabel") :: TextLabel

	return {
		set = function(dna, perMinute, canEvolve)
			amount.Text = `🧬 {math.floor(dna)}`
			rate.Text = if perMinute > 0
				then `+{string.format("%.1f", perMinute)} / min`
				else "Finish a run!"
			caption.Text = if canEvolve then "Evolve ✨" else "Evolve"
		end,
		setVisible = function(visible)
			holder.Visible = visible
		end,
	}
end

return DnaPanel
