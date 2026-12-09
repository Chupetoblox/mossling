--!strict
-- Embestida: barra espaciadora, botón A del mando o el botón en pantalla.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared.config.Audio)
local Run = require(Shared.config.Run)
local Payloads = require(Shared.net.Payloads)
local Screen = require(script.Parent.Parent.ui.Screen)
local Theme = require(script.Parent.Parent.ui.Theme)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local DashTrail = require(script.Parent.Parent.view.DashTrail)
local Effects = require(script.Parent.Parent.view.Effects)
local Sounds = require(script.Parent.Parent.view.Sounds)
local EntryController = require(script.Parent.EntryController)
local LevelUpController = require(script.Parent.LevelUpController)
local MetamorphosisController = require(script.Parent.MetamorphosisController)
local ResultController = require(script.Parent.ResultController)
local ReviveController = require(script.Parent.ReviveController)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

local AbilityController = {}

AbilityController.name = "AbilityController"

local player = Players.LocalPlayer
local cooldown = Run.dash.cooldownSeconds
local readyAt = 0
local button: TextButton? = nil
local screen: ScreenGui? = nil

local function body(): (Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return humanoid, root
end

local function push(root: BasePart, direction: Vector3)
	local mover = Instance.new("LinearVelocity")
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	mover.Attachment0 = attachment
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	mover.PrimaryTangentAxis = Vector3.xAxis
	mover.SecondaryTangentAxis = Vector3.zAxis
	mover.PlaneVelocity = Vector2.new(direction.X, direction.Z).Unit * Run.dash.speed
	mover.MaxForce = 100000
	mover.Parent = root
	task.delay(Run.dash.seconds, function()
		mover:Destroy()
		attachment:Destroy()
	end)
end

local function dash()
	local humanoid, root = body()
	local active = RunController.get().status == "active"
	if not active or os.clock() < readyAt or not humanoid or not root then
		return
	end
	-- Sin movimiento no hay impulso (por ejemplo, durante la pausa de cartas).
	if humanoid.WalkSpeed <= 0 then
		return
	end
	readyAt = os.clock() + cooldown
	local direction = if humanoid.MoveDirection.Magnitude > 0.1
		then humanoid.MoveDirection
		else root.CFrame.LookVector
	push(root, direction)
	RunController.requestDash()
	Effects.munch(root.Position)
	local _, scale = BugController.anchor()
	DashTrail.play(root, scale)
	Sounds.play(Audio.dash)
end

local function refreshButton()
	local target = button
	if target then
		target.Visible = RunController.get().status == "active"
		target.BackgroundTransparency = if os.clock() < readyAt then 0.6 else 0
	end
end

local function createButton(): TextButton
	local gui = Screen.create("Abilities", 2)
	screen = gui
	local size = UDim2.fromOffset(120, 120)
	-- El clic llega por la acción de entrada, no por este botón.
	local created = Widgets.button(gui, "Dash", size, Theme.colors.leaf, function() end)
	created.AnchorPoint = Vector2.new(1, 1)
	created.Position = UDim2.new(1, -40, 1, -40)
	created.Visible = false
	return created
end

local function bind(action: InputAction, properties: { [string]: any })
	local binding = Instance.new("InputBinding")
	for name, value in properties do
		(binding :: any)[name] = value
	end
	binding.Parent = action
end

local function createInput(touchButton: GuiButton)
	local context = Instance.new("InputContext")
	context.Name = "DashInput"
	local action = Instance.new("InputAction")
	action.Name = "Dash"
	action.Parent = context
	bind(action, { KeyCode = Enum.KeyCode.Space })
	bind(action, { KeyCode = Enum.KeyCode.ButtonA })
	bind(action, { UIButton = touchButton })
	action.Pressed:Connect(dash)
	context.Parent = player:WaitForChild("PlayerGui")
end

function AbilityController.init()
	RunController.buildChanged.connect(function(build: Payloads.RunBuild)
		cooldown = build.dashCooldown
	end)
	-- El botón se esconde con las cartas, la cinemática y el resumen.
	local cards, cinematic, result, entering, downed = false, false, false, false, false
	local function refreshScreen()
		if screen then
			screen.Enabled = not cards
				and not cinematic
				and not result
				and not entering
				and not downed
		end
	end
	LevelUpController.openChanged.connect(function(open)
		cards = open
		refreshScreen()
	end)
	MetamorphosisController.playingChanged.connect(function(playing)
		cinematic = playing
		refreshScreen()
	end)
	EntryController.playingChanged.connect(function(value)
		entering = value
		refreshScreen()
	end)
	ReviveController.openChanged.connect(function(open)
		downed = open
		refreshScreen()
	end)
	ResultController.openChanged.connect(function(open)
		result = open
		refreshScreen()
	end)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			cooldown, readyAt = Run.dash.cooldownSeconds, 0
		end
	end)
end

function AbilityController.start()
	local created = createButton()
	button = created
	createInput(created)
	RunService.Heartbeat:Connect(refreshButton)
end

return AbilityController
