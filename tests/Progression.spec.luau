--!strict
local harness = require("./harness")
local Balance = require("../src/shared/config/Balance")
local Progression = require("../src/shared/logic/Progression")

return {
	["xp curve starts at the base and grows"] = function()
		harness.equal(Progression.xpToNextLevel(1), Balance.xp.base)
		harness.truthy(Progression.xpToNextLevel(5) > Progression.xpToNextLevel(4))
	end,
	["applyXp carries the remainder across several levels"] = function()
		local needed = Progression.xpToNextLevel(1) + Progression.xpToNextLevel(2)
		local level, xp, gained = Progression.applyXp(1, 0, needed + 2)
		harness.equal(level, 3)
		harness.equal(xp, 2)
		harness.equal(gained, 2)
	end,
	["applyXp ignores negative gains"] = function()
		local level, xp, gained = Progression.applyXp(2, 3, -50)
		harness.equal(level, 2)
		harness.equal(xp, 3)
		harness.equal(gained, 0)
	end,
	["visual scale is bounded"] = function()
		harness.near(Progression.visualScale(0), Balance.visualScale.minScale)
		harness.truthy(Progression.visualScale(1e9) <= Balance.visualScale.maxScale)
	end,
	["the goal is the next form, and stays on the last one"] = function()
		harness.equal(Progression.formGoal(0).id, "ladybug")
		harness.equal(Progression.formGoal(59).id, "ladybug")
		harness.equal(Progression.formGoal(60).id, "rhinoBeetle")
		harness.equal(Progression.formGoal(5000).id, "mantis")
	end,
	["form follows the size thresholds"] = function()
		harness.equal(Progression.formForSize(0).id, "larva")
		harness.equal(Progression.formForSize(59).id, "larva")
		harness.equal(Progression.formForSize(60).id, "ladybug")
		harness.equal(Progression.formForSize(220).id, "rhinoBeetle")
		harness.equal(Progression.formForSize(5000).id, "mantis")
	end,
}
