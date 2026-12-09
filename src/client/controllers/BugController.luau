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
	form: string,
	rig: Rig.Rig,
	scale: number,
	phase: number,
	punch: number,
}

local BugController = {}

BugController.name = "BugController"

local bugs: { [Player]: Bug } = {}
-- Durante la cinemática el bicho propio puede mostrarse como otra forma u ocultarse.
local disguised: string? = nil
-- Durante la entrada el bicho propio se mueve según la coreografía.
local staged: (() -> (CFrame, number))? = nil

local function shownForm(player: Player, character: Model): string
	local own = player == Players.LocalPlayer
	-- El aspecto comprado tapa a la forma, pero el capullo igual lo esconde.
	local skin = character:GetAttribute(CharacterConfig.skinAttribute)
	if own and disguised == "hidden" then
		return disguised
	elseif type(skin) == "string" then
		return skin
	elseif own and disguised then
		return disguised
	end
	local form = character:GetAttribute(CharacterConfig.formAttribute)
	return if type(form) == "string" then form else "larva"
end

local function create(player: Player, form: string): Bug
	local pieces = Models.pieces(form)
	local rig = Rig.build(`Bug_{player.UserId}`, pieces)
	return { rig = rig, form = form, scale = 1, phase = 0, punch = 0 }
end

-- Reconstruye el modelo si cambió la forma, conservando tamaño y animación.
local function acquire(player: Player, form: string): Bug
	local bug = bugs[player]
	if not bug then
		bug = create(player, form)
		bugs[player] = bug
	elseif bug.form ~= form and form ~= "hidden" then
		local replacement = create(player, form)
		replacement.scale, replacement.phase, replacement.punch = bug.scale, bug.phase, bug.punch
		bug.rig.model:Destroy()
		bug = replacement
		bugs[player] = bug
	end
	local current = bug :: Bug
	current.rig.model.Parent = if form == "hidden" then nil else workspace
	return current
end

-- Con aspecto comprado crece igual: manda la forma real.
local function realForm(character: Instance?, bug: Bug): string
	if character and character:GetAttribute(CharacterConfig.skinAttribute) then
		local form = character:GetAttribute(CharacterConfig.formAttribute)
		return if type(form) == "string" then form else "larva"
	end
	return bug.form
end

-- Squash & stretch: rebote al caminar y pulso al comer.
local function pose(bug: Bug, root: BasePart, dt: number, parts: { BasePart }, cframes: { CFrame })
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	bug.phase += dt * (3 + speed * 0.7)
	bug.punch = math.max(bug.punch - dt * 4, 0)

	local size = root.Parent and root.Parent:GetAttribute(CharacterConfig.sizeAttribute)
	local total = if type(size) == "number" then size else 0
	local target = Progression.bodyScale(total, realForm(root.Parent, bug) :: any)
	bug.scale += (target - bug.scale) * math.min(dt * 6, 1)
	Rig.setScale(bug.rig, bug.scale * (1 + math.sin(bug.punch * math.pi) * 0.18))

	local bounce = math.abs(math.sin(bug.phase)) * math.min(speed / 18, 1) * 0.4 * bug.scale
	local ground = CharacterConfig.hitboxSize.Y / 2 + CharacterConfig.hipHeight
	local waddle = CFrame.Angles(0, 0, math.sin(bug.phase) * 0.07)
	local body = root.CFrame * CFrame.new(0, bounce - ground, 0) * waddle
	local swing = math.sin(bug.phase) * math.min(speed / 12, 1)
	Rig.place(bug.rig, body, parts, cframes, swing)
end

local function perform(
	bug: Bug,
	choreography: () -> (CFrame, number),
	parts: { BasePart },
	cframes: { CFrame }
)
	local place, factor = choreography()
	Rig.setScale(bug.rig, bug.scale * factor)
	Rig.place(bug.rig, place, parts, cframes)
end

local function render(dt: number)
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			local form = shownForm(player, character :: Model)
			local bug = acquire(player, form)
			if staged and player == Players.LocalPlayer then
				perform(bug, staged, parts, cframes)
			else
				pose(bug, root, dt, parts, cframes)
			end
		end
	end
	workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function BugController.stage(choreography: (() -> (CFrame, number))?)
	staged = choreography
end

function BugController.disguise(form: string?)
	disguised = form
end

-- Rebote grande, para la revelación.
function BugController.pop()
	local bug = bugs[Players.LocalPlayer]
	if bug then
		bug.punch = 1
		bug.scale *= 1.35
	end
end

-- Lugar y tamaño que ocupa el bicho propio, para envolverlo con efectos.
function BugController.envelope(): (CFrame?, Vector3)
	local base = BugController.anchor()
	local bug = bugs[Players.LocalPlayer]
	if not base or not bug then
		return nil, Vector3.zero
	end
	local center, size = Rig.bounds(bug.rig)
	return base * CFrame.new(center), size
end

-- Punto del suelo bajo el bicho propio y su escala actual.
function BugController.anchor(): (CFrame?, number)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local bug = bugs[Players.LocalPlayer]
	if not root or not bug then
		return nil, 1
	end
	local ground = CharacterConfig.hitboxSize.Y / 2 + CharacterConfig.hipHeight
	return root.CFrame * CFrame.new(0, -ground, 0), bug.scale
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
