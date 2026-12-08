--!strict
-- Barra de nivel bajo el contador de Size.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type XpBar = {
	set: (level: number, fraction: number) -> (),
	setVisible: (visible: boolean) -> (),
}

local XpBar = {}

function XpBar.create(parent: Instance): XpBar
	local track = Widgets.panel(parent, UDim2.fromOffset(300, 28), Theme.colors.cream)
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 84)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Theme.colors.honey
	fill.BorderSizePixel = 0
	fill.Parent = track
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.4, 0)
	corner.Parent = fill

	local label = Widgets.label(track, "Lv 1", 20)
	label.ZIndex = 2

	return {
		set = function(level: number, fraction: number)
			label.Text = `Lv {level}`
			local goal = { Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1) }
			TweenService:Create(fill, TweenInfo.new(0.2), goal):Play()
		end,
		setVisible = function(visible: boolean)
			track.Visible = visible
			if not visible then
				label.Text = "Lv 1"
				fill.Size = UDim2.fromScale(0, 1)
			end
		end,
	}
end

return XpBar
