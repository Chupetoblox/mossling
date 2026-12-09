--!strict
-- Arma y anima lo propio del hub: portal, camino, museo de formas y bichitos.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Hub = require(Shared.config.Hub)
local Run = require(Shared.config.Run)
local Store = require(Shared.config.Store)
local ProfileSchema = require(Shared.logic.ProfileSchema)
local Progression = require(Shared.logic.Progression)
local Catalog = require(script.Parent.Parent.store.Catalog)
local FormShowcase = require(script.Parent.Parent.view.FormShowcase)
local HubCritters = require(script.Parent.Parent.view.HubCritters)
local SecretPedestal = require(script.Parent.Parent.view.SecretPedestal)
local ShopStand = require(script.Parent.Parent.view.ShopStand)
local HubPath = require(script.Parent.Parent.world.HubPath)
local Portal = require(script.Parent.Parent.world.Portal)
local ProfileController = require(script.Parent.ProfileController)
local ShopController = require(script.Parent.ShopController)
local WorldController = require(script.Parent.WorldController)

type Lobby = {
	folder: Folder,
	portal: Portal.Portal,
	critters: HubCritters.HubCritters,
	showcase: FormShowcase.FormShowcase,
	unlockedTier: number,
	secret: SecretPedestal.SecretPedestal?,
}

local ORIGIN = Vector3.new(0, Run.surfaceHeight, 0)
local SHOP_SPOT = Vector3.new(-18, 0, -5)
local SECRET_SPOT = Vector3.new(17, 0, -5)

local LobbyController = {}

LobbyController.name = "LobbyController"

local lobby: Lobby? = nil

-- La mejor forma que dejó en el terrario; las anteriores ya las pasó.
local function unlockedTier(data: ProfileSchema.ProfileData?): number
	local best = 1
	if data then
		for _, resident in data.terrarium do
			best = math.max(best, Progression.tier(resident.formId :: any))
		end
	end
	return best
end

local function buildSecret(folder: Folder): SecretPedestal.SecretPedestal?
	if not Store.isAvailable(Store.trex) then
		return nil
	end
	local data = ProfileController.get()
	local owned = Catalog.owns(Store.trex)
	local worn = owned and not (data and data.skinHidden)
	return SecretPedestal.build(folder, ORIGIN + SECRET_SPOT, owned, worn)
end

-- Se rehace al comprar o al ponerse y sacarse el aspecto.
local function refreshSecret()
	local current = lobby
	if current then
		if current.secret then
			current.secret.model:Destroy()
		end
		current.secret = buildSecret(current.folder)
	end
end

local function build(): Lobby
	local folder = Instance.new("Folder")
	folder.Name = "Lobby"
	local portal = Portal.build(folder, ORIGIN + Hub.portalPosition)
	HubPath.build(folder, ORIGIN, -Hub.portalPosition.Z - 3)
	if Store.isAvailable(Store.doubleDna) or Store.isAvailable(Store.bigTerrarium) then
		ShopStand.build(folder, ORIGIN + SHOP_SPOT, ShopController.open)
	end
	local tier = unlockedTier(ProfileController.get())
	local current = {
		folder = folder,
		portal = portal,
		critters = HubCritters.build(folder, ORIGIN),
		showcase = FormShowcase.build(folder, ORIGIN, tier),
		unlockedTier = tier,
		secret = buildSecret(folder),
	}
	folder.Parent = workspace
	return current
end

local function onScene(isHub: boolean)
	if lobby then
		lobby.folder:Destroy()
		lobby = nil
	end
	if isHub then
		lobby = build()
	end
end

local function onProfile(data: ProfileSchema.ProfileData)
	refreshSecret()
	local current = lobby
	local tier = unlockedTier(data)
	if current and tier ~= current.unlockedTier then
		current.showcase.model:Destroy()
		current.showcase = FormShowcase.build(current.folder, ORIGIN, tier)
		current.unlockedTier = tier
	end
end

local function animate()
	local current = lobby
	if not current then
		return
	end
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	local time = os.clock()
	current.portal.animate(time, parts, cframes)
	HubCritters.animate(current.critters, time, parts, cframes)
	FormShowcase.animate(current.showcase, time, parts, cframes)
	if current.secret then
		SecretPedestal.animate(current.secret, time, parts, cframes)
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function LobbyController.init()
	WorldController.sceneShown.connect(onScene)
	ProfileController.changed.connect(onProfile)
	local owned = CharacterConfig.passAttributes.trex
	Players.LocalPlayer:GetAttributeChangedSignal(owned):Connect(refreshSecret)
end

function LobbyController.start()
	RunService.Heartbeat:Connect(animate)
end

return LobbyController
