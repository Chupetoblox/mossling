--!strict
-- Terrarios: asigna un lugar del hub, replica los habitantes y paga el ADN por segundo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local SlotPool = require(Shared.logic.SlotPool)
local Terrarium = require(Shared.logic.Terrarium)
local Passes = require(script.Parent.Parent.store.Passes)
local DataService = require(script.Parent.DataService)
local ProfileSyncService = require(script.Parent.ProfileSyncService)

local PAY_SECONDS = 1

local TerrariumService = {}

TerrariumService.name = "TerrariumService"

local plots = SlotPool.new()
local plotOf: { [Player]: number } = {}

-- Los atributos del jugador llegan solos a todos los clientes, incluso a los nuevos.
function TerrariumService.refresh(player: Player)
	local data = DataService.get(player)
	local plot = plotOf[player]
	if data and plot then
		local slots = Passes.get(player).terrariumSlots
		local residents = Terrarium.encode(data.terrarium, slots)
		player:SetAttribute(CharacterConfig.terrariumAttribute, residents)
		player:SetAttribute(CharacterConfig.plotAttribute, plot)
	end
end

local function claim(player: Player)
	if not plotOf[player] then
		plotOf[player] = plots.acquire()
	end
	TerrariumService.refresh(player)
end

local function release(player: Player)
	local plot = plotOf[player]
	if plot then
		plots.release(plot)
		plotOf[player] = nil
	end
end

local function payAll()
	for player in plotOf do
		local data = DataService.get(player)
		if data and #data.terrarium > 0 then
			Terrarium.accrue(data, PAY_SECONDS, Passes.get(player))
			ProfileSyncService.publish(player)
		end
	end
end

function TerrariumService.init()
	DataService.profileLoaded.connect(claim)
	Players.PlayerRemoving:Connect(release)
end

function TerrariumService.start()
	task.spawn(function()
		while true do
			task.wait(PAY_SECONDS)
			payAll()
		end
	end)
end

return TerrariumService
