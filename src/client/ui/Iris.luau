--!strict
-- Transición circular: una hoja redonda tapa la pantalla y se vuelve a abrir.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local CLOSE_SECONDS = 0.35
local OPEN_SECONDS = 0.45

local Iris = {}

local circle: Frame? = nil
local tween: Tween? = nil

local function create(): Frame
	local screen = Instance.new("ScreenGui")
	screen.Name = "Iris"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 20
	screen.ScreenInsets = Enum.ScreenInsets.None
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(0, 0)
	frame.BackgroundColor3 = Theme.colors.leaf
	frame.BorderSizePixel = 0
	frame.Visible = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.colors.cream
	stroke.Thickness = 10
	stroke.Parent = frame
	frame.Parent = screen
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return frame
end

local function target(): Frame
	local frame = circle or create()
	circle = frame
	if tween then
		tween:Cancel()
		tween = nil
	end
	return frame
end

-- Diámetro que cubre las esquinas.
local function covering(): UDim2
	local viewport = (workspace.CurrentCamera :: Camera).ViewportSize
	local diameter = viewport.Magnitude * 1.15
	return UDim2.fromOffset(diameter, diameter)
end

local function animate(frame: Frame, size: UDim2, seconds: number, style: Enum.EasingDirection)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, style)
	local current = TweenService:Create(frame, info, { Size = size })
	tween = current
	current:Play()
	return current
end

-- Cierra y espera a que la pantalla quede tapada.
function Iris.close()
	local frame = target()
	frame.Visible = true
	animate(frame, covering(), CLOSE_SECONDS, Enum.EasingDirection.In)
	task.wait(CLOSE_SECONDS)
end

function Iris.cover()
	local frame = target()
	frame.Size = covering()
	frame.Visible = true
end

function Iris.open()
	local frame = target()
	if not frame.Visible then
		return
	end
	local current = animate(frame, UDim2.fromOffset(0, 0), OPEN_SECONDS, Enum.EasingDirection.Out)
	current.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			frame.Visible = false
		end
	end)
end

return Iris
