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

local function toServer(name: string, burst: number, perSecond: number): Definition
	return {
		name = name,
		className = "RemoteEvent",
		limit = { burst = burst, perSecond = perSecond },
	}
end

local function toClient(name: string): Definition
	return { name = name, className = "RemoteEvent" }
end

-- Cliente -> server.
Remotes.clientReady = toServer("ClientReady", 3, 0.5)
Remotes.purchaseUpgrade = toServer("PurchaseUpgrade", 5, 3)
Remotes.startRun = toServer("StartRun", 2, 0.5)
Remotes.arenaReady = toServer("ArenaReady", 2, 0.5)
Remotes.leaveRun = toServer("LeaveRun", 2, 0.5)
Remotes.chooseMutation = toServer("ChooseMutation", 4, 3)
Remotes.dash = toServer("Dash", 4, 2)
-- Revivir: usar uno guardado, avisar que se está comprando o rechazarlo.
Remotes.useRevive = toServer("UseRevive", 3, 1)
Remotes.reviveBuying = toServer("ReviveBuying", 4, 1)
Remotes.declineRevive = toServer("DeclineRevive", 3, 1)
-- Ponerse o sacarse el aspecto comprado.
Remotes.toggleSkin = toServer("ToggleSkin", 3, 1)

-- Server -> cliente.
Remotes.profileUpdated = toClient("ProfileUpdated")
Remotes.runState = toClient("RunState")
Remotes.runProgress = toClient("RunProgress")
Remotes.entityChanges = toClient("EntityChanges")
Remotes.mutationOffer = toClient("MutationOffer")
Remotes.runBuild = toClient("RunBuild")
Remotes.runVitals = toClient("RunVitals")
Remotes.runResult = toClient("RunResult")
Remotes.metamorphosis = toClient("Metamorphosis")
Remotes.reviveOffer = toClient("ReviveOffer")
Remotes.revived = toClient("Revived")
-- Puramente visual: si se pierde no importa.
Remotes.combatEffects =
	{ name = "CombatEffects", className = "UnreliableRemoteEvent" } :: Definition
-- Posiciones: se pueden perder, la siguiente las corrige.
Remotes.entitySnapshot =
	{ name = "EntitySnapshot", className = "UnreliableRemoteEvent" } :: Definition

Remotes.all = {
	Remotes.clientReady,
	Remotes.purchaseUpgrade,
	Remotes.startRun,
	Remotes.arenaReady,
	Remotes.leaveRun,
	Remotes.chooseMutation,
	Remotes.dash,
	Remotes.useRevive,
	Remotes.reviveBuying,
	Remotes.declineRevive,
	Remotes.toggleSkin,
	Remotes.reviveOffer,
	Remotes.revived,
	Remotes.profileUpdated,
	Remotes.runState,
	Remotes.runProgress,
	Remotes.entityChanges,
	Remotes.mutationOffer,
	Remotes.runBuild,
	Remotes.runVitals,
	Remotes.runResult,
	Remotes.metamorphosis,
	Remotes.combatEffects,
	Remotes.entitySnapshot,
} :: { Definition }

return Remotes
