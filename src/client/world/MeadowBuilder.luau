--!strict
-- Compone la pradera de forma determinista a partir de la semilla.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Scenery = require(Shared.config.Scenery)
local Flora = require(script.Parent.Flora)
local Ground = require(script.Parent.Ground)

type Builder = (parent: Instance, base: Vector3, scale: number, random: Random) -> ()

-- Qué se construye con cada densidad de la configuración, en orden fijo.
local LAYERS: { { scatter: string, build: Builder } } = {
	{ scatter = "arenaDaisies", build = Flora.daisy },
	{ scatter = "ringDaisies", build = Flora.daisy },
	{ scatter = "backdropDaisies", build = Flora.daisy },
	{ scatter = "arenaGrass", build = Flora.grassTuft },
	{ scatter = "ringGrass", build = Flora.grassTuft },
	{ scatter = "clovers", build = Flora.clover },
	{ scatter = "blossoms", build = Flora.blossom },
	{ scatter = "mushrooms", build = Flora.mushroom },
	{ scatter = "pebbles", build = Flora.pebble },
	{ scatter = "dewDrops", build = Flora.dewDrop },
}

-- Lo que puede quedar en un claro sin tapar nada.
local LOW_LAYERS = { clovers = true, dewDrops = true }

local MeadowBuilder = {}

local function scatterLayer(
	parent: Instance,
	origin: Vector3,
	heightAt: Ground.HeightAt,
	area: Scenery.Scatter,
	build: Builder,
	random: Random,
	clearing: number
)
	for index = 1, area.count do
		-- Sectores con ruido: reparto parejo sin verse en grilla.
		local angle = (index + random:NextNumber(-0.45, 0.45)) / area.count * math.pi * 2
		local distance = random:NextNumber(area.minRadius, area.maxRadius)
		local scale = random:NextNumber(area.minScale, area.maxScale)
		local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		if distance >= clearing then
			build(parent, heightAt(origin + offset), scale, random)
		end
	end
end

local function pollenCloud(parent: Instance, origin: Vector3, radius: number)
	local volume = Instance.new("Part")
	volume.Name = "PollenCloud"
	volume.Anchored = true
	volume.CanCollide = false
	volume.CanQuery = false
	volume.Transparency = 1
	volume.Size = Vector3.new(radius * 2, 26, radius * 2)
	volume.CFrame = CFrame.new(origin + Vector3.new(0, 14, 0))

	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(Scenery.palette.pollen)
	emitter.LightEmission = 0.8
	emitter.Size = NumberSequence.new(0.35)
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.25),
		NumberSequenceKeypoint.new(0.8, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = NumberRange.new(6, 10)
	emitter.Rate = 70
	emitter.Speed = NumberRange.new(0.4, 1.4)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0.12, 0.06, 0)
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.Parent = volume
	volume.Parent = parent
end

function MeadowBuilder.build(origin: Vector3, playRadius: number, clearing: number): Model
	local random = Random.new(Scenery.seed)
	local meadow = Instance.new("Model")
	meadow.Name = "DaisyMeadow"
	local heightAt = Ground.build(origin, playRadius, clearing, random)
	for _, layer in LAYERS do
		local folder = Instance.new("Folder")
		folder.Name = layer.scatter
		local area = Scenery.scatter[layer.scatter]
		local open = if LOW_LAYERS[layer.scatter] then 0 else clearing
		scatterLayer(folder, origin, heightAt, area, layer.build, random, open)
		folder.Parent = meadow
	end
	pollenCloud(meadow, origin, playRadius)
	meadow.Parent = workspace
	return meadow
end

return MeadowBuilder
