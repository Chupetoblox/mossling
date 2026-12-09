--!strict
-- Beneficios de los pases. Se calculan en vivo y nunca se guardan.

local Balance = require("../config/Balance")

export type Perks = {
	dnaMultiplier: number,
	terrariumSlots: number,
}

local Perks = {}

function Perks.from(doubleDna: boolean, bigTerrarium: boolean): Perks
	local terrarium = Balance.terrarium
	return {
		dnaMultiplier = if doubleDna then 2 else 1,
		terrariumSlots = terrarium.slots + (if bigTerrarium then terrarium.passSlots else 0),
	}
end

Perks.none = Perks.from(false, false)

return Perks
