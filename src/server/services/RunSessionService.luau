--!strict
-- Ciclo de vida de las runs: hub -> preparando -> activa -> hub.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local Guard = require(Shared.logic.Guard)
local SlotPool = require(Shared.logic.SlotPool)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)
local RunSession = require(script.Parent.Parent.run.RunSession)
local HubService = require(script.Parent.HubService)

-- Evita que el portal reinicie una run apenas se vuelve al hub.
local RESTART_COOLDOWN_SECONDS = 3

local RunSessionService = {}

RunSessionService.name = "RunSessionService"

local sessions: { [Player]: RunSession.RunSession } = {}
local endedAt: { [Player]: number } = {}
local slots = SlotPool.new()
local lastRunId = 0

local function slotOrigin(slot: number): Vector3
	local column = (slot - 1) % Run.slots.perRow
	local row = (slot - 1) // Run.slots.perRow
	local spacing = Run.slots.spacing
	return Vector3.new((column + 1) * spacing, Run.surfaceHeight, row * spacing)
end

local function aliveCharacter(player: Player): Model?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 then character else nil
end

local function release(player: Player): RunSession.RunSession?
	local session = sessions[player]
	if session then
		sessions[player] = nil
		slots.release(session.slot)
		endedAt[player] = os.clock()
	end
	return session
end

local function leave(player: Player)
	local session = release(player)
	if not session then
		return
	end
	local character = aliveCharacter(player)
	if character then
		character:PivotTo(CFrame.new(0, Run.surfaceHeight + 3, 0))
		character:SetAttribute(CharacterConfig.sizeAttribute, 0)
	end
	RunSession.close(session)
end

local function begin(player: Player)
	local recentlyEnded = os.clock() - (endedAt[player] or -math.huge) < RESTART_COOLDOWN_SECONDS
	if sessions[player] or recentlyEnded or not aliveCharacter(player) then
		return
	end
	lastRunId += 1
	local slot = slots.acquire()
	local session = RunSession.new(player, lastRunId, slot, slotOrigin(slot))
	sessions[player] = session
	task.delay(Run.prepareTimeoutSeconds, function()
		if sessions[player] == session and session.status == "preparing" then
			leave(player)
		end
	end)
end

local function activate(player: Player, runId: number)
	local session = sessions[player]
	local character = aliveCharacter(player)
	if session and character and session.runId == runId and session.status == "preparing" then
		RunSession.activate(session, character)
	end
end

local function signalOnly(): boolean?
	return true
end

local function parseRunId(value: unknown): number?
	return Guard.integer(value, 1, 2 ^ 31)
end

local function stepAll(dt: number)
	for _, session in sessions do
		RunSession.step(session, dt)
	end
end

-- Morir o reaparecer termina la run.
local function watchCharacter(player: Player)
	player.CharacterRemoving:Connect(function()
		leave(player)
	end)
end

function RunSessionService.init()
	ServerNet.listen(Remotes.startRun, signalOnly, begin)
	ServerNet.listen(Remotes.arenaReady, parseRunId, activate)
	ServerNet.listen(Remotes.leaveRun, signalOnly, leave)
	HubService.portalEntered.connect(begin)

	Players.PlayerAdded:Connect(watchCharacter)
	for _, player in Players:GetPlayers() do
		watchCharacter(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		release(player)
		endedAt[player] = nil
	end)
end

function RunSessionService.start()
	local interval = 1 / Run.simulationRate
	local pending = 0
	RunService.Heartbeat:Connect(function(dt)
		-- Paso fijo; si el server se atrasa no acumula más de un paso extra.
		pending = math.min(pending + dt, interval * 2)
		while pending >= interval do
			pending -= interval
			stepAll(interval)
		end
	end)
end

return RunSessionService
