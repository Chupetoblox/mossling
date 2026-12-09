--!strict
-- Curvas y economía global.

local Balance = {}

-- Escala visual del bicho: crece rápido al principio y tiende a maxScale.
Balance.visualScale = {
	minScale = 1,
	maxScale = 3.2,
	halfSize = 800,
}

Balance.runReward = {
	dnaPerSize = 0.04,
	victoryBonus = 50,
}

Balance.terrarium = {
	slots = 4,
	-- Lugares extra del pase Big Terrarium.
	passSlots = 4,
	-- Cada punto de Size suma este porcentaje al ADN/s de la forma.
	sizeBonusPerPoint = 0.0002,
	offlineCapSeconds = 8 * 60 * 60,
	offlineEfficiency = 0.5,
}

return Balance
