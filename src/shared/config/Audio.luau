--!strict
--[[
	Sonidos de las bibliotecas licenciadas que Roblox ofrece para experiencias:
	APM Music (música y remates) y Pro Sound Effects (efectos).
	Los volúmenes compensan que cada grabación viene con un nivel distinto.
]]

export type Cue = {
	assetId: number,
	volume: number,
	speed: number,
	-- Variación aleatoria de velocidad para que las repeticiones no suenen iguales.
	jitter: number?,
	-- Segundos mínimos entre dos reproducciones.
	gap: number?,
	-- Cuántas pueden superponerse.
	voices: number?,
}

local Audio = {}

-- Música en loop. "Twilight Blue" y "Riding Into The Sunset" (APM).
Audio.hubMusic = { assetId = 1842361805, volume = 0.28, speed = 1 } :: Cue
Audio.runMusic = { assetId = 9046533474, volume = 0.5, speed = 1 } :: Cue
-- Cuánto baja la música bajo una cinemática o un remate.
Audio.duckedMusic = 0.25
Audio.musicFadeSeconds = 1.2

Audio.eat = {
	assetId = 9119668978,
	volume = 0.35,
	speed = 1.55,
	jitter = 0.15,
	gap = 0.06,
	voices = 4,
} :: Cue
Audio.poof = {
	assetId = 9114809416,
	volume = 1.1,
	speed = 1.5,
	jitter = 0.2,
	gap = 0.08,
	voices = 4,
} :: Cue
Audio.hurt = { assetId = 9113529826, volume = 1.3, speed = 1.35, jitter = 0.1, gap = 0.5 } :: Cue
Audio.levelUp = { assetId = 9125635650, volume = 0.45, speed = 1.6 } :: Cue
Audio.upgrade = { assetId = 9125635650, volume = 0.5, speed = 1.3 } :: Cue
Audio.cocoon = { assetId = 9125635005, volume = 0.6, speed = 0.9 } :: Cue
Audio.reveal = { assetId = 9125635650, volume = 0.9, speed = 1.15 } :: Cue
-- Embestida y golpe al jefe: el mismo soplido, agudo y grave.
Audio.dash = { assetId = 9114809416, volume = 0.7, speed = 2.3, jitter = 0.1 } :: Cue
Audio.bossHit = { assetId = 9114809416, volume = 1.8, speed = 0.7 } :: Cue
-- Remates de APM: aparición del jefe, victoria y derrota.
Audio.boss = { assetId = 9042321568, volume = 0.7, speed = 0.9 } :: Cue
Audio.victory = { assetId = 1841324037, volume = 0.5, speed = 1 } :: Cue
Audio.defeat = { assetId = 9045488605, volume = 1, speed = 1 } :: Cue

return Audio
