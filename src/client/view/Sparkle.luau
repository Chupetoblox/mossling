--!strict
-- Brillo dorado que acompaña a las variantes raras.

local GOLD = Color3.fromRGB(255, 214, 64)

local Sparkle = {}

local function emitter(): ParticleEmitter
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(GOLD)
	particles.LightEmission = 1
	particles.Size = NumberSequence.new(1.4, 0)
	particles.Lifetime = NumberRange.new(0.5, 1)
	particles.Speed = NumberRange.new(1, 4)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Rate = 14
	return particles
end

function Sparkle.attach(parent: Instance): Part
	local anchor = Instance.new("Part")
	anchor.Name = "Sparkle"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 2.5
	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Brightness = 2
	light.Range = 9
	light.Parent = anchor
	emitter().Parent = anchor
	anchor.Parent = parent
	return anchor
end

return Sparkle
