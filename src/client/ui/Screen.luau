--!strict
-- ScreenGui propio que se escala según el alto de la pantalla.

local Players = game:GetService("Players")

local Theme = require(script.Parent.Theme)

local Screen = {}

function Screen.create(name: string, displayOrder: number): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.DisplayOrder = displayOrder

	local scale = Instance.new("UIScale")
	scale.Parent = screen
	local camera = workspace.CurrentCamera :: Camera
	local function update()
		local ratio = camera.ViewportSize.Y / Theme.referenceHeight
		scale.Scale = math.clamp(ratio, Theme.minScale, Theme.maxScale)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	update()

	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screen
end

return Screen
