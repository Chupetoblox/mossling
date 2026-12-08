--!strict
-- Muestra lo que amenaza al bicho: avisos de embestida, golpes y escudo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local DangerEffects = require(script.Parent.Parent.view.DangerEffects)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

local DangerController = {}

DangerController.name = "DangerController"

local shielded = false
local bubble: Part? = nil

local function showTelegraphs(effects: Payloads.CombatEffects)
	local state = RunController.get()
	if state.status ~= "active" then
		return
	end
	for _, warning in effects.telegraphs do
		local position = state.origin + Vector3.new(warning.x, 0.3, warning.z)
		DangerEffects.telegraph(position, warning.radius, warning.seconds)
	end
end

local function followBubble()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local _, scale = BugController.anchor()
	if not shielded or not root then
		if bubble then
			bubble:Destroy()
			bubble = nil
		end
		return
	end
	local part = bubble or DangerEffects.bubble()
	bubble = part
	part.Size = Vector3.new(4.6, 4.2, 5.4) * scale
	part.CFrame = root.CFrame * CFrame.new(0, 0.5 * (scale - 1), 0.2)
end

function DangerController.init()
	ClientNet.listen(Remotes.combatEffects, showTelegraphs)
	RunController.vitalsChanged.connect(function(vitals)
		shielded = vitals.shield > 0
		if vitals.hurt then
			DangerEffects.hurtFlash()
		end
	end)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			shielded = false
		end
	end)
end

function DangerController.start()
	RunService.Heartbeat:Connect(followBubble)
end

return DangerController
