--!strict
-- Piezas reutilizables de interfaz.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local Widgets = {}

local function decorate(target: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.4, 0)
	corner.Parent = target
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.colors.cocoa
	stroke.Thickness = 4
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

function Widgets.label(parent: Instance, text: string, textSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Theme.font
	label.Text = text
	label.TextSize = textSize
	label.TextColor3 = Theme.colors.cocoa
	label.Parent = parent
	return label
end

function Widgets.panel(parent: Instance, size: UDim2, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	decorate(frame)
	return frame
end

function Widgets.button(
	parent: Instance,
	text: string,
	size: UDim2,
	color: Color3,
	onActivated: () -> ()
): TextButton
	local button = Instance.new("TextButton")
	button.Size = size
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	button.Parent = parent
	decorate(button)
	local label = Widgets.label(button, text, 30)
	label.TextColor3 = Theme.colors.cream
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	button.Activated:Connect(onActivated)
	return button
end

-- Texto que sube y se desvanece ("+1").
function Widgets.floatingText(parent: Instance, text: string, position: UDim2)
	local label = Widgets.label(parent, text, 38)
	label.Size = UDim2.fromOffset(120, 50)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = position
	label.TextColor3 = Theme.colors.honey
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	local info = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(label, info, {
		Position = position - UDim2.fromOffset(0, 70),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	tween.Completed:Once(function()
		label:Destroy()
	end)
	tween:Play()
end

return Widgets
