--!strict
-- Copia local (solo lectura) de los datos del jugador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local Signal = require(Shared.util.Signal)
local ClientNet = require(script.Parent.Parent.net.ClientNet)

local ProfileController = {}

ProfileController.name = "ProfileController"
ProfileController.changed = Signal.new() :: Signal.Signal<ProfileSchema.ProfileData>

local current: ProfileSchema.ProfileData? = nil

local offline = 0

local function apply(snapshot: Payloads.ProfileSnapshot)
	current = snapshot.data
	offline = snapshot.offlineDna
	ProfileController.changed.fire(snapshot.data)
end

-- Lo que juntó el terrario antes de entrar.
function ProfileController.offlineDna(): number
	return offline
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
