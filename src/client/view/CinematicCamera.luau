--!strict
-- Cámara de la metamorfosis: se acerca de frente, se aleja en la revelación y vuelve.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local BINDING = "CinematicCamera"
local BLEND_SECONDS = 0.35

local CinematicCamera = {}

local previous: CFrame? = nil

local function smooth(alpha: number): number
	return TweenService:GetValue(
		math.clamp(alpha, 0, 1),
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut
	)
end

-- Órbita alrededor del bicho, mirando su cara (el frente es -Z).
local function orbit(base: CFrame, scale: number, time: number, reveal: number): CFrame
	local pushIn = smooth(time / reveal)
	local pullOut = smooth((time - reveal) / 0.35)
	local distance = (13 - 4 * pushIn + 3 * pullOut) * scale
	local angle = math.rad(70 - 52 * smooth(time / (reveal + 1.4)))
	local focus = base.Position + Vector3.new(0, 1.6 * scale, 0)
	local direction = base:VectorToWorldSpace(Vector3.new(math.sin(angle), 0.42, -math.cos(angle)))
	return CFrame.lookAt(focus + direction.Unit * distance, focus)
end

function CinematicCamera.play(anchor: () -> (CFrame?, number), duration: number, reveal: number)
	local camera = workspace.CurrentCamera :: Camera
	local original = camera.CFrame
	previous = original
	camera.CameraType = Enum.CameraType.Scriptable
	local time = 0
	local priority = Enum.RenderPriority.Camera.Value + 1
	RunService:BindToRenderStep(BINDING, priority, function(dt)
		time += dt
		local base, scale = anchor()
		if base then
			local weight = smooth(time / BLEND_SECONDS) * smooth((duration - time) / BLEND_SECONDS)
			camera.CFrame = original:Lerp(orbit(base, scale, time, reveal), weight)
		end
	end)
end

function CinematicCamera.stop()
	if not previous then
		return
	end
	RunService:UnbindFromRenderStep(BINDING)
	local camera = workspace.CurrentCamera :: Camera
	camera.CFrame = previous
	camera.CameraType = Enum.CameraType.Custom
	previous = nil
end

return CinematicCamera
