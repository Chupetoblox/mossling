--!strict
-- Copia local (solo lectura) de los datos del jugador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Remotes = require(Shared.net.Remotes)
local Signal = require(Shared.util.Signal)
local ClientNet = require(script.Parent.Parent.net.ClientNet)

local ProfileController = {}

ProfileController.name = "ProfileController"
ProfileController.changed = Signal.new() :: Signal.Signal<ProfileSchema.ProfileData>

local current: ProfileSchema.ProfileData? = nil

local function apply(data: ProfileSchema.ProfileData)
	current = data
	ProfileController.changed.fire(data)
end

function ProfileController.get(): ProfileSchema.ProfileData?
	return current
end

function ProfileController.purchaseUpgrade(nodeId: string)
	ClientNet.send(Remotes.purchaseUpgrade, nodeId)
end

function ProfileController.init()
	ClientNet.listen(Remotes.profileUpdated, apply)
end

function ProfileController.start()
	ClientNet.send(Remotes.clientReady)
end

return ProfileController
