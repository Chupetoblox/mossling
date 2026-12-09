--!strict
-- Ciclo de vida de las runs: hub -> preparando -> activa -> hub.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)
local Store = require(Shared.config.Store)
local Guard = require(Shared.logic.Guard)
local SlotPool = require(Shared.logic.SlotPool)
local Terrarium = require(Shared.logic.Terrarium)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)
local RunSession = require(script.Parent.Parent.run.RunSession)
local Passes = require(script.Parent.Parent.store.Passes)
local DataService = require(script.Parent.DataService)
local HubService = require(script.Parent.HubService)
local ProfileSyncService = require(script.Parent.ProfileSyncService)
local StoreService = require(script.Parent.StoreService)
local TerrariumService = require(script.Parent.TerrariumService)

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

local function restoreMovement(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = Run.baseWalkSpeed
	end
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
		character:SetAttribute(CharacterConfig.formAttribute, "larva")
		restoreMovement(character)
	end
	RunSession.close(session)
end

local function begin(player: Player)
	if sessions[player] or not aliveCharacter(player) then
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

-- El botón responde siempre; solo el portal espera un momento.
local function enterPortal(player: Player)
	if os.clock() - (endedAt[player] or -math.huge) >= RESTART_COOLDOWN_SECONDS then
		begin(player)
	end
end

local function activate(player: Player, runId: number)
	local session = sessions[player]
	local character = aliveCharacter(player)
	if session and character and session.runId == runId and session.status == "preparing" then
		local data = DataService.get(player)
		local evolution = if data then data.evolution else {}
		-- Se ofrece si se puede comprar o si tiene uno guardado.
		local canRevive = data ~= nil and (Store.isAvailable(Store.revive) or data.reviveTokens > 0)
		RunSession.activate(session, character, evolution, canRevive)
	end
end

local function parseMutationId(value: unknown): string?
	return Guard.shortString(value, 32)
end

local function choose(player: Player, id: string)
	local session = sessions[player]
	if session then
		RunSession.choose(session, id)
	end
end

local function dash(player: Player)
	local session = sessions[player]
	if session then
		RunSession.dash(session)
	end
end

local function signalOnly(): boolean?
	return true
end

local function parseRunId(value: unknown): number?
	return Guard.integer(value, 1, 2 ^ 31)
end

-- Sin datos cargados la run no paga nada.
local function settle(player: Player, run: Terrarium.RunSummary): Terrarium.Reward
	local data = DataService.get(player)
	if not data then
		return { dna = 0, joined = false, doubled = false }
	end
	local reward = Terrarium.settleRun(data, run, os.time(), Passes.get(player))
	ProfileSyncService.publish(player)
	TerrariumService.refresh(player)
	return reward
end

local function reviveTokens(player: Player): number
	local data = DataService.get(player)
	return if data then data.reviveTokens else 0
end

-- Gasta un revivir guardado solo si de verdad se levanta.
local function useRevive(player: Player)
	local session = sessions[player]
	local data = DataService.get(player)
	if session and data and data.reviveTokens > 0 and RunSession.revive(session) then
		data.reviveTokens -= 1
		ProfileSyncService.publish(player)
	end
end

local function setBuying(player: Player, buying: boolean)
	local session = sessions[player]
	if session then
		RunSession.setBuying(session, buying)
	end
end

local function declineRevive(player: Player)
	local session = sessions[player]
	if session then
		RunSession.giveUp(session, settle)
	end
end

local function parseBoolean(value: unknown): boolean?
	return if type(value) == "boolean" then value else nil
end

local function stepAll(dt: number)
	for _, session in sessions do
		RunSession.step(session, dt, settle, reviveTokens)
		if RunSession.expired(session) then
			leave(session.player)
		end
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
	ServerNet.listen(Remotes.chooseMutation, parseMutationId, choose)
	ServerNet.listen(Remotes.dash, signalOnly, dash)
	ServerNet.listen(Remotes.useRevive, signalOnly, useRevive)
	ServerNet.listen(Remotes.reviveBuying, parseBoolean, setBuying)
	ServerNet.listen(Remotes.declineRevive, signalOnly, declineRevive)
	-- Recién comprado: si está caído se levanta en el acto.
	StoreService.reviveBought.connect(useRevive)
	HubService.portalEntered.connect(enterPortal)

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
