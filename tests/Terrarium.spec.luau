--!strict
local harness = require("./harness")
local Balance = require("../src/shared/config/Balance")
local TerrariumLayout = require("../src/shared/config/TerrariumLayout")
local ProfileSchema = require("../src/shared/logic/ProfileSchema")
local Terrarium = require("../src/shared/logic/Terrarium")

local function resident(formId: string, size: number): ProfileSchema.TerrariumEntry
	return { formId = formId, size = size, createdAt = 1 }
end

local function fullOfLadybugs(): { ProfileSchema.TerrariumEntry }
	local entries = {}
	for _ = 1, Balance.terrarium.slots do
		table.insert(entries, resident("ladybug", 100))
	end
	return entries
end

return {
	["the final bug moves in while there is room"] = function()
		local data = ProfileSchema.default()
		local run = { size = 80, formId = "ladybug", victory = false, owned = {} }
		local reward = Terrarium.settleRun(data, run, 500)
		harness.truthy(reward.joined)
		harness.truthy(reward.dna > 0)
		harness.equal(data.dna, reward.dna)
		harness.equal(data.terrarium[1].formId, "ladybug")
		harness.equal(data.terrarium[1].createdAt, 500)
	end,
	["a full terrarium keeps its best bugs"] = function()
		local entries = fullOfLadybugs()
		entries[2] = resident("larva", 5)
		harness.equal(Terrarium.admit(entries, resident("larva", 2)), false)
		harness.truthy(Terrarium.admit(entries, resident("mantis", 600)))
		-- Quedan ordenados de más a menos productivo y sale el peor.
		harness.equal(entries[1].formId, "mantis")
		harness.equal(entries[#entries].formId, "ladybug")
		harness.equal(#entries, Balance.terrarium.slots)
	end,
	["the highest mutation names the variant"] = function()
		harness.equal(Terrarium.dominantMutation({ mandibles = 1, nectar = 3 }), "nectar")
		harness.equal(Terrarium.dominantMutation({}), nil)
	end,
	["offline DNA is collected once"] = function()
		local data = ProfileSchema.default()
		data.terrarium = { resident("mantis", 500) }
		data.lastSeenAt = 1000
		local earned = Terrarium.collectOffline(data, 1000 + 3600)
		harness.truthy(earned > 0)
		harness.equal(data.dna, earned)
		harness.equal(Terrarium.collectOffline(data, 1000 + 3600), 0)
	end,
	["residents survive the attribute round trip"] = function()
		local text = Terrarium.encode({ resident("rhinoBeetle", 240), resident("larva", 3) })
		local residents = Terrarium.decode(text)
		harness.equal(#residents, 2)
		harness.equal(residents[1].formId, "rhinoBeetle")
		harness.equal(residents[1].size, 240)
		harness.equal(#Terrarium.decode(""), 0)
	end,
	["sixty terraria never overlap nor block the portal"] = function()
		local positions = {}
		for index = 1, 60 do
			local x, z = Terrarium.plotPosition(index)
			harness.truthy(z > 0 or math.abs(x) > TerrariumLayout.plotRadius + 8)
			for _, other in positions do
				local distance = math.sqrt((x - other.x) ^ 2 + (z - other.z) ^ 2)
				harness.truthy(distance > TerrariumLayout.plotRadius * 2)
			end
			table.insert(positions, { x = x, z = z })
		end
	end,
}
