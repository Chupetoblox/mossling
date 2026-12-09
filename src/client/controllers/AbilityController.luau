--!strict
-- Alas: impulso (botón, Q o Shift) y planeo manteniendo el salto.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Run = require(Shared.config.Run)
local Payloads = require(Shared.net.Payloads)
local Screen = require(script.Parent.Parent.ui.Screen)
local Theme = require(script.Parent.Parent.ui.Theme)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local MetamorphosisController = require(script.Parent.MetamorphosisController)
local ResultController = require(script.Parent.ResultController)
local RunController = require(script.Parent.RunController)

local AbilityController = {}

AbilityController.name = "AbilityController"

local player = Players.LocalPlayer
local dashCooldown = 0
local glideFallSpeed = 0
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

local function dash()
	local humanoid, root = body()
	if dashCooldown <= 0 or os.clock() < readyAt or not humanoid or not root then
		return
	end
	-- Sin movimiento no hay impulso (por ejemplo, durante la pausa de cartas).
	if humanoid.WalkSpeed <= 0 then
		return
	end
	readyAt = os.clock() + dashCooldown
	local direction = if humanoid.MoveDirection.Magnitude > 0.1
		then humanoid.MoveDirection
		else root.CFrame.LookVector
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

local function glide()
	local humanoid, root = body()
	if glideFallSpeed <= 0 or not humanoid or not root or not humanoid.Jump then
		return
	end
	local velocity = root.AssemblyLinearVelocity
	if velocity.Y < -glideFallSpeed then
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, -glideFallSpeed, velocity.Z)
	end
end

local function refreshButton()
	local target = button
	if target then
		target.Visible = dashCooldown > 0 and RunController.get().status == "active"
		target.BackgroundTransparency = if os.clock() < readyAt then 0.6 else 0
	end
end

local function apply(build: Payloads.RunBuild)
	dashCooldown = build.dashCooldown
	glideFallSpeed = build.glideFallSpeed
end

function AbilityController.init()
	RunController.buildChanged.connect(apply)
	-- El botón se esconde durante la cinemática y en el resumen.
	local cinematic, result = false, false
	local function refreshScreen()
		if screen then
			screen.Enabled = not cinematic and not result
		end
	end
	MetamorphosisController.playingChanged.connect(function(playing)
		cinematic = playing
		refreshScreen()
	end)
	ResultController.openChanged.connect(function(open)
		result = open
		refreshScreen()
	end)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			dashCooldown, glideFallSpeed, readyAt = 0, 0, 0
		end
	end)
end

function AbilityController.start()
	local gui = Screen.create("Abilities", 2)
	screen = gui
	local size = UDim2.fromOffset(110, 110)
	local created = Widgets.button(gui, "Dash", size, Theme.colors.leaf, dash)
	-- Encima del botón de salto táctil.
	created.AnchorPoint = Vector2.new(1, 1)
	created.Position = UDim2.new(1, -40, 1, -200)
	created.Visible = false
	button = created

	UserInputService.InputBegan:Connect(function(input, processed)
		local key = input.KeyCode
		if not processed and (key == Enum.KeyCode.Q or key == Enum.KeyCode.LeftShift) then
			dash()
		end
	end)
	RunService.Heartbeat:Connect(function()
		glide()
		refreshButton()
	end)
end

return AbilityController
