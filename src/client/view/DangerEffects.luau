--!strict
-- Avisos de ataque, burbuja del caparazón y destello al recibir un golpe.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Props = require(script.Parent.Parent.world.Props)

local WARNING = Color3.fromRGB(255, 80, 80)
local SHIELD = Color3.fromRGB(150, 214, 255)

local DangerEffects = {}

local function disc(position: Vector3, diameter: number, transparency: number): Part
	local part = Props.ellipsoid(
		workspace,
		Vector3.new(diameter, 0.6, diameter),
		CFrame.new(position),
		WARNING
	)
	part.Material = Enum.Material.Neon
	part.Transparency = transparency
	part.CastShadow = false
	return part
end

-- Un borde tenue marca la zona y un centro crece hasta llenarla justo al atacar.
function DangerEffects.telegraph(position: Vector3, radius: number, seconds: number)
	local zone = disc(position, radius * 2, 0.8)
	zone.Name = "Telegraph"
	local fill = disc(position + Vector3.new(0, 0.05, 0), 0.5, 0.45)
	local goal = { Size = Vector3.new(radius * 2, 0.7, radius * 2) }
	TweenService:Create(fill, TweenInfo.new(seconds, Enum.EasingStyle.Linear), goal):Play()
	Debris:AddItem(zone, seconds)
	Debris:AddItem(fill, seconds)
end

function DangerEffects.bubble(): Part
	local part = Props.ellipsoid(workspace, Vector3.one, CFrame.identity, SHIELD)
	part.Name = "ShellBubble"
	part.Material = Enum.Material.Glass
	part.Transparency = 0.7
	part.CastShadow = false
	return part
end

-- Bordes rojos breves: se nota el golpe sin tapar la pantalla.
function DangerEffects.hurtFlash()
	local screen = Instance.new("ScreenGui")
	screen.Name = "HurtFlash"
	screen.ScreenInsets = Enum.ScreenInsets.None
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Parent = screen
	local stroke = Instance.new("UIStroke")
	stroke.Color = WARNING
	stroke.Thickness = 22
	stroke.Transparency = 0.25
	stroke.Parent = frame
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	TweenService:Create(stroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
	Debris:AddItem(screen, 0.4)
end

return DangerEffects
