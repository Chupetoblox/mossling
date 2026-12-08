--!strict
-- Compras del árbol permanente, validadas y aplicadas solo en el server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Economy = require(Shared.logic.Economy)
local Guard = require(Shared.logic.Guard)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)
local DataService = require(script.Parent.DataService)
local ProfileSyncService = require(script.Parent.ProfileSyncService)

local MAX_ID_LENGTH = 32

local EvolutionService = {}

EvolutionService.name = "EvolutionService"

local function parseNodeId(value: unknown): string?
	return Guard.shortString(value, MAX_ID_LENGTH)
end

local function purchase(player: Player, nodeId: string)
	local data = DataService.get(player)
	if data and Economy.purchaseUpgrade(data, nodeId) then
		ProfileSyncService.publish(player)
	end
end

function EvolutionService.init()
	ServerNet.listen(Remotes.purchaseUpgrade, parseNodeId, purchase)
end

return EvolutionService
