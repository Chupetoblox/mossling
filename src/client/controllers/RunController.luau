--!strict
-- Refleja el estado de la run que decide el server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Run = require(Shared.config.Run)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local Signal = require(Shared.util.Signal)
local ClientNet = require(script.Parent.Parent.net.ClientNet)

local RunController = {}

RunController.name = "RunController"
RunController.stateChanged = Signal.new() :: Signal.Signal<Payloads.RunState>
RunController.progressed = Signal.new() :: Signal.Signal<Payloads.RunProgress>
RunController.offered = Signal.new() :: Signal.Signal<Payloads.MutationOffer>
RunController.buildChanged = Signal.new() :: Signal.Signal<Payloads.RunBuild>
RunController.vitalsChanged = Signal.new() :: Signal.Signal<Payloads.RunVitals>
RunController.finished = Signal.new() :: Signal.Signal<Payloads.RunResult>

local current: Payloads.RunState = {
	status = "hub",
	runId = 0,
	origin = Vector3.new(0, Run.surfaceHeight, 0),
}

function RunController.get(): Payloads.RunState
	return current
end

function RunController.requestStart()
	ClientNet.send(Remotes.startRun)
end

function RunController.requestLeave()
	ClientNet.send(Remotes.leaveRun)
end

function RunController.confirmArena(runId: number)
	ClientNet.send(Remotes.arenaReady, runId)
end

function RunController.chooseMutation(id: string)
	ClientNet.send(Remotes.chooseMutation, id)
end

function RunController.requestDash()
	ClientNet.send(Remotes.dash)
end

function RunController.init()
	ClientNet.listen(Remotes.runVitals, function(vitals: Payloads.RunVitals)
		if vitals.runId == current.runId then
			RunController.vitalsChanged.fire(vitals)
		end
	end)
	ClientNet.listen(Remotes.runResult, function(result: Payloads.RunResult)
		if result.runId == current.runId then
			RunController.finished.fire(result)
		end
	end)
	ClientNet.listen(Remotes.mutationOffer, function(offer: Payloads.MutationOffer)
		RunController.offered.fire(offer)
	end)
	ClientNet.listen(Remotes.runBuild, function(build: Payloads.RunBuild)
		RunController.buildChanged.fire(build)
	end)
	ClientNet.listen(Remotes.runState, function(state: Payloads.RunState)
		current = state
		RunController.stateChanged.fire(state)
	end)
	ClientNet.listen(Remotes.runProgress, function(progress: Payloads.RunProgress)
		RunController.progressed.fire(progress)
	end)
end

return RunController
