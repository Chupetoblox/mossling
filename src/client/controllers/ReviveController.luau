--!strict
-- Muestra la oferta de revivir y avisa al server lo que decide el jugador.

local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared.config.Store)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local Signal = require(Shared.util.Signal)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local Catalog = require(script.Parent.Parent.store.Catalog)
local ReviveCard = require(script.Parent.Parent.ui.ReviveCard)
local Screen = require(script.Parent.Parent.ui.Screen)
local Effects = require(script.Parent.Parent.view.Effects)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)

local ReviveController = {}

ReviveController.name = "ReviveController"
ReviveController.openChanged = Signal.new() :: Signal.Signal<boolean>

local screen: ScreenGui? = nil
local card: ReviveCard.ReviveCard? = nil

local function close()
	if card then
		card.frame:Destroy()
		card = nil
		GuiService.TouchControlsEnabled = true
		ReviveController.openChanged.fire(false)
	end
end

local function accept(offer: Payloads.ReviveOffer)
	if offer.tokens > 0 then
		ClientNet.send(Remotes.useRevive)
		return
	end
	if card then
		card.setBuying(true)
	end
	ClientNet.send(Remotes.reviveBuying, true)
	Catalog.buy(Store.revive)
end

local function decline()
	close()
	ClientNet.send(Remotes.declineRevive)
end

local function open(offer: Payloads.ReviveOffer)
	if offer.runId ~= RunController.get().runId then
		return
	end
	close()
	card = ReviveCard.build(screen :: ScreenGui, offer, function()
		accept(offer)
	end, decline)
	GuiService.TouchControlsEnabled = false
	ReviveController.openChanged.fire(true)
end

local function celebrate()
	close()
	local ground = BugController.anchor()
	if ground then
		Effects.celebrate(ground.Position + Vector3.new(0, 2, 0))
		Effects.shockwave(ground.Position + Vector3.new(0, 0.4, 0), 28)
	end
end

function ReviveController.init()
	ClientNet.listen(Remotes.reviveOffer, open)
	ClientNet.listen(Remotes.revived, celebrate)
	RunController.finished.connect(close)
	RunController.stateChanged.connect(function(state)
		if state.status ~= "active" then
			close()
		end
	end)
	-- Esto solo reanuda la cuenta si cancelan: la entrega la hace el server.
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, bought)
		local mine = userId == Players.LocalPlayer.UserId and productId == Store.revive.id
		if mine and not bought and card then
			card.setBuying(false)
			ClientNet.send(Remotes.reviveBuying, false)
		end
	end)
end

function ReviveController.start()
	screen = Screen.create("Revive", 7)
end

return ReviveController
