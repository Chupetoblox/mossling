--!strict
-- Único punto de entrada del cliente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bootstrap = require(Shared.util.Bootstrap)

local client = script.Parent

local modules: { Bootstrap.Module } = {
	require(client.controllers.AssetController) :: Bootstrap.Module,
	require(client.controllers.ProfileController) :: Bootstrap.Module,
	require(client.controllers.RunController) :: Bootstrap.Module,
	require(client.controllers.WorldController) :: Bootstrap.Module,
	require(client.controllers.TerrariumController) :: Bootstrap.Module,
	require(client.controllers.LobbyController) :: Bootstrap.Module,
	require(client.controllers.BugController) :: Bootstrap.Module,
	require(client.controllers.EntityController) :: Bootstrap.Module,
	require(client.controllers.CameraController) :: Bootstrap.Module,
	require(client.controllers.EntryController) :: Bootstrap.Module,
	require(client.controllers.CombatController) :: Bootstrap.Module,
	require(client.controllers.LevelUpController) :: Bootstrap.Module,
	require(client.controllers.AbilityController) :: Bootstrap.Module,
	require(client.controllers.MetamorphosisController) :: Bootstrap.Module,
	require(client.controllers.DangerController) :: Bootstrap.Module,
	require(client.controllers.ResultController) :: Bootstrap.Module,
	require(client.controllers.ReviveController) :: Bootstrap.Module,
	require(client.controllers.ShopController) :: Bootstrap.Module,
	require(client.controllers.HudController) :: Bootstrap.Module,
	require(client.controllers.MetaController) :: Bootstrap.Module,
	require(client.controllers.AudioController) :: Bootstrap.Module,
}

if Bootstrap.run(modules, warn) then
	print(`[Boot] client ready ({#modules} modules)`)
end
