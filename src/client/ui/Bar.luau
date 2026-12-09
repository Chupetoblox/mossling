--!strict
-- Barra redondeada con relleno animado y texto encima.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type Bar = {
	frame: Frame,
	set: (fraction: number, text: string) -> (),
	-- Segunda capa sobre el relleno (por ejemplo el escudo).
	setOverlay: (fraction: number) -> (),
}

local Bar = {}

local function layer(parent: Instance, color: Color3): Frame
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = fill
	return fill
end

local function resize(fill: Frame, fraction: number)
	local clamped = math.clamp(fraction, 0, 1)
	fill.Visible = clamped > 0
	TweenService:Create(fill, TweenInfo.new(0.2), { Size = UDim2.fromScale(clamped, 1) }):Play()
end

function Bar.create(parent: Instance, size: UDim2, color: Color3): Bar
	local track = Widgets.panel(parent, size, Theme.colors.cocoa)
	local fill = layer(track, color)
	local overlay = layer(track, Color3.fromRGB(150, 214, 255))
	overlay.BackgroundTransparency = 0.25
	overlay.Visible = false
	local label = Widgets.label(track, "", size.Y.Offset - 6)
	label.ZIndex = 2
	label.TextColor3 = Theme.colors.cream
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0

	return {
		frame = track,
		set = function(fraction: number, text: string)
			resize(fill, fraction)
			label.Text = text
		end,
		setOverlay = function(fraction: number)
			resize(overlay, fraction)
		end,
	}
end

return Bar
