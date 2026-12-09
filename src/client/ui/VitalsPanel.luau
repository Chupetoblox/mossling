--!strict
-- Vida, escudo, reloj de la run y la barra del jefe con su aviso de llegada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Payloads = require(Shared.net.Payloads)
local Bar = require(script.Parent.Bar)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type VitalsPanel = {
	update: (vitals: Payloads.RunVitals) -> (),
	setVisible: (visible: boolean) -> (),
}

local VitalsPanel = {}

local function outlined(parent: Instance, text: string, textSize: number): TextLabel
	local label = Widgets.label(parent, text, textSize)
	label.TextColor3 = Theme.colors.cream
	label.TextStrokeColor3 = Theme.colors.cocoa
	label.TextStrokeTransparency = 0
	return label
end

local function centred(target: GuiObject, y: number)
	target.AnchorPoint = Vector2.new(0.5, 0)
	target.Position = UDim2.new(0.5, 0, 0, y)
end

-- Aviso grande que aparece y se va solo.
local function announce(parent: Instance, text: string)
	local label = outlined(parent, text, 54)
	label.Size = UDim2.new(1, 0, 0, 70)
	centred(label, 210)
	label.TextColor3 = Theme.colors.honey
	local scale = Instance.new("UIScale")
	scale.Scale = 0.2
	scale.Parent = label
	local info = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(scale, info, { Scale = 1 }):Play()
	task.delay(2.2, label.Destroy, label)
end

-- Cartel que late mientras el jefe está mareado.
local function dashPrompt(parent: Instance): TextLabel
	local label = outlined(parent, "DASH NOW!", 60)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.74)
	label.Size = UDim2.fromOffset(420, 70)
	label.TextColor3 = Theme.colors.honey
	label.Visible = false
	local scale = Instance.new("UIScale")
	scale.Parent = label
	local info = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(scale, info, { Scale = 1.2 }):Play()
	return label
end

function VitalsPanel.create(parent: Instance): VitalsPanel
	local health = Bar.create(parent, UDim2.fromOffset(300, 28), Theme.colors.berry)
	centred(health.frame, 120)
	local boss = Bar.create(parent, UDim2.fromOffset(520, 32), Color3.fromRGB(150, 100, 140))
	centred(boss.frame, 158)

	local clock = outlined(parent, "0:00", 30)
	clock.Size = UDim2.fromOffset(130, 36)
	clock.AnchorPoint = Vector2.new(1, 0)
	clock.Position = UDim2.new(1, -16, 0, 76)

	local prompt = dashPrompt(parent)
	local bossSeen = false

	local function showBoss(status: Payloads.BossStatus?)
		boss.frame.Visible = status ~= nil
		prompt.Visible = status ~= nil and status.mode == "stunned"
		if status then
			local left = status.maxHits - status.hits
			boss.set(left / status.maxHits, `Wolf Spider  •  {left} hits left`)
			if not bossSeen then
				bossSeen = true
				announce(parent, "Dodge it, then DASH into it!")
			end
		end
	end

	local function update(vitals: Payloads.RunVitals)
		local current = math.ceil(vitals.health)
		health.set(vitals.health / vitals.maxHealth, `♥ {current}`)
		health.setOverlay(vitals.shield / vitals.maxHealth)
		local seconds = math.floor(vitals.elapsed)
		clock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
		showBoss(vitals.boss)
	end

	local function setVisible(visible: boolean)
		health.frame.Visible = visible
		clock.Visible = visible
		if not visible then
			boss.frame.Visible = false
			prompt.Visible = false
			bossSeen = false
		end
	end

	return { update = update, setVisible = setVisible }
end

return VitalsPanel
