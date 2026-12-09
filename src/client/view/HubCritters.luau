--!strict
-- Bichitos que pasean por el hub, solo de adorno.

local Models = require(script.Parent.Models)
local Rig = require(script.Parent.Rig)

local WANDERERS = {
	{ id = "aphid", home = Vector3.new(-9, 0, 7), radius = 3 },
	{ id = "ladybug", home = Vector3.new(11, 0, 6), radius = 4 },
	{ id = "aphid", home = Vector3.new(-22, 0, -2), radius = 5 },
	{ id = "soldierAnt", home = Vector3.new(23, 0, -6), radius = 5 },
	{ id = "aphid", home = Vector3.new(9, 0, -29), radius = 2.5 },
	{ id = "larva", home = Vector3.new(-9, 0, -29), radius = 2.5 },
}
local SCALE = 0.65

type Critter = {
	rig: Rig.Rig,
	home: Vector3,
	radius: number,
	phase: number,
}

export type HubCritters = { Critter }

local HubCritters = {}

function HubCritters.build(parent: Instance, origin: Vector3): HubCritters
	local critters = {}
	for index, wanderer in WANDERERS do
		local rig = Rig.build(wanderer.id, Models.pieces(wanderer.id))
		Rig.setScale(rig, SCALE)
		rig.model.Parent = parent
		table.insert(critters, {
			rig = rig,
			home = origin + wanderer.home,
			radius = wanderer.radius,
			phase = index * 2.1,
		})
	end
	return critters
end

function HubCritters.animate(
	critters: HubCritters,
	time: number,
	parts: { BasePart },
	cframes: { CFrame }
)
	for _, critter in critters do
		local angle = time * 1.4 / critter.radius + critter.phase
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * critter.radius
		local forward = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local hop = Vector3.new(0, math.abs(math.sin(time * 6 + critter.phase)) * 0.2, 0)
		local position = critter.home + offset + hop
		local swing = math.sin(time * 9 + critter.phase) * 0.7
		Rig.place(critter.rig, CFrame.lookAt(position, position + forward), parts, cframes, swing)
	end
end

return HubCritters
