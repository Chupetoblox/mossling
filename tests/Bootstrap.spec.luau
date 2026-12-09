--!strict
local harness = require("./harness")
local Bootstrap = require("../src/shared/util/Bootstrap")

return {
	["runs every init before any start, in order"] = function()
		local calls = {}
		local function module(name: string): Bootstrap.Module
			return {
				name = name,
				init = function()
					table.insert(calls, name .. ".init")
				end,
				start = function()
					table.insert(calls, name .. ".start")
				end,
			}
		end
		harness.truthy(Bootstrap.run({ module("a"), module("b") }, error))
		harness.equal(table.concat(calls, " "), "a.init b.init a.start b.start")
	end,
	["a failing module is reported and the rest still boot"] = function()
		local reports, started = {}, false
		local ok = Bootstrap.run({
			{
				name = "broken",
				init = function()
					error("nope")
				end,
			},
			{
				name = "healthy",
				start = function()
					started = true
				end,
			},
		}, function(message)
			table.insert(reports, message)
		end)
		harness.equal(ok, false)
		harness.equal(#reports, 1)
		harness.truthy(started)
	end,
}
