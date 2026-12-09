--!strict
-- "Poof" de polen y chispas. Reutiliza un emisor por ráfaga.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Props = require(script.Parent.Parent.world.Props)

local Effects = {}

local function burst(position: Vector3, color: Color3, count: number, speed: number)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = position

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 0.7
	emitter.Size = NumberSequence.new(1.1, 0)
	emitter.Lifetime = NumberRange.new(0.3, 0.6)
	emitter.Speed = NumberRange.new(speed * 0.5, speed)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 4
	emitter.Rate = 0
	emitter.Parent = anchor
	anchor.Parent = workspace
	emitter:Emit(count)
	Debris:AddItem(anchor, 1)
end

function Effects.poof(position: Vector3)
	burst(position, Color3.fromRGB(255, 214, 140), 24, 18)
end

-- Estallido de la metamorfosis.
function Effects.celebrate(position: Vector3)
	burst(position, Color3.fromRGB(255, 236, 150), 60, 34)
	burst(position, Color3.fromRGB(255, 130, 130), 30, 22)
end

-- Onda de choque plana que se abre desde el suelo y se desvanece.
function Effects.shockwave(position: Vector3, radius: number)
	local color = Color3.fromRGB(255, 244, 190)
	local ring = Props.ellipsoid(workspace, Vector3.new(2, 0.4, 2), CFrame.new(position), color)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.55
	ring.CastShadow = false
	local info = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goal = { Size = Vector3.new(radius * 2, 0.4, radius * 2), Transparency = 1 }
	TweenService:Create(ring, info, goal):Play()
	Debris:AddItem(ring, 0.6)
end

function Effects.munch(position: Vector3)
	burst(position, Color3.fromRGB(255, 232, 120), 7, 9)
end

return Effects
