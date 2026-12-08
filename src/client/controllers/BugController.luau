--!strict
-- Dibuja el bicho de cada jugador: crece con el Size y se estira al moverse.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Progression = require(Shared.logic.Progression)
local Models = require(script.Parent.Parent.view.Models)
local Rig = require(script.Parent.Parent.view.Rig)
local RunController = require(script.Parent.RunController)

type Bug = {
	rig: Rig.Rig,
	scale: number,
	phase: number,
	punch: number,
}

local BugController = {}

BugController.name = "BugController"

local bugs: { [Player]: Bug } = {}

local function acquire(player: Player): Bug
	local bug = bugs[player]
	if not bug then
		local rig = Rig.build(`Bug_{player.UserId}`, Models.larva())
		rig.model.Parent = workspace
		bug = { rig = rig, scale = 1, phase = 0, punch = 0 }
		bugs[player] = bug
	end
	return bug
end

-- Squash & stretch: rebote al caminar y pulso al comer.
local function pose(bug: Bug, root: BasePart, dt: number, parts: { BasePart }, cframes: { CFrame })
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	bug.phase += dt * (3 + speed * 0.7)
	bug.punch = math.max(bug.punch - dt * 4, 0)

	local size = root.Parent and root.Parent:GetAttribute(CharacterConfig.sizeAttribute)
	local target = Progression.visualScale(if type(size) == "number" then size else 0)
	bug.scale += (target - bug.scale) * math.min(dt * 6, 1)
	Rig.setScale(bug.rig, bug.scale * (1 + math.sin(bug.punch * math.pi) * 0.18))

	local bounce = math.abs(math.sin(bug.phase)) * math.min(speed / 18, 1) * 0.4 * bug.scale
	local ground = CharacterConfig.hitboxSize.Y / 2 + CharacterConfig.hipHeight
	local waddle = CFrame.Angles(0, 0, math.sin(bug.phase) * 0.07)
	Rig.place(bug.rig, root.CFrame * CFrame.new(0, bounce - ground, 0) * waddle, parts, cframes)
end

local function render(dt: number)
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			pose(acquire(player), root, dt, parts, cframes)
		end
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function BugController.init()
	RunController.progressed.connect(function(progress)
		local bug = bugs[Players.LocalPlayer]
		if bug and progress.gained > 0 then
			bug.punch = 1
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local bug = bugs[player]
		if bug then
			bug.rig.model:Destroy()
			bugs[player] = nil
		end
	end)
end

function BugController.start()
	RunService:BindToRenderStep("Bugs", Enum.RenderPriority.Character.Value + 1, render)
end

return BugController
