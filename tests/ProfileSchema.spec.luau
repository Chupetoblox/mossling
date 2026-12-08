--!strict
local harness = require("./harness")
local ProfileSchema = require("../src/shared/logic/ProfileSchema")

return {
	["unversioned data is migrated to the current schema"] = function()
		local raw = { dna = 12 }
		local data = assert(ProfileSchema.load(raw))
		harness.equal(data.version, ProfileSchema.currentVersion)
		harness.equal(data.dna, 12)
		harness.equal(#data.terrarium, 0)
		harness.equal((raw :: any).version, nil)
	end,
	["steps run in order from the stored version"] = function()
		local order = {}
		local steps = {}
		for index = 1, 3 do
			steps[index] = function()
				table.insert(order, index)
			end
		end
		local data = assert(ProfileSchema.migrate({ version = 1 }, steps, 3))
		harness.equal(data.version, 3)
		harness.equal(table.concat(order, ","), "2,3")
	end,
	["newer data is refused"] = function()
		local data = ProfileSchema.load({ version = ProfileSchema.currentVersion + 1 })
		harness.equal(data, nil)
	end,
	["a failing step reports the problem and keeps the input"] = function()
		local raw = { version = 0, dna = 5 }
		local data, problem = ProfileSchema.migrate(raw, {
			function(draft)
				draft.dna = 0
				error("boom")
			end,
		}, 1)
		harness.equal(data, nil)
		harness.truthy(problem)
		harness.equal(raw.dna, 5)
	end,
	["corrupted values are normalized"] = function()
		local data = assert(ProfileSchema.load({
			version = 1,
			dna = 0 / 0,
			evolution = { vigor = -3 },
			terrarium = { { formId = "ladybug", size = math.huge }, { size = 3 } },
		}))
		harness.equal(data.dna, 0)
		harness.equal(data.evolution.vigor, 0)
		harness.equal(#data.terrarium, 1)
		harness.equal(data.terrarium[1].size, 0)
	end,
}
