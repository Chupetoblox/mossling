--!strict
-- Nombre del bioma que aparece al aterrizar en la arena.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Screen = require(script.Parent.Screen)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local HOLD_SECONDS = 1.1
local FADE_SECONDS = 0.35

local ArrivalTitle = {}

local function line(parent: Instance, text: string, size: number, y: number, color: Color3)
	local label = Widgets.label(parent, text, size)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.new(1, 0, 0, size + 10)
	label.TextColor3 = color
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	local pop = Instance.new("UIScale")
	pop.Scale = 0.2
	pop.Parent = label
	local appear = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(pop, appear, { Scale = 1 }):Play()
	local fade = TweenInfo.new(
		FADE_SECONDS,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.In,
		0,
		false,
		HOLD_SECONDS
	)
	TweenService:Create(label, fade, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
end

function ArrivalTitle.show(biomeName: string)
	local screen = Screen.create("ArrivalTitle", 6)
	line(screen, biomeName, 64, 0.27, Theme.colors.cream)
	line(screen, "Eat. Grow. Evolve!", 34, 0.37, Theme.colors.honey)
	Debris:AddItem(screen, HOLD_SECONDS + FADE_SECONDS + 0.3)
end

return ArrivalTitle
