--!strict
-- Pantalla de fin de run.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Signal = require(Shared.util.Signal)
local ResultCard = require(script.Parent.Parent.ui.ResultCard)
local Screen = require(script.Parent.Parent.ui.Screen)
local RunController = require(script.Parent.RunController)

local ResultController = {}

ResultController.name = "ResultController"
ResultController.openChanged = Signal.new() :: Signal.Signal<boolean>

local screen: ScreenGui? = nil
local card: Frame? = nil

local function close()
	if card then
		card:Destroy()
		card = nil
		GuiService.TouchControlsEnabled = true
		ResultController.openChanged.fire(false)
	end
end

local function open(result: Payloads.RunResult)
	close()
	card = ResultCard.build(screen :: ScreenGui, result, RunController.requestLeave)
	GuiService.TouchControlsEnabled = false
	ResultController.openChanged.fire(true)
end

function ResultController.init()
	RunController.finished.connect(open)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			close()
		end
	end)
end

function ResultController.start()
	screen = Screen.create("Result", 6)
end

return ResultController
