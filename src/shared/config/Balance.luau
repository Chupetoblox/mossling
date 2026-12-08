--!strict
-- Curvas y economía global.

local Balance = {}

-- XP necesaria para pasar del nivel L al L+1: base * growth^(L-1).
Balance.xp = {
	base = 6,
	growth = 1.26,
}

-- Escala visual del bicho: crece rápido al principio y tiende a maxScale.
Balance.visualScale = {
	minScale = 1,
	maxScale = 3.2,
	halfSize = 80,
}

Balance.runReward = {
	dnaPerSize = 0.5,
	victoryBonus = 50,
}

Balance.terrarium = {
	slots = 4,
	-- Cada punto de Size suma este porcentaje al ADN/s de la forma.
	sizeBonusPerPoint = 0.002,
	offlineCapSeconds = 8 * 60 * 60,
	offlineEfficiency = 0.5,
}

return Balance
