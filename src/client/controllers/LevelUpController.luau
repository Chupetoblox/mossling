--!strict
-- Pausa suave con tres cartas; se elige con toque, clic o las teclas 1-3.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Signal = require(Shared.util.Signal)
local MutationCard = require(script.Parent.Parent.ui.MutationCard)
local Screen = require(script.Parent.Parent.ui.Screen)
local Theme = require(script.Parent.Parent.ui.Theme)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local RunController = require(script.Parent.RunController)

-- Evita elegir sin querer con un toque que venía de moverse.
local ARM_DELAY_SECONDS = 0.45
local CARD_GAP = 22
-- Corre las cartas hacia abajo para no pisar el HUD.
local CARD_OFFSET = 40
local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three }

local LevelUpController = {}

LevelUpController.name = "LevelUpController"
-- El HUD se oculta mientras las cartas están en pantalla.
LevelUpController.openChanged = Signal.new() :: Signal.Signal<boolean>

local screen: ScreenGui? = nil
local current: Payloads.MutationOffer? = nil
local shownAt = 0

local function close()
	if current then
		current = nil
		LevelUpController.openChanged.fire(false)
	end
	if screen then
		screen.Enabled = false
		for _, child in screen:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end
end

local function pick(index: number)
	local offer = current
	local choice = offer and offer.choices[index]
	if choice and os.clock() - shownAt >= ARM_DELAY_SECONDS then
		close()
		RunController.chooseMutation(choice.id)
	end
end

local function addBackdrop(parent: ScreenGui, level: number)
	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(3, 3)
	shade.Position = UDim2.fromScale(-1, -1)
	shade.BackgroundColor3 = Theme.colors.cocoa
	shade.BackgroundTransparency = 0.55
	shade.BorderSizePixel = 0
	shade.Parent = parent

	local title = Widgets.label(parent, `Level {level}! Pick a mutation`, 40)
	title.AnchorPoint = Vector2.new(0.5, 1)
	title.Position = UDim2.new(0.5, 0, 0.5, CARD_OFFSET - 160)
	title.Size = UDim2.fromOffset(600, 50)
	title.TextColor3 = Theme.colors.cream
	title.TextStrokeColor3 = Theme.colors.cocoa
	title.TextStrokeTransparency = 0
end

local function addCard(parent: ScreenGui, offer: Payloads.MutationOffer, index: number)
	local choice = offer.choices[index]
	local card = MutationCard.build(parent, choice.id, choice.nextLevel, function()
		pick(index)
	end)
	local slot = index - (#offer.choices + 1) / 2
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, slot * (MutationCard.size.X.Offset + CARD_GAP), 0.5, CARD_OFFSET)

	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = card
	local info = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.delay((index - 1) * 0.06, function()
		TweenService:Create(scale, info, { Scale = 1 }):Play()
	end)
end

local function open(offer: Payloads.MutationOffer)
	if offer.runId ~= RunController.get().runId then
		return
	end
	close()
	local target = screen :: ScreenGui
	current = offer
	shownAt = os.clock()
	addBackdrop(target, offer.level)
	for index in offer.choices do
		addCard(target, offer, index)
	end
	target.Enabled = true
	LevelUpController.openChanged.fire(true)
end

function LevelUpController.init()
	RunController.offered.connect(open)
	-- El server confirmó una elección: las cartas viejas ya no valen.
	RunController.buildChanged.connect(close)
	RunController.finished.connect(close)
	RunController.stateChanged.connect(close)
end

function LevelUpController.start()
	local created = Screen.create("LevelUp", 5)
	created.Enabled = false
	screen = created
	UserInputService.InputBegan:Connect(function(input)
		local index = table.find(KEYS, input.KeyCode)
		if index then
			pick(index)
		end
	end)
end

return LevelUpController
