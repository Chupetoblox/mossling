--!strict
-- Muestra lo que amenaza al bicho: avisos de embestida, golpes y escudo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local DangerEffects = require(script.Parent.Parent.view.DangerEffects)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

-- Aire entre el bicho y su burbuja de escudo.
local BUBBLE_MARGIN = 1.15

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
	local center, size = BugController.envelope()
	if not shielded or not center then
		if bubble then
			bubble:Destroy()
			bubble = nil
		end
		return
	end
	local part = bubble or DangerEffects.bubble()
	bubble = part
	part.Size = size * BUBBLE_MARGIN
	part.CFrame = center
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
