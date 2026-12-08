--!strict
local harness = require("./harness")
local Snapshot = require("../src/shared/logic/Snapshot")

return {
	["positions survive the round trip"] = function()
		local packets = Snapshot.encode(2.5, { { id = 7, x = -120.5, z = 33.25 } })
		local time, positions = Snapshot.decode(packets[1])
		harness.near(time, 2.5)
		harness.equal(positions[1].id, 7)
		harness.near(positions[1].x, -120.5)
		harness.near(positions[1].z, 33.25)
	end,
	["large hordes are split into packets under the size limit"] = function()
		local positions = {}
		for id = 1, Snapshot.maxPerPacket + 1 do
			positions[id] = { id = id, x = 0, z = 0 }
		end
		local packets = Snapshot.encode(0, positions)
		harness.equal(#packets, 2)
		harness.truthy(buffer.len(packets[1]) <= 900)
		local _, rest = Snapshot.decode(packets[2])
		harness.equal(rest[1].id, Snapshot.maxPerPacket + 1)
	end,
}
