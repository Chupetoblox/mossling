--!strict
-- Único punto de entrada del server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bootstrap = require(Shared.util.Bootstrap)

local server = script.Parent

-- El orden es explícito: red, mundo, datos y después los sistemas que los usan.
local modules: { Bootstrap.Module } = {
	require(server.net.ServerNet) :: Bootstrap.Module,
	require(server.services.LightingService) :: Bootstrap.Module,
	require(server.services.HubService) :: Bootstrap.Module,
	require(server.services.DataService) :: Bootstrap.Module,
	require(server.services.ProfileSyncService) :: Bootstrap.Module,
	require(server.services.EvolutionService) :: Bootstrap.Module,
	require(server.services.TerrariumService) :: Bootstrap.Module,
	require(server.services.StoreService) :: Bootstrap.Module,
	require(server.services.SkinService) :: Bootstrap.Module,
	require(server.services.RunSessionService) :: Bootstrap.Module,
	require(server.services.CharacterService) :: Bootstrap.Module,
}

if Bootstrap.run(modules, warn) then
	print(`[Boot] server ready ({#modules} modules)`)
end
