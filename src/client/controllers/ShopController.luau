--!strict
-- Botón y ventana de la tienda en el hub.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Store = require(Shared.config.Store)
local Catalog = require(script.Parent.Parent.store.Catalog)
local Screen = require(script.Parent.Parent.ui.Screen)
local ShopPanel = require(script.Parent.Parent.ui.ShopPanel)
local Theme = require(script.Parent.Parent.ui.Theme)
local Widgets = require(script.Parent.Parent.ui.Widgets)
local RunController = require(script.Parent.RunController)

local ShopController = {}

ShopController.name = "ShopController"

local screen: ScreenGui? = nil
local button: TextButton? = nil
local panel: Frame? = nil

local function hasItems(): boolean
	for _, item in Store.ordered do
		if Store.isAvailable(item) then
			return true
		end
	end
	return false
end

function ShopController.close()
	if panel then
		panel:Destroy()
		panel = nil
		GuiService.TouchControlsEnabled = true
	end
end

function ShopController.open()
	local parent = screen
	if not parent or not hasItems() or RunController.get().status ~= "hub" then
		return
	end
	ShopController.close()
	panel = ShopPanel.build(parent, ShopController.close)
	GuiService.TouchControlsEnabled = false
end

local function refresh()
	local hub = RunController.get().status == "hub"
	if button then
		button.Visible = hub and hasItems()
	end
	if not hub then
		ShopController.close()
	elseif panel then
		ShopController.open()
	end
end

local function createButton(parent: ScreenGui): TextButton
	local size = UDim2.fromOffset(200, 62)
	local created =
		Widgets.button(parent, "🛒 Shop", size, Theme.colors.honey, ShopController.open)
	created.AnchorPoint = Vector2.new(1, 1)
	created.Position = UDim2.new(1, -28, 1, -130)
	local wiggle = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	created.Rotation = -3
	TweenService:Create(created, wiggle, { Rotation = 3 }):Play()
	return created
end

function ShopController.start()
	local parent = Screen.create("Shop", 4)
	screen = parent
	button = createButton(parent)
	Catalog.fetchPrices()
	RunController.stateChanged.connect(refresh)
	for _, name in CharacterConfig.passAttributes :: { [string]: string } do
		Players.LocalPlayer:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

return ShopController
