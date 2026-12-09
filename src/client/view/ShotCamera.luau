--!strict
-- Cámara guiada por una función del tiempo, para las tomas de entrada.

local RunService = game:GetService("RunService")

local BINDING = "ShotCamera"

local ShotCamera = {}

function ShotCamera.stop()
	RunService:UnbindFromRenderStep(BINDING)
	local camera = workspace.CurrentCamera :: Camera
	camera.CameraType = Enum.CameraType.Custom
end

function ShotCamera.play(shot: (time: number) -> CFrame)
	RunService:UnbindFromRenderStep(BINDING)
	local camera = workspace.CurrentCamera :: Camera
	camera.CameraType = Enum.CameraType.Scriptable
	local time = 0
	RunService:BindToRenderStep(BINDING, Enum.RenderPriority.Camera.Value + 1, function(dt)
		time += dt
		camera.CFrame = shot(time)
	end)
end

return ShotCamera
