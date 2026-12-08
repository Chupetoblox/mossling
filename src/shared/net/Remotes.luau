--!strict
-- Única declaración de remotes. El server los crea; el cliente los espera.

local RateLimiter = require("../logic/RateLimiter")

export type Definition = {
	name: string,
	className: "RemoteEvent" | "UnreliableRemoteEvent",
	-- Obligatorio en los remotes que escucha el server.
	limit: RateLimiter.Limit?,
}

local Remotes = {}

Remotes.folderName = "Remotes"

-- Cliente -> server.
Remotes.clientReady = {
	name = "ClientReady",
	className = "RemoteEvent",
	limit = { burst = 3, perSecond = 0.5 },
} :: Definition

Remotes.purchaseUpgrade = {
	name = "PurchaseUpgrade",
	className = "RemoteEvent",
	limit = { burst = 5, perSecond = 3 },
} :: Definition

-- Server -> cliente.
Remotes.profileUpdated = {
	name = "ProfileUpdated",
	className = "RemoteEvent",
} :: Definition

Remotes.all = {
	Remotes.clientReady,
	Remotes.purchaseUpgrade,
	Remotes.profileUpdated,
} :: { Definition }

return Remotes
