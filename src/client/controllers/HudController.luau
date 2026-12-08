--!strict
-- HUD: botón de inicio en el hub; Size, "+1" y salida durante la run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Theme = require(script.Parent.Parent.ui.Theme)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local RunController = require(script.Parent.RunController)

local HudController = {}

HudController.name = "HudController"

type Hud = {
	screen: ScreenGui,
	startButton: TextButton,
	leaveButton: TextButton,
	badge: Frame,
	sizeLabel: TextLabel,
	badgeScale: UIScale,
}

local function addResponsiveScale(screen: ScreenGui)
	local scale = Instance.new("UIScale")
	scale.Parent = screen
	local camera = workspace.CurrentCamera :: Camera
	local function update()
		local ratio = camera.ViewportSize.Y / Theme.referenceHeight
		scale.Scale = math.clamp(ratio, Theme.minScale, Theme.maxScale)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	update()
end

local function createBadge(screen: ScreenGui): (Frame, TextLabel, UIScale)
	local badge = Widgets.panel(screen, UDim2.fromOffset(220, 62), Theme.colors.cream)
	badge.AnchorPoint = Vector2.new(0.5, 0)
	badge.Position = UDim2.new(0.5, 0, 0, 12)
	local label = Widgets.label(badge, "Size 0", 36)
	local scale = Instance.new("UIScale")
	scale.Parent = badge
	return badge, label, scale
end

local function createHud(): Hud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Hud"
	screen.ResetOnSpawn = false

	local size = UDim2.fromOffset(240, 70)
	local startButton =
		Widgets.button(screen, "Start Run", size, Theme.colors.leaf, RunController.requestStart)
	-- Arriba: abajo taparía al bicho en celular, entre el joystick y el salto.
	startButton.AnchorPoint = Vector2.new(0.5, 0)
	startButton.Position = UDim2.new(0.5, 0, 0, 14)

	local leaveSize = UDim2.fromOffset(130, 52)
	local leaveButton =
		Widgets.button(screen, "Leave", leaveSize, Theme.colors.berry, RunController.requestLeave)
	leaveButton.AnchorPoint = Vector2.new(1, 0)
	leaveButton.Position = UDim2.new(1, -16, 0, 16)

	local badge, sizeLabel, badgeScale = createBadge(screen)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	addResponsiveScale(screen)
	return {
		screen = screen,
		startButton = startButton,
		leaveButton = leaveButton,
		badge = badge,
		sizeLabel = sizeLabel,
		badgeScale = badgeScale,
	}
end

local function showState(hud: Hud, status: Payloads.RunStatus)
	hud.startButton.Visible = status == "hub"
	hud.leaveButton.Visible = status == "active"
	hud.badge.Visible = status == "active"
	if status ~= "active" then
		hud.sizeLabel.Text = "Size 0"
	end
end

local function showGain(hud: Hud, progress: Payloads.RunProgress)
	if progress.gained <= 0 then
		return
	end
	hud.sizeLabel.Text = `Size {progress.size}`
	hud.badgeScale.Scale = 1.25
	TweenService:Create(hud.badgeScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 })
		:Play()
	-- Variación horizontal para que varios "+1" seguidos no se tapen.
	local position = UDim2.new(0.5, math.random(-70, 70), 0.42, math.random(-20, 20))
	Widgets.floatingText(hud.screen, `+{progress.gained}`, position)
end

function HudController.start()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	local hud = createHud()
	showState(hud, RunController.get().status)
	RunController.stateChanged.connect(function(state)
		showState(hud, state.status)
	end)
	RunController.progressed.connect(function(progress)
		showGain(hud, progress)
	end)
end

return HudController
