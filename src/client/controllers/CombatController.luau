--!strict
-- Muestra los ataques que el server ya resolvió.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local AttackEffects = require(script.Parent.Parent.view.AttackEffects)
local EntityController = require(script.Parent.EntityController)
local MetamorphosisController = require(script.Parent.MetamorphosisController)
local RunController = require(script.Parent.RunController)

local CombatController = {}

CombatController.name = "CombatController"

local venomRadius = 0
local pulseRadius = 0
local aura: Part? = nil
local cinematic = false

local function bugPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.Position
end

local function show(effects: Payloads.CombatEffects)
	local origin = bugPosition()
	if not origin then
		return
	end
	if effects.pulsed then
		AttackEffects.pulse(origin, pulseRadius)
	end
	for _, id in effects.shots do
		local target = EntityController.positionOf(id)
		if target then
			AttackEffects.shot(origin, target + Vector3.new(0, 1, 0))
		end
	end
end

local function followAura()
	local origin = bugPosition()
	if venomRadius <= 0 or not origin or cinematic then
		if aura then
			aura:Destroy()
			aura = nil
		end
		return
	end
	local disc = aura or AttackEffects.aura()
	aura = disc
	local breathe = 1 + math.sin(os.clock() * 3) * 0.05
	disc.Size = Vector3.new(venomRadius * 2, 1.2, venomRadius * 2) * breathe
	disc.CFrame = CFrame.new(origin - Vector3.new(0, 1.4, 0))
end

function CombatController.init()
	ClientNet.listen(Remotes.combatEffects, show)
	MetamorphosisController.playingChanged.connect(function(playing)
		cinematic = playing
	end)
	RunController.buildChanged.connect(function(build)
		venomRadius, pulseRadius = build.venomRadius, build.pulseRadius
	end)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			venomRadius, pulseRadius = 0, 0
		end
	end)
end

function CombatController.start()
	RunService.Heartbeat:Connect(followAura)
end

return CombatController
