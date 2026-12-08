--!strict
-- Aplica el preset de hora dorada.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GoldenHour = require(Shared.config.GoldenHour)

local LightingService = {}

LightingService.name = "LightingService"

local function assign(instance: Instance, properties: { [string]: any })
	for property, value in properties do
		(instance :: any)[property] = value
	end
end

function LightingService.init()
	assign(Lighting, GoldenHour.lighting)
	for _, effect in GoldenHour.effects do
		local instance = Instance.new(effect.className)
		assign(instance, effect.properties)
		instance.Parent = Lighting
	end
end

return LightingService
