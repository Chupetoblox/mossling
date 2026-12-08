--!strict
-- Reproduce un sonido suelto de la interfaz y lo libera al terminar.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared.config.Audio)

local MAX_SECONDS = 8

local Sounds = {}

function Sounds.play(cue: Audio.Cue)
	local sound = Instance.new("Sound")
	sound.SoundId = `rbxassetid://{cue.assetId}`
	sound.Volume = cue.volume
	sound.PlaybackSpeed = cue.speed
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, MAX_SECONDS)
end

return Sounds
