--!strict
-- Muestra los efectos de las mutaciones que el server ya resolvió.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local AttackEffects = require(script.Parent.Parent.view.AttackEffects)
local RunController = require(script.Parent.RunController)

local CombatController = {}

CombatController.name = "CombatController"

local pulseRadius = 0

local function show(effects: Payloads.CombatEffects)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if effects.pulsed and root then
		AttackEffects.pulse(root.Position, pulseRadius)
	end
end

function CombatController.init()
	ClientNet.listen(Remotes.combatEffects, show)
	RunController.buildChanged.connect(function(build)
		pulseRadius = build.pulseRadius
	end)
end

return CombatController
