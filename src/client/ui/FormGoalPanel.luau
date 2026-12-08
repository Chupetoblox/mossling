--!strict
-- Meta de la run: silueta del próximo bicho que se destapa al llegar a su Size.
-- Sin el nombre: no saber qué es invita a seguir jugando.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Forms = require(Shared.config.Forms)
local Progression = require(Shared.logic.Progression)
local Models = require(script.Parent.Parent.view.Models)
local Rig = require(script.Parent.Parent.view.Rig)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

-- Desde esta fracción la tarjeta late para avisar que falta poco.
local ALMOST = 0.75
-- Tiempo que se luce el bicho conseguido antes de mostrar la próxima silueta.
local TROPHY_SECONDS = 3.5
local FIELD_OF_VIEW = 24

export type FormGoalPanel = {
	set: (size: number) -> (),
	celebrate: () -> (),
	setVisible: (visible: boolean) -> (),
}

type Card = {
	frame: Frame,
	scale: UIScale,
	title: TextLabel,
	picture: ViewportFrame,
	camera: Camera,
	mystery: TextLabel,
	counter: TextLabel,
	fill: Frame,
	pulse: Tween,
}

local FormGoalPanel = {}

local function round(target: GuiObject, radius: number)
	local corner = target:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
end

local function viewport(parent: Instance): (ViewportFrame, Camera)
	local frame = Instance.new("ViewportFrame")
	frame.Position = UDim2.fromOffset(10, 34)
	frame.Size = UDim2.new(1, -20, 0, 110)
	frame.BackgroundTransparency = 1
	frame.Ambient = Color3.fromRGB(190, 180, 170)
	frame.LightDirection = Vector3.new(-0.5, -1, 0.8)
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	camera.Parent = frame
	frame.CurrentCamera = camera
	frame.Parent = parent
	return frame, camera
end

-- Retrato 3D del mismo modelo que se ve en la run, encuadrado según su tamaño.
local function portray(card: Card, formId: string)
	for _, child in card.picture:GetChildren() do
		if child:IsA("Model") then
			child:Destroy()
		end
	end
	local rig = Rig.build(formId, Models.forForm(formId))
	local parts: { BasePart }, cframes: { CFrame } = {}, {}
	Rig.place(rig, CFrame.identity, parts, cframes)
	for index, part in parts do
		part.CFrame = cframes[index]
	end
	rig.model.Parent = card.picture
	local box, size = rig.model:GetBoundingBox()
	local distance = size.Magnitude * 0.42 / math.tan(math.rad(FIELD_OF_VIEW / 2))
	local direction = Vector3.new(5, 2.6, -7).Unit
	card.camera.CFrame = CFrame.lookAt(box.Position + direction * distance, box.Position)
end

local function line(parent: Instance, textSize: number, y: number): TextLabel
	local label = Widgets.label(parent, "", textSize)
	label.Position = UDim2.fromOffset(0, y)
	label.Size = UDim2.new(1, 0, 0, textSize + 4)
	return label
end

local function progressBar(parent: Instance): Frame
	local track = Widgets.panel(parent, UDim2.new(1, -24, 0, 18), Theme.colors.cocoa)
	track.Position = UDim2.fromOffset(12, 176)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	round(fill, 9)
	return fill
end

local function build(parent: Instance): Card
	local frame = Widgets.panel(parent, UDim2.fromOffset(170, 206), Theme.colors.cream)
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.new(0, 16, 0.42, 0)
	round(frame, 24)
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	local picture, camera = viewport(frame)
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local mystery = line(frame, 52, 60)
	mystery.TextColor3 = Theme.colors.honey
	return {
		frame = frame,
		scale = scale,
		title = line(frame, 22, 10),
		picture = picture,
		camera = camera,
		mystery = mystery,
		counter = line(frame, 22, 148),
		fill = progressBar(frame),
		pulse = TweenService:Create(scale, info, { Scale = 1.07 }),
	}
end

local function setPulse(card: Card, active: boolean)
	if active and card.pulse.PlaybackState ~= Enum.PlaybackState.Playing then
		card.pulse:Play()
	elseif not active then
		card.pulse:Cancel()
		card.scale.Scale = 1
	end
end

local function draw(card: Card, goal: Forms.Form, size: number)
	local unlocked = size >= goal.requiredSize
	local fraction = math.clamp(size / goal.requiredSize, 0, 1)
	local almost = not unlocked and fraction >= ALMOST
	card.title.Text = if unlocked
		then "Unlocked!"
		elseif almost then "Almost there!"
		else "Next form"
	card.picture.ImageColor3 = if unlocked then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
	card.mystery.Text = if unlocked then "" else "?"
	card.counter.Text = if unlocked then "★" else `Size {size} / {goal.requiredSize}`
	card.fill.BackgroundColor3 = if unlocked then Theme.colors.leaf else Theme.colors.honey
	local goalSize = { Size = UDim2.fromScale(fraction, 1) }
	TweenService:Create(card.fill, TweenInfo.new(0.2), goalSize):Play()
	setPulse(card, almost)
end

function FormGoalPanel.create(parent: Instance): FormGoalPanel
	local card = build(parent)
	local goal = Progression.formGoal(0)
	local latest = 0
	-- Invalida el cambio de silueta pendiente si la run termina antes.
	local generation = 0

	local function target(form: Forms.Form)
		goal = form
		portray(card, form.id)
		draw(card, goal, latest)
	end

	local function set(size: number)
		latest = size
		draw(card, goal, size)
	end

	-- Rebote al volver de la cinemática y, después, la silueta que sigue.
	local function celebrate()
		card.scale.Scale = 1.4
		local info = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(card.scale, info, { Scale = 1 }):Play()
		local expected = generation
		task.delay(TROPHY_SECONDS, function()
			if generation == expected then
				target(Progression.formGoal(latest))
			end
		end)
	end

	local function setVisible(visible: boolean)
		card.frame.Visible = visible
		if not visible then
			generation += 1
			latest = 0
			target(Progression.formGoal(0))
		end
	end

	target(goal)
	return { set = set, celebrate = celebrate, setVisible = setVisible }
end

return FormGoalPanel
