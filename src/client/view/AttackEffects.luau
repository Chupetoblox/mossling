--!strict
-- Visuales de las mutaciones que actúan solas.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Props = require(script.Parent.Parent.world.Props)

local LIGHT = Color3.fromRGB(255, 244, 150)

local AttackEffects = {}

function AttackEffects.pulse(position: Vector3, radius: number)
	local ring = Props.ellipsoid(workspace, Vector3.new(2, 1, 2), CFrame.new(position), LIGHT)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.35
	ring.CastShadow = false
	local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goal = { Size = Vector3.new(radius * 2, radius * 0.5, radius * 2), Transparency = 1 }
	TweenService:Create(ring, info, goal):Play()
	Debris:AddItem(ring, 0.4)
end

return AttackEffects
