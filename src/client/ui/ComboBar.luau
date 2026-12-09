--!strict
-- Combo bajo el contador de Size: multiplicador y cuánto falta para que se corte.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

export type ComboBar = {
	set: (combo: number, multiplier: number, seconds: number) -> (),
	setVisible: (visible: boolean) -> (),
}

local ComboBar = {}

function ComboBar.create(parent: Instance): ComboBar
	local track = Widgets.panel(parent, UDim2.fromOffset(300, 28), Theme.colors.cream)
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 84)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.4, 0)
	corner.Parent = fill

	local label = Widgets.label(track, "", 20)
	label.ZIndex = 2

	local draining: Tween? = nil

	local function reset()
		if draining then
			draining:Cancel()
		end
		label.Text = "Keep eating!"
		fill.Size = UDim2.fromScale(0, 1)
	end

	-- La barra se vacía sola: no hace falta que el server avise cada cuadro.
	local function set(combo: number, multiplier: number, seconds: number)
		reset()
		if combo <= 0 or seconds <= 0 then
			return
		end
		label.Text = if multiplier > 1
			then `x{multiplier} FRENZY  •  {combo}`
			else `Combo {combo}`
		fill.BackgroundColor3 = if multiplier > 1 then Theme.colors.berry else Theme.colors.honey
		fill.Size = UDim2.fromScale(1, 1)
		local info = TweenInfo.new(seconds, Enum.EasingStyle.Linear)
		local tween = TweenService:Create(fill, info, { Size = UDim2.fromScale(0, 1) })
		draining = tween
		tween.Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed then
				label.Text = "Keep eating!"
			end
		end)
		tween:Play()
	end

	reset()
	return {
		set = set,
		setVisible = function(visible: boolean)
			track.Visible = visible
			if not visible then
				reset()
			end
		end,
	}
end

return ComboBar
