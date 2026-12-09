--!strict
-- Recibos ya entregados, para no dar dos veces la misma compra.

local ProfileSchema = require("./ProfileSchema")

local KEPT = 100

local Receipts = {}

function Receipts.has(data: ProfileSchema.ProfileData, purchaseId: string): boolean
	return table.find(data.receipts, purchaseId) ~= nil
end

-- Entrega un revivir por recibo; devuelve false si ese recibo ya estaba.
function Receipts.grantRevive(data: ProfileSchema.ProfileData, purchaseId: string): boolean
	if Receipts.has(data, purchaseId) then
		return false
	end
	data.reviveTokens += 1
	table.insert(data.receipts, purchaseId)
	while #data.receipts > KEPT do
		table.remove(data.receipts, 1)
	end
	return true
end

return Receipts
