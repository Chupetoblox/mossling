--!strict
-- Coreografía de la entrada: el salto al portal y la caída en la pradera.

local TweenService = game:GetService("TweenService")

local EntryShots = {}

EntryShots.diveSeconds = 1.25
EntryShots.fallSeconds = 0.7
EntryShots.arriveSeconds = 1.5

-- Pausa agachado antes de saltar.
local CROUCH_SECONDS = 0.25
local DROP_HEIGHT = 32

local function ease(alpha: number, style: Enum.EasingStyle, way: Enum.EasingDirection): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), style, way)
end

-- Bicho en el salto: arco hasta el centro del portal, girando y achicándose.
function EntryShots.leap(from: Vector3, portal: Vector3, time: number): (CFrame, number)
	local facing = CFrame.lookAt(from, Vector3.new(portal.X, from.Y, portal.Z)).Rotation
	if time < CROUCH_SECONDS then
		local squash = math.sin(time / CROUCH_SECONDS * math.pi / 2)
		return CFrame.new(from) * facing, 1 - 0.2 * squash
	end
	local flight = (time - CROUCH_SECONDS) / (EntryShots.diveSeconds - CROUCH_SECONDS)
	local alpha = ease(flight, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	local position = from:Lerp(portal, alpha) + Vector3.new(0, math.sin(alpha * math.pi) * 7, 0)
	local spin = CFrame.Angles(0, 0, alpha * math.pi * 4)
	-- Se achica recién al final, cuando se lo traga el remolino.
	local swallowed = math.clamp((alpha - 0.65) / 0.35, 0, 1)
	return CFrame.new(position) * facing * spin, 1 - 0.95 * swallowed
end

-- Se acomoda a un costado del portal y avanza hacia él.
function EntryShots.diveCamera(start: CFrame, portal: Vector3, time: number): CFrame
	local blend = ease(time / 0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local push = ease((time - 0.4) / 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local offset = Vector3.new(10, 4, 20):Lerp(Vector3.new(3, 1, 11), push)
	return start:Lerp(CFrame.lookAt(portal + offset, portal), blend)
end

-- Bicho que cae del cielo y rebota al tocar el suelo.
function EntryShots.drop(ground: CFrame, time: number): (CFrame, number)
	local fall = ease(time / EntryShots.fallSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	if fall < 1 then
		return ground * CFrame.new(0, DROP_HEIGHT * (1 - fall), 0), 1
	end
	local bounce = (time - EntryShots.fallSeconds) / 0.3
	local squash = if bounce < 1 then math.sin(bounce * math.pi) * 0.3 else 0
	return ground, 1 + squash
end

-- Desde muy arriba hasta la posición normal detrás del bicho.
function EntryShots.arriveCamera(
	ground: CFrame,
	distance: number,
	lift: number,
	time: number
): CFrame
	local alpha =
		ease(time / EntryShots.arriveSeconds, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local focus = ground.Position + Vector3.new(0, lift, 0)
	local near = Vector3.new(0, distance * 0.34, distance * 0.94)
	local far = Vector3.new(45, 75, 80)
	return CFrame.lookAt(focus + far:Lerp(near, alpha), focus)
end

return EntryShots
