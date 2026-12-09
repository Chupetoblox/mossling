--!strict
-- Datos persistentes con ProfileStore (session locking). ProfileStore guarda en BindToClose.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Receipts = require(Shared.logic.Receipts)
local Terrarium = require(Shared.logic.Terrarium)
local Signal = require(Shared.util.Signal)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Passes = require(script.Parent.Parent.store.Passes)

-- Studio usa su propio store para no tocar datos reales.
local STORE_NAME = if RunService:IsStudio() then "PlayerDataStudio" else "PlayerData"
local LOAD_FAILED_MESSAGE = "Your data could not be loaded. Please rejoin."
local SESSION_ENDED_MESSAGE = "Your data was opened on another server. Please rejoin."
local SAVE_TIMEOUT_SECONDS = 20

-- El tipo concreto del perfil sale del template con el que se crea el store.
type PlayerProfile = ProfileStore.Profile<ProfileSchema.ProfileData>

local DataService = {}

DataService.name = "DataService"
DataService.profileLoaded = Signal.new() :: Signal.Signal<Player>

local store = ProfileStore.New(STORE_NAME, ProfileSchema.default())
local profiles: { [Player]: PlayerProfile } = {}
-- ADN que juntó el terrario mientras el jugador no estaba.
local offlineDna: { [Player]: number } = {}

local function stampLastSeen(profile: PlayerProfile)
	profile.Data.lastSeenAt = os.time()
end

local function bindProfile(player: Player, profile: PlayerProfile)
	profile.OnSave:Connect(function()
		stampLastSeen(profile)
	end)
	profile.OnLastSave:Connect(function()
		stampLastSeen(profile)
	end)
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick(SESSION_ENDED_MESSAGE)
	end)
end

local function startSession(player: Player): PlayerProfile?
	local params = {
		Cancel = function()
			return player.Parent ~= Players
		end,
	}
	-- El cast evita un falso positivo del analizador con genéricos entre módulos.
	return store:StartSessionAsync(`player_{player.UserId}`, params :: any) :: any
end

local function loadPlayer(player: Player)
	local profile = startSession(player)
	if not profile then
		player:Kick(LOAD_FAILED_MESSAGE)
		return
	end
	profile:AddUserId(player.UserId)

	-- Si no se puede migrar, se libera la sesión sin modificar lo guardado.
	local data, problem = ProfileSchema.load(profile.Data)
	if not data then
		warn(`[DataService] refused profile of {player.UserId}: {problem}`)
		profile:EndSession()
		player:Kick(LOAD_FAILED_MESSAGE)
		return
	end
	local perks = Passes.refresh(player)
	offlineDna[player] = Terrarium.collectOffline(data, os.time(), perks)
	profile.Data = data :: any

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	bindProfile(player, profile)
	profiles[player] = profile
	DataService.profileLoaded.fire(player)
end

local function releasePlayer(player: Player)
	offlineDna[player] = nil
	Passes.forget(player)
	local profile = profiles[player]
	if profile then
		profile:EndSession()
	end
end

-- La tabla devuelta es la que se guarda: solo el server puede mutarla.
function DataService.get(player: Player): ProfileSchema.ProfileData?
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return nil
	end
	return profile.Data
end

-- Guarda ya y espera a que el recibo figure en lo guardado, antes de dar por entregada la compra.
function DataService.confirmReceipt(player: Player, purchaseId: string): boolean
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return false
	end
	profile:Save()
	local deadline = os.clock() + SAVE_TIMEOUT_SECONDS
	while profile:IsActive() and os.clock() < deadline do
		if Receipts.has(profile.LastSavedData :: any, purchaseId) then
			return true
		end
		task.wait(0.2)
	end
	return false
end

function DataService.offlineDna(player: Player): number
	return offlineDna[player] or 0
end

function DataService.start()
	Players.PlayerAdded:Connect(loadPlayer)
	Players.PlayerRemoving:Connect(releasePlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(loadPlayer, player)
	end
end

return DataService
