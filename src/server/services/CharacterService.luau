--!strict
-- Reemplaza el avatar por el cuerpo del bicho. El cliente dibuja el aspecto encima.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Run = require(Shared.config.Run)

local CharacterService = {}

CharacterService.name = "CharacterService"

local function buildRig(): Model
	local rig = Instance.new("Model")
	rig.Name = "StarterCharacter"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = CharacterConfig.hitboxSize
	root.Transparency = 1
	root.CanCollide = true
	root.Parent = rig

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = CharacterConfig.hipHeight
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.UseJumpPower = true
	-- Sin salto: la barra espaciadora y el botón táctil son de la embestida.
	humanoid.JumpPower = 0
	humanoid.WalkSpeed = Run.baseWalkSpeed
	humanoid.Parent = rig

	rig.PrimaryPart = root
	return rig
end

local function load(player: Player)
	if player.Parent == Players then
		player:LoadCharacterAsync()
	end
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		character:SetAttribute(CharacterConfig.sizeAttribute, 0)
		character:SetAttribute(CharacterConfig.formAttribute, "larva")
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		humanoid.Died:Connect(function()
			task.delay(CharacterConfig.respawnSeconds, load, player)
		end)
	end)
	load(player)
end

function CharacterService.init()
	Players.CharacterAutoLoads = false
	buildRig().Parent = StarterPlayer
end

function CharacterService.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return CharacterService
