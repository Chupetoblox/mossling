--!strict
-- Meta en el hub: contador de ADN, árbol permanente y bienvenida.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EvolutionTree = require(Shared.config.EvolutionTree)
local Economy = require(Shared.logic.Economy)
local ProfileSchema = require(Shared.logic.ProfileSchema)
local DnaPanel = require(script.Parent.Parent.ui.DnaPanel)
local EvolutionPanel = require(script.Parent.Parent.ui.EvolutionPanel)
local Catalog = require(script.Parent.Parent.store.Catalog)
local Screen = require(script.Parent.Parent.ui.Screen)
local WelcomeCard = require(script.Parent.Parent.ui.WelcomeCard)
local ProfileController = require(script.Parent.ProfileController)
local RunController = require(script.Parent.RunController)

local MetaController = {}

MetaController.name = "MetaController"

local screen: ScreenGui? = nil
local dnaPanel: DnaPanel.DnaPanel? = nil
local tree: EvolutionPanel.EvolutionPanel? = nil
local welcome: Frame? = nil
local welcomed = false

local function canEvolve(data: ProfileSchema.ProfileData): boolean
	for _, node in EvolutionTree.nodes do
		local level = data.evolution[node.id] or 0
		if level < node.maxLevel and data.dna >= Economy.upgradeCost(node, level) then
			return true
		end
	end
	return false
end

-- Con una ventana abierta se esconden los controles táctiles para no taparla.
local function syncTouchControls()
	GuiService.TouchControlsEnabled = not tree and not welcome
end

local function refresh()
	local data = ProfileController.get()
	if not data or not dnaPanel then
		return
	end
	local perMinute = Economy.terrariumDnaPerSecond(data, Catalog.perks()) * 60
	dnaPanel.set(data.dna, perMinute, canEvolve(data))
	if tree then
		tree.update(data)
	end
end

local function closeTree()
	if tree then
		tree.destroy()
		tree = nil
		syncTouchControls()
	end
end

local function openTree()
	if tree or welcome or not ProfileController.get() then
		return
	end
	tree = EvolutionPanel.create(screen :: ScreenGui, ProfileController.purchaseUpgrade, closeTree)
	syncTouchControls()
	refresh()
end

local function closeWelcome()
	if welcome then
		welcome:Destroy()
		welcome = nil
		syncTouchControls()
	end
end

local function greet()
	local dna = ProfileController.offlineDna()
	local inHub = RunController.get().status == "hub"
	if not welcomed and ProfileController.get() and inHub then
		welcomed = true
		if dna >= 1 then
			welcome = WelcomeCard.build(screen :: ScreenGui, dna, closeWelcome)
			syncTouchControls()
		end
	end
end

local function showForStatus(status: string)
	local inHub = status == "hub"
	if not inHub then
		closeTree()
		closeWelcome()
	end
	if dnaPanel then
		dnaPanel.setVisible(inHub)
	end
end

function MetaController.init()
	ProfileController.changed.connect(function()
		refresh()
		greet()
	end)
	RunController.stateChanged.connect(function(state)
		showForStatus(state.status)
	end)
end

function MetaController.start()
	local gui = Screen.create("Meta", 3)
	screen = gui
	dnaPanel = DnaPanel.create(gui, openTree)
	showForStatus(RunController.get().status)
	refresh()
	greet()
end

return MetaController
