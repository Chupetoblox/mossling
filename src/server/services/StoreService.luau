--!strict
-- Compras: entrega los productos por ProcessReceipt y aplica los pases al comprarlos.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared.config.Store)
local Receipts = require(Shared.logic.Receipts)
local Signal = require(Shared.util.Signal)
local Passes = require(script.Parent.Parent.store.Passes)
local DataService = require(script.Parent.DataService)
local ProfileSyncService = require(script.Parent.ProfileSyncService)
local TerrariumService = require(script.Parent.TerrariumService)

-- Cada tanto se vuelve a preguntar por los pases (compras hechas fuera del juego).
local PASS_REFRESH_SECONDS = 60

local StoreService = {}

StoreService.name = "StoreService"
-- Se acaba de acreditar un revivir.
StoreService.reviveBought = Signal.new() :: Signal.Signal<Player>

-- Si algo falla se responde NotProcessedYet y Roblox lo vuelve a intentar.
local function processReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local data = player and DataService.get(player)
	if not player or not data or receipt.ProductId ~= Store.revive.id then
		return later
	end
	local purchaseId = tostring(receipt.PurchaseId)
	local granted = Receipts.grantRevive(data, purchaseId)
	if not DataService.confirmReceipt(player, purchaseId) then
		return later
	end
	if granted then
		ProfileSyncService.publish(player)
		StoreService.reviveBought.fire(player)
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function applyPasses(player: Player)
	local before = Passes.get(player)
	local after = Passes.refresh(player)
	if before.terrariumSlots ~= after.terrariumSlots then
		TerrariumService.refresh(player)
	end
	ProfileSyncService.publish(player)
end

function StoreService.init()
	(MarketplaceService :: any).ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, _, purchased)
		if purchased then
			applyPasses(player)
		end
	end)
end

function StoreService.start()
	task.spawn(function()
		while true do
			task.wait(PASS_REFRESH_SECONDS)
			for _, player in Players:GetPlayers() do
				task.spawn(applyPasses, player)
			end
		end
	end)
end

return StoreService
