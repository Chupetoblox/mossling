--!strict
-- Pases de cada jugador, consultados a Roblox. No se guardan: una prueba gratis vence.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Store = require(Shared.config.Store)
local Perks = require(Shared.logic.Perks)

local Passes = {}

local cache: { [Player]: Perks.Perks } = {}

local function owns(player: Player, item: Store.Item): boolean
	if not Store.isAvailable(item) then
		return false
	end
	local ok, result = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, item.id)
	end)
	return ok and result
end

-- Espera la respuesta de Roblox: no llamar desde la simulación.
function Passes.refresh(player: Player): Perks.Perks
	local double = owns(player, Store.doubleDna)
	local big = owns(player, Store.bigTerrarium)
	player:SetAttribute(CharacterConfig.passAttributes.doubleDna, double)
	player:SetAttribute(CharacterConfig.passAttributes.bigTerrarium, big)
	local perks = Perks.from(double, big)
	cache[player] = perks
	-- No da ventajas: solo se publica para mostrar el aspecto.
	player:SetAttribute(CharacterConfig.passAttributes.trex, owns(player, Store.trex))
	return perks
end

function Passes.get(player: Player): Perks.Perks
	return cache[player] or Perks.none
end

function Passes.forget(player: Player)
	cache[player] = nil
end

return Passes
