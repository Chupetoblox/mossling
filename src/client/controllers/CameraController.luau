--!strict
-- Cámara en tercera persona que se aleja a medida que el bicho crece.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Progression = require(Shared.logic.Progression)
local Payloads = require(Shared.net.Payloads)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

local BASE_DISTANCE = 17
local DISTANCE_PER_SCALE = 11
local HUB_MIN_DISTANCE = 12
local HUB_MAX_DISTANCE = 34
-- Fracción de la altura del bicho que sube la mira: los altos quedan bajo el HUD.
local LIFT_PER_HEIGHT = 0.55
-- Cuánto se apaga el temblor por segundo.
local SHAKE_FADE = 4
local SHAKE_HURT = 0.7
local SHAKE_LANDING = 1.1
local SHAKE_BOSS_HIT = 2

local CameraController = {}

CameraController.name = "CameraController"

local player = Players.LocalPlayer
local distance = BASE_DISTANCE
local trauma = 0
local bossHits = 0
local bossMode = "move"

function CameraController.shake(strength: number)
	trauma = math.max(trauma, strength)
end

local function jitter(dt: number): Vector3
	trauma = math.max(trauma - trauma * SHAKE_FADE * dt - dt * 0.2, 0)
	local time = os.clock() * 38
	return Vector3.new(math.noise(time, 0), math.noise(0, time), 0) * trauma * 2
end

-- Tiembla al recibir daño, cuando el jefe cae y al golpearlo.
local function onVitals(vitals: Payloads.RunVitals)
	if vitals.hurt then
		CameraController.shake(SHAKE_HURT)
	end
	local boss = vitals.boss
	if not boss then
		return
	end
	if boss.hits > bossHits then
		CameraController.shake(SHAKE_BOSS_HIT)
	elseif bossMode == "leap" and boss.mode ~= "leap" then
		CameraController.shake(SHAKE_LANDING)
	end
	bossHits, bossMode = boss.hits, boss.mode
end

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

local function targetDistance(scale: number): number
	return BASE_DISTANCE + (scale - 1) * DISTANCE_PER_SCALE
end

-- Distancia y altura de mira (desde el suelo) con las que va a quedar la cámara.
function CameraController.framing(): (number, number)
	local scale = currentScale()
	local ground = CharacterConfig.hitboxSize.Y / 2 + CharacterConfig.hipHeight
	return targetDistance(scale), ground + lift(scale)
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
	humanoid.CameraOffset = Vector3.new(0, lift(scale), 0) + jitter(dt)
	if RunController.get().status ~= "active" then
		setZoomRange(HUB_MIN_DISTANCE, HUB_MAX_DISTANCE)
		return
	end
	local target = targetDistance(scale)
	distance += (target - distance) * math.min(dt * 3, 1)
	setZoomRange(distance, distance)
end

function CameraController.start()
	RunController.stateChanged.connect(function(state)
		if state.status == "active" then
			distance = BASE_DISTANCE
			bossHits, bossMode, trauma = 0, "move", 0
		end
	end)
	RunController.vitalsChanged.connect(onVitals)
	RunService:BindToRenderStep("GrowthCamera", Enum.RenderPriority.Camera.Value - 1, update)
end

return CameraController
