--!strict
-- Único punto de entrada del cliente.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bootstrap = require(Shared.util.Bootstrap)

local client = script.Parent

local modules: { Bootstrap.Module } = {
	require(client.controllers.ProfileController) :: Bootstrap.Module,
}

if Bootstrap.run(modules, warn) then
	print(`[Boot] client ready ({#modules} modules)`)
end
