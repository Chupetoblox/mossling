--!strict
local harness = require("./harness")
local Balance = require("../src/shared/config/Balance")
local Forms = require("../src/shared/config/Forms")
local Progression = require("../src/shared/logic/Progression")

return {
	["visual scale is bounded"] = function()
		harness.near(Progression.visualScale(0), Balance.visualScale.minScale)
		harness.truthy(Progression.visualScale(1e9) <= Balance.visualScale.maxScale)
	end,
	["the goal is the next form, and stays on the last one"] = function()
		local ladybug, rhino = Forms.ordered[2], Forms.ordered[3]
		harness.equal(Progression.formGoal(0).id, "ladybug")
		harness.equal(Progression.formGoal(ladybug.requiredSize - 1).id, "ladybug")
		harness.equal(Progression.formGoal(ladybug.requiredSize).id, rhino.id)
		harness.equal(Progression.formGoal(1e6).id, "mantis")
	end,
	["form and tier follow the size thresholds"] = function()
		for index, form in Forms.ordered do
			harness.equal(Progression.formForSize(form.requiredSize).id, form.id)
			harness.equal(Progression.tier(form.id), index)
		end
	end,
}
