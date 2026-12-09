--!strict
-- Estela corta que deja el bicho al embestir.

local Debris = game:GetService("Debris")

local TRAIL_SECONDS = 0.32
local FADE_SECONDS = 0.35

local DashTrail = {}

local function attachment(root: BasePart, height: number): Attachment
	local point = Instance.new("Attachment")
	point.Position = Vector3.new(0, height, 0)
	point.Parent = root
	Debris:AddItem(point, TRAIL_SECONDS + FADE_SECONDS)
	return point
end

function DashTrail.play(root: BasePart, scale: number)
	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment(root, 1.6 * scale)
	trail.Attachment1 = attachment(root, -0.8 * scale)
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 250, 220), Color3.fromRGB(150, 220, 255))
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.WidthScale = NumberSequence.new(1, 0.1)
	trail.Lifetime = FADE_SECONDS
	trail.LightEmission = 0.8
	trail.FaceCamera = true
	trail.Parent = root
	task.delay(TRAIL_SECONDS, function()
		trail.Enabled = false
	end)
	Debris:AddItem(trail, TRAIL_SECONDS + FADE_SECONDS)
end

return DashTrail
