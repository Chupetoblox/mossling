--!strict
-- Cinemática corta: la seda envuelve al bicho, el capullo late y se abre la forma nueva.
-- El server ya decidió el cambio; acá solo se muestra.

local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterConfig = require(Shared.config.Character)
local Audio = require(Shared.config.Audio)
local Progression = require(Shared.logic.Progression)
local Payloads = require(Shared.net.Payloads)
local Remotes = require(Shared.net.Remotes)
local Signal = require(Shared.util.Signal)
local ClientNet = require(script.Parent.Parent.net.ClientNet)
local RevealOverlay = require(script.Parent.Parent.ui.RevealOverlay)
local CinematicCamera = require(script.Parent.Parent.view.CinematicCamera)
local Cocoon = require(script.Parent.Parent.view.Cocoon)
local Effects = require(script.Parent.Parent.view.Effects)
local Sounds = require(script.Parent.Parent.view.Sounds)
local BugController = require(script.Parent.BugController)
local RunController = require(script.Parent.RunController)
local WorldController = require(script.Parent.WorldController)

-- Momentos de la cinemática, en segundos.
local WRAP_START = 0.1
local WRAP_END = 0.5
local REVEAL = 1.15
local BARS_OUT = 1.8
-- Radio despejado alrededor del capullo, por unidad de escala del bicho.
local CLEARING_RADIUS = 14

type Scene = {
	cocoon: Cocoon.Cocoon,
	overlay: RevealOverlay.RevealOverlay,
	tint: ColorCorrectionEffect,
	restoreScenery: () -> (),
	connection: RBXScriptConnection?,
	elapsed: number,
	beat: number,
	hidden: boolean,
	revealed: boolean,
	barsClosed: boolean,
}

local MetamorphosisController = {}

MetamorphosisController.name = "MetamorphosisController"
MetamorphosisController.playingChanged = Signal.new() :: Signal.Signal<boolean>

local scene: Scene? = nil

local function finish()
	local current = scene
	if not current then
		return
	end
	scene = nil
	if current.connection then
		current.connection:Disconnect()
	end
	CinematicCamera.stop()
	GuiService.TouchControlsEnabled = true
	BugController.disguise(nil)
	current.cocoon.destroy()
	current.overlay.destroy()
	current.tint:Destroy()
	current.restoreScenery()
	MetamorphosisController.playingChanged.fire(false)
end

-- El mundo se oscurece un poco para que el capullo se destaque.
local function dim(tint: ColorCorrectionEffect, amount: number, seconds: number)
	local goal = { Brightness = -0.16 * amount, Saturation = -0.2 * amount }
	TweenService:Create(tint, TweenInfo.new(seconds), goal):Play()
end

-- Destello blanco de un instante al abrirse el capullo.
local function flash()
	local glare = Instance.new("ColorCorrectionEffect")
	glare.Brightness = 0.55
	glare.Parent = Lighting
	TweenService:Create(glare, TweenInfo.new(0.35), { Brightness = 0 }):Play()
	Debris:AddItem(glare, 0.4)
end

local function revealForm(current: Scene, formName: string)
	current.revealed = true
	current.cocoon.burst()
	BugController.disguise(nil)
	BugController.pop()
	local base, scale = BugController.anchor()
	if base then
		Effects.celebrate(base.Position + Vector3.new(0, 2, 0))
		Effects.shockwave(base.Position + Vector3.new(0, 0.5, 0), 22 * scale)
		flash()
	end
	dim(current.tint, 0, 0.4)
	current.overlay.reveal(formName)
	Sounds.play(Audio.reveal)
end

-- Latidos cada vez más rápidos y brillantes mientras está cerrado.
local function animateCocoon(current: Scene, dt: number)
	local base, scale = BugController.anchor()
	if not base then
		return
	end
	local grow = math.clamp((current.elapsed - WRAP_START) / (WRAP_END - WRAP_START), 0, 1)
	local tension = math.clamp((current.elapsed - WRAP_END) / (REVEAL - WRAP_END), 0, 1)
	current.beat += dt * (5 + tension * 22)
	local swell = math.sin(current.beat) * (0.03 + tension * 0.07) * grow
	local eased = TweenService:GetValue(grow, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	current.cocoon.update(
		base,
		scale,
		eased,
		swell,
		tension * (0.75 + math.sin(current.beat) * 0.25)
	)
end

local function advance(current: Scene, formName: string, duration: number, dt: number)
	current.elapsed += dt
	if not current.revealed then
		animateCocoon(current, dt)
	end
	if not current.hidden and current.elapsed >= WRAP_END then
		current.hidden = true
		BugController.disguise("hidden")
	end
	if not current.revealed and current.elapsed >= REVEAL then
		revealForm(current, formName)
	end
	if not current.barsClosed and current.elapsed >= BARS_OUT then
		current.barsClosed = true
		current.overlay.closeBars()
	end
	if current.elapsed >= duration then
		finish()
	end
end

local function play(payload: Payloads.Metamorphosis)
	if payload.runId ~= RunController.get().runId then
		return
	end
	finish()
	local tint = Instance.new("ColorCorrectionEffect")
	tint.Parent = Lighting
	local base, scale = BugController.anchor()
	local restoreScenery = if base
		then WorldController.clearAround(base.Position, CLEARING_RADIUS * scale)
		else function() end
	local current: Scene = {
		cocoon = Cocoon.build(),
		overlay = RevealOverlay.create(),
		tint = tint,
		restoreScenery = restoreScenery,
		elapsed = 0,
		beat = 0,
		hidden = false,
		revealed = false,
		barsClosed = false,
	}
	scene = current
	MetamorphosisController.playingChanged.fire(true)
	GuiService.TouchControlsEnabled = false
	BugController.disguise(payload.fromFormId)
	dim(tint, 1, 0.35)
	Sounds.play(Audio.cocoon)
	CinematicCamera.play(BugController.anchor, payload.seconds, REVEAL)

	local formName = Progression.formById(payload.formId :: any).displayName
	local character = Players.LocalPlayer.Character
	-- Con aspecto comprado no cambia la figura: lo que se gana es el poder.
	if character and character:GetAttribute(CharacterConfig.skinAttribute) then
		formName = `{formName} power`
	end
	current.connection = RunService.Heartbeat:Connect(function(dt)
		advance(current, formName, payload.seconds, dt)
	end)
end

function MetamorphosisController.init()
	ClientNet.listen(Remotes.metamorphosis, play)
	RunController.stateChanged.connect(finish)
end

return MetamorphosisController
