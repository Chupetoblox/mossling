--!strict
-- Visuales de los ataques de las mutaciones.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Props = require(script.Parent.Parent.world.Props)

local VENOM = Color3.fromRGB(160, 220, 120)
local LIGHT = Color3.fromRGB(255, 244, 150)
local POLLEN = Color3.fromRGB(255, 190, 60)

local AttackEffects = {}

-- Disco translúcido que marca el alcance del veneno.
function AttackEffects.aura(): Part
	local disc = Props.ellipsoid(workspace, Vector3.one, CFrame.identity, VENOM)
	disc.Name = "VenomAura"
	disc.Material = Enum.Material.Neon
	disc.Transparency = 0.82
	disc.CastShadow = false
	return disc
end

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

function AttackEffects.shot(from: Vector3, to: Vector3)
	local grain = Props.ellipsoid(workspace, Vector3.one * 1.2, CFrame.new(from), POLLEN)
	grain.Material = Enum.Material.Neon
	grain.CastShadow = false
	local info = TweenInfo.new(0.16, Enum.EasingStyle.Linear)
	TweenService:Create(grain, info, { CFrame = CFrame.new(to) }):Play()
	Debris:AddItem(grain, 0.18)
end

return AttackEffects
