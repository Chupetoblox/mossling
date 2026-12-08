--!strict
-- Cámara en tercera persona que se aleja a medida que el bicho crece.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Progression = require(Shared.logic.Progression)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

local BASE_DISTANCE = 17
local DISTANCE_PER_SCALE = 11
local HUB_MIN_DISTANCE = 12
local HUB_MAX_DISTANCE = 34
-- Fracción de la altura del bicho que sube la mira: los altos quedan bajo el HUD.
local LIFT_PER_HEIGHT = 0.55

local CameraController = {}

CameraController.name = "CameraController"

local player = Players.LocalPlayer
local distance = BASE_DISTANCE

local function setZoomRange(minimum: number, maximum: number)
	-- El orden evita un rango invertido, que el motor rechaza.
	if minimum > player.CameraMaxZoomDistance then
		player.CameraMaxZoomDistance = maximum
		player.CameraMinZoomDistance = minimum
	else
		player.CameraMinZoomDistance = minimum
		player.CameraMaxZoomDistance = maximum
	end
end

local function currentScale(): number
	local character = player.Character
	local size = character and character:GetAttribute(CharacterConfig.sizeAttribute)
	local form = character and character:GetAttribute(CharacterConfig.formAttribute)
	local total = if type(size) == "number" then size else 0
	return Progression.bodyScale(total, form :: any)
end

local function lift(scale: number): number
	local _, size = BugController.envelope()
	return math.max(0.6 + scale * 0.9, size.Y * LIFT_PER_HEIGHT)
end

local function update(dt: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local camera = workspace.CurrentCamera
	if camera and camera.CameraSubject ~= humanoid then
		camera.CameraSubject = humanoid
	end
	local scale = currentScale()
	humanoid.CameraOffset = Vector3.new(0, lift(scale), 0)
	if RunController.get().status ~= "active" then
		setZoomRange(HUB_MIN_DISTANCE, HUB_MAX_DISTANCE)
		return
	end
	local target = BASE_DISTANCE + (scale - 1) * DISTANCE_PER_SCALE
	distance += (target - distance) * math.min(dt * 3, 1)
	setZoomRange(distance, distance)
end

function CameraController.start()
	RunController.stateChanged.connect(function(state)
		if state.status == "active" then
			distance = BASE_DISTANCE
		end
	end)
	RunService:BindToRenderStep("GrowthCamera", Enum.RenderPriority.Camera.Value - 1, update)
end

return CameraController
