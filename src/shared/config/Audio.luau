--!strict
-- Sonidos de la biblioteca de Roblox (Pro Sound Effects, uso permitido en experiencias).

export type Cue = {
	assetId: number,
	volume: number,
	speed: number,
}

local Audio = {}

Audio.cocoon = { assetId = 9125635005, volume = 0.6, speed = 0.9 } :: Cue
Audio.reveal = { assetId = 9125635650, volume = 0.9, speed = 1.15 } :: Cue

return Audio
