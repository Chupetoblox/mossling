--!strict
-- Lo que se ve de la pelea: el salto, el mareo con su punto débil y las patas perdidas.

local Theme = require(script.Parent.Parent.ui.Theme)
local Props = require(script.Parent.Parent.world.Props)
local Rig = require(script.Parent.Rig)

local LEAP_HEIGHT = 20
local LEAP_SECONDS = 0.45
local MARKER_HEIGHT = 22

local BossView = {}

local mode = "move"
local changedAt = 0
local hits = 0
local marker: Part? = nil

local function createMarker(): Part
	local part = Props.ellipsoid(workspace, Vector3.one * 4, CFrame.identity, Theme.colors.honey)
	part.Name = "WeakSpot"
	part.Material = Enum.Material.Neon
	part.CastShadow = false
	return part
end

function BossView.clear()
	mode, hits = "move", 0
	if marker then
		marker:Destroy()
		marker = nil
	end
end

function BossView.set(newMode: string, newHits: number)
	if newMode ~= mode then
		mode, changedAt = newMode, os.clock()
	end
	hits = newHits
end

local function height(now: number): number
	if mode == "leap" then
		return math.sin(math.clamp((now - changedAt) / LEAP_SECONDS, 0, 1) * math.pi) * LEAP_HEIGHT
	elseif mode == "stunned" then
		return -1.2
	end
	return math.abs(math.sin(now * 3)) * 0.5
end

-- Tiembla al prepararse, se bambolea mareada y salta hacia atrás al recibir el golpe.
local function wobble(now: number): CFrame
	if mode == "windup" then
		return CFrame.new(math.sin(now * 60) * 0.35, 0, 0)
	elseif mode == "stunned" then
		return CFrame.Angles(0, 0, math.sin(now * 5) * 0.16)
	elseif mode == "recoil" then
		return CFrame.Angles(math.sin(now * 25) * 0.2, 0, 0)
	end
	return CFrame.identity
end

local function showMarker(position: Vector3, now: number)
	if mode ~= "stunned" then
		if marker then
			marker:Destroy()
			marker = nil
		end
		return
	end
	local part = marker or createMarker()
	marker = part
	part.Size = Vector3.one * (4 + math.sin(now * 8) * 0.7)
	part.Position = position + Vector3.new(0, MARKER_HEIGHT, 0)
end

-- Postura del jefe en este cuadro, a partir de su posición y orientación.
function BossView.pose(rig: Rig.Rig, position: Vector3, heading: CFrame, now: number): CFrame
	Rig.hideGroups(rig, hits)
	showMarker(position, now)
	return CFrame.new(position + Vector3.new(0, height(now), 0)) * heading * wobble(now)
end

return BossView
