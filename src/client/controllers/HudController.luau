--!strict
-- HUD: botón de inicio en el hub; Size, "+1" y salida durante la run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local ComboBar = require(script.Parent.Parent.ui.ComboBar)
local FormGoalPanel = require(script.Parent.Parent.ui.FormGoalPanel)
local Screen = require(script.Parent.Parent.ui.Screen)
local Theme = require(script.Parent.Parent.ui.Theme)
local VitalsPanel = require(script.Parent.Parent.ui.VitalsPanel)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local LevelUpController = require(script.Parent.LevelUpController)
local MetamorphosisController = require(script.Parent.MetamorphosisController)
local ResultController = require(script.Parent.ResultController)
local RunController = require(script.Parent.RunController)

local HudController = {}

HudController.name = "HudController"

type Hud = {
	screen: ScreenGui,
	startButton: TextButton,
	leaveButton: TextButton,
	badge: Frame,
	sizeLabel: TextLabel,
	comboBar: ComboBar.ComboBar,
	formGoal: FormGoalPanel.FormGoalPanel,
	vitals: VitalsPanel.VitalsPanel,
	badgeScale: UIScale,
}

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
	local screen = Screen.create("Hud", 1)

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
	return {
		screen = screen,
		startButton = startButton,
		leaveButton = leaveButton,
		badge = badge,
		sizeLabel = sizeLabel,
		comboBar = ComboBar.create(screen),
		formGoal = FormGoalPanel.create(screen),
		vitals = VitalsPanel.create(screen),
		badgeScale = badgeScale,
	}
end

local function showState(hud: Hud, status: Payloads.RunStatus)
	hud.startButton.Visible = status == "hub"
	hud.leaveButton.Visible = status == "active"
	hud.badge.Visible = status == "active"
	hud.comboBar.setVisible(status == "active")
	hud.formGoal.setVisible(status == "active")
	hud.vitals.setVisible(status == "active")
	if status ~= "active" then
		hud.sizeLabel.Text = "Size 0"
	end
end

local function showGain(hud: Hud, progress: Payloads.RunProgress)
	hud.comboBar.set(progress.combo, progress.multiplier, progress.comboSeconds)
	if progress.gained <= 0 then
		return
	end
	hud.sizeLabel.Text = `Size {progress.size}`
	hud.formGoal.set(progress.size)
	hud.badgeScale.Scale = 1.25
	TweenService:Create(hud.badgeScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 })
		:Play()
	-- Variación horizontal para que varios "+1" seguidos no se tapen.
	local position = UDim2.new(0.5, math.random(-70, 70), 0.42, math.random(-20, 20))
	local text = `+{progress.gained}`
	if progress.multiplier > 1 then
		text ..= ` x{progress.multiplier}`
	end
	Widgets.floatingText(hud.screen, text, position)
end

function HudController.start()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	-- La lista de jugadores taparía el botón de salida.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	local hud = createHud()
	showState(hud, RunController.get().status)
	RunController.stateChanged.connect(function(state)
		showState(hud, state.status)
	end)
	-- El HUD se esconde con las cartas, la cinemática y el resultado.
	local cards, cinematic, result = false, false, false
	local function refreshVisibility()
		hud.screen.Enabled = not cards and not cinematic and not result
	end
	LevelUpController.openChanged.connect(function(open)
		cards = open
		refreshVisibility()
	end)
	MetamorphosisController.playingChanged.connect(function(playing)
		cinematic = playing
		refreshVisibility()
		if not playing and RunController.get().status == "active" then
			hud.formGoal.celebrate()
		end
	end)
	ResultController.openChanged.connect(function(open)
		result = open
		refreshVisibility()
	end)
	RunController.vitalsChanged.connect(hud.vitals.update)
	RunController.progressed.connect(function(progress)
		showGain(hud, progress)
	end)
end

return HudController
