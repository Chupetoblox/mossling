--!strict
local harness = require("./harness")
local Guard = require("../src/shared/logic/Guard")
local RateLimiter = require("../src/shared/logic/RateLimiter")

return {
	["rate limiter allows a burst and then refills"] = function()
		local now = 0
		local limiter = RateLimiter.new({ burst = 2, perSecond = 1 }, function()
			return now
		end)
		harness.truthy(limiter.tryConsume("a"))
		harness.truthy(limiter.tryConsume("a"))
		harness.equal(limiter.tryConsume("a"), false)
		harness.truthy(limiter.tryConsume("b"))
		now = 1
		harness.truthy(limiter.tryConsume("a"))
		harness.equal(limiter.tryConsume("a"), false)
	end,
	["string guard rejects other types and long values"] = function()
		harness.equal(Guard.shortString("vigor", 8), "vigor")
		harness.equal(Guard.shortString("", 8), nil)
		harness.equal(Guard.shortString("123456789", 8), nil)
		harness.equal(Guard.shortString({}, 8), nil)
	end,
	["integer guard rejects NaN, fractions and out of range"] = function()
		harness.equal(Guard.integer(3, 1, 5), 3)
		harness.equal(Guard.integer(0 / 0, 1, 5), nil)
		harness.equal(Guard.integer(2.5, 1, 5), nil)
		harness.equal(Guard.integer(math.huge, 1, 5), nil)
		harness.equal(Guard.integer(6, 1, 5), nil)
	end,
}
