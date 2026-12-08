--!strict
-- Meta de la run: silueta de la próxima forma que se destapa al llegar a su Size.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Progression = require(Shared.logic.Progression)
local Models = require(script.Parent.Parent.view.Models)
local Rig = require(script.Parent.Parent.view.Rig)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

-- Desde esta fracción la tarjeta late para avisar que falta poco.
local ALMOST = 0.75

export type FormGoalPanel = {
	set: (size: number) -> (),
	celebrate: () -> (),
	setVisible: (visible: boolean) -> (),
}

local FormGoalPanel = {}

local function round(target: GuiObject, radius: number)
	local corner = target:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
end

-- Retrato 3D del mismo modelo que se ve en la run; en negro es la silueta.
local function portrait(parent: Instance, formId: string): ViewportFrame
	local viewport = Instance.new("ViewportFrame")
	viewport.Position = UDim2.fromOffset(10, 34)
	viewport.Size = UDim2.new(1, -20, 0, 110)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(190, 180, 170)
	viewport.LightDirection = Vector3.new(-0.5, -1, 0.8)

	local rig = Rig.build(formId, (Models :: any)[formId]())
	local parts: { BasePart }, cframes: { CFrame } = {}, {}
	Rig.place(rig, CFrame.identity, parts, cframes)
	for index, part in parts do
		part.CFrame = cframes[index]
	end
	rig.model.Parent = viewport

	local camera = Instance.new("Camera")
	camera.FieldOfView = 24
	camera.CFrame = CFrame.lookAt(Vector3.new(5, 4, -7), Vector3.new(0, 1.35, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	viewport.Parent = parent
	return viewport
end

local function line(parent: Instance, textSize: number, y: number): TextLabel
	local label = Widgets.label(parent, "", textSize)
	label.Position = UDim2.fromOffset(0, y)
	label.Size = UDim2.new(1, 0, 0, textSize + 4)
	return label
end

local function progressBar(parent: Instance): Frame
	local track = Widgets.panel(parent, UDim2.new(1, -24, 0, 18), Theme.colors.cocoa)
	track.Position = UDim2.fromOffset(12, 196)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	round(fill, 9)
	return fill
end

function FormGoalPanel.create(parent: Instance): FormGoalPanel
	local card = Widgets.panel(parent, UDim2.fromOffset(170, 226), Theme.colors.cream)
	card.AnchorPoint = Vector2.new(0, 0.5)
	card.Position = UDim2.new(0, 16, 0.42, 0)
	round(card, 24)
	local scale = Instance.new("UIScale")
	scale.Parent = card

	local goal = Progression.formGoal(0)
	local title = line(card, 22, 10)
	local picture = portrait(card, goal.id)
	local mystery = line(card, 52, 60)
	local name = line(card, 22, 146)
	local counter = line(card, 22, 170)
	local fill = progressBar(card)
	local pulse = TweenService:Create(
		scale,
		TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.07 }
	)

	local function setPulse(active: boolean)
		if active and pulse.PlaybackState ~= Enum.PlaybackState.Playing then
			pulse:Play()
		elseif not active then
			pulse:Cancel()
			scale.Scale = 1
		end
	end

	local function set(size: number)
		local unlocked = size >= goal.requiredSize
		local fraction = math.clamp(size / goal.requiredSize, 0, 1)
		local almost = not unlocked and fraction >= ALMOST
		title.Text = if unlocked then "Unlocked!" elseif almost then "Almost there!" else "Next form"
		picture.ImageColor3 = if unlocked then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
		mystery.Text = if unlocked then "" else "?"
		mystery.TextColor3 = Theme.colors.honey
		name.Text = goal.displayName
		counter.Text = if unlocked then "★" else `Size {size} / {goal.requiredSize}`
		fill.BackgroundColor3 = if unlocked then Theme.colors.leaf else Theme.colors.honey
		TweenService:Create(fill, TweenInfo.new(0.2), { Size = UDim2.fromScale(fraction, 1) })
			:Play()
		setPulse(almost)
	end

	-- Rebote al volver de la cinemática.
	local function celebrate()
		scale.Scale = 1.4
		local info = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(scale, info, { Scale = 1 }):Play()
	end

	set(0)
	return {
		set = set,
		celebrate = celebrate,
		setVisible = function(visible: boolean)
			card.Visible = visible
			if not visible then
				set(0)
			end
		end,
	}
end

return FormGoalPanel
