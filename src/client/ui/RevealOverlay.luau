--!strict
-- Franjas de cine, destello y título de la forma nueva.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local BAR_HEIGHT = 0.11

export type RevealOverlay = {
	reveal: (formName: string) -> (),
	closeBars: () -> (),
	destroy: () -> (),
}

local RevealOverlay = {}

local function tween(
	target: Instance,
	seconds: number,
	goal: { [string]: any },
	style: Enum.EasingStyle?
)
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(target, info, goal):Play()
end

local function frame(parent: Instance, size: UDim2, color: Color3): Frame
	local result = Instance.new("Frame")
	result.Size = size
	result.BackgroundColor3 = color
	result.BorderSizePixel = 0
	result.Parent = parent
	return result
end

local function bar(parent: Instance, atBottom: boolean): Frame
	local result = frame(parent, UDim2.fromScale(1, 0), Theme.colors.cocoa)
	result.AnchorPoint = Vector2.new(0, if atBottom then 1 else 0)
	result.Position = UDim2.fromScale(0, if atBottom then 1 else 0)
	tween(result, 0.45, { Size = UDim2.fromScale(1, BAR_HEIGHT) })
	return result
end

-- Texto escalado con la pantalla que entra con rebote.
local function title(parent: Instance, text: string, y: number, height: number, color: Color3)
	local label = Widgets.label(parent, text, 40)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0.8, height)
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	local scale = Instance.new("UIScale")
	scale.Scale = 0.2
	scale.Parent = label
	tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end

function RevealOverlay.create(): RevealOverlay
	local screen = Instance.new("ScreenGui")
	screen.Name = "Metamorphosis"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 10
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local top, bottom = bar(screen, false), bar(screen, true)

	local function reveal(formName: string)
		local flash = frame(screen, UDim2.fromScale(1, 1), Color3.fromRGB(255, 250, 230))
		tween(flash, 0.6, { BackgroundTransparency = 1 })
		title(screen, "METAMORPHOSIS!", 0.2, 0.13, Theme.colors.honey)
		title(screen, formName, 0.8, 0.1, Theme.colors.cream)
	end

	local function closeBars()
		tween(top, 0.35, { Size = UDim2.fromScale(1, 0) })
		tween(bottom, 0.35, { Size = UDim2.fromScale(1, 0) })
	end

	return {
		reveal = reveal,
		closeBars = closeBars,
		destroy = function()
			screen:Destroy()
		end,
	}
end

return RevealOverlay
