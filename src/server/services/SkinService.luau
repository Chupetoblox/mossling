--!strict
-- Aspecto comprado: lo pone el server para que todos lo vean.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Remotes = require(Shared.net.Remotes)
local ServerNet = require(script.Parent.Parent.net.ServerNet)
local DataService = require(script.Parent.DataService)
local ProfileSyncService = require(script.Parent.ProfileSyncService)

local SkinService = {}

SkinService.name = "SkinService"

local function owns(player: Player): boolean
	return player:GetAttribute(CharacterConfig.passAttributes.trex) == true
end

local function apply(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local data = DataService.get(player)
	local worn = owns(player) and not (data and data.skinHidden)
	character:SetAttribute(CharacterConfig.skinAttribute, if worn then "trex" else nil)
end

local function toggle(player: Player)
	local data = DataService.get(player)
	if data and owns(player) then
		data.skinHidden = not data.skinHidden
		apply(player)
		ProfileSyncService.publish(player)
	end
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function()
		apply(player)
	end)
	player:GetAttributeChangedSignal(CharacterConfig.passAttributes.trex):Connect(function()
		apply(player)
	end)
	apply(player)
end

function SkinService.init()
	ServerNet.listen(Remotes.toggleSkin, function()
		return true
	end, toggle)
	DataService.profileLoaded.connect(apply)
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return SkinService
