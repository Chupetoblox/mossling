--!strict
-- Envía al cliente una copia de sus datos para mostrarlos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)
local DataService = require(script.Parent.DataService)

local ProfileSyncService = {}

ProfileSyncService.name = "ProfileSyncService"

function ProfileSyncService.publish(player: Player)
	local data = DataService.get(player)
	if data then
		ServerNet.send(Remotes.profileUpdated, player, data)
	end
end

function ProfileSyncService.init()
	DataService.profileLoaded.connect(ProfileSyncService.publish)
	-- Cubre el caso en que los datos cargaron antes de que el cliente escuchara.
	ServerNet.listen(Remotes.clientReady, function()
		return true
	end, function(player)
		ProfileSyncService.publish(player)
	end)
end

return ProfileSyncService
