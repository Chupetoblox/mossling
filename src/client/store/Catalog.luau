--!strict
-- Lado cliente de la tienda: precios, qué tiene el jugador y abrir la compra.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Store = require(Shared.config.Store)
local Perks = require(Shared.logic.Perks)

local Catalog = {}

local prices: { [string]: number } = {}

local function attribute(name: string): boolean
	return Players.LocalPlayer:GetAttribute(name) == true
end

function Catalog.owns(item: Store.Item): boolean
	local name = (CharacterConfig.passAttributes :: { [string]: string })[item.key]
	return name ~= nil and attribute(name)
end

-- Se ofrece si existe y todavía no se tiene.
function Catalog.canOffer(item: Store.Item): boolean
	return Store.isAvailable(item) and not Catalog.owns(item)
end

function Catalog.perks(): Perks.Perks
	local names = CharacterConfig.passAttributes
	return Perks.from(attribute(names.doubleDna), attribute(names.bigTerrarium))
end

-- El precio real puede variar por jugador: se pide desde el cliente.
function Catalog.fetchPrices()
	for _, item in Store.ordered do
		if Store.isAvailable(item) then
			task.spawn(function()
				local kind = if item.kind == "pass"
					then Enum.InfoType.GamePass
					else Enum.InfoType.Product
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(item.id, kind)
				end)
				if ok and type(info.PriceInRobux) == "number" then
					prices[item.key] = info.PriceInRobux
				end
			end)
		end
	end
end

function Catalog.priceText(item: Store.Item): string
	return `R$ {prices[item.key] or item.price}`
end

function Catalog.buy(item: Store.Item)
	if not Store.isAvailable(item) then
		return
	end
	if item.kind == "pass" then
		MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, item.id)
	else
		MarketplaceService:PromptProductPurchase(Players.LocalPlayer, item.id)
	end
end

return Catalog
