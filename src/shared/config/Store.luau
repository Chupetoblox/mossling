--!strict
-- Lo que se vende. Un id en 0 es un artículo todavía no creado: no se ofrece.

export type Kind = "product" | "pass"

export type Item = {
	key: string,
	kind: Kind,
	id: number,
	-- Precio de referencia; en el juego se muestra el que informa Roblox.
	price: number,
	icon: string,
	name: string,
	pitch: string,
	-- Lo que recién se muestra a quien ya lo tiene.
	revealedName: string?,
	revealedIcon: string?,
}

local Store = {}

Store.revive = {
	key = "revive",
	kind = "product",
	id = 3741864340,
	price = 49,
	icon = "💖",
	name = "Second Chance",
	pitch = "Get back up and keep your size and form",
} :: Item

Store.doubleDna = {
	key = "doubleDna",
	kind = "pass",
	id = 2113869367,
	price = 199,
	icon = "🧬",
	name = "2x DNA",
	pitch = "Runs and your terrarium pay double, forever",
} :: Item

Store.bigTerrarium = {
	key = "bigTerrarium",
	kind = "pass",
	id = 2114321385,
	price = 149,
	icon = "🏡",
	name = "Big Terrarium",
	pitch = "4 more homes: more bugs earning DNA",
} :: Item

-- Forma secreta: solo cambia el aspecto, nunca las estadísticas.
Store.trex = {
	key = "trex",
	kind = "pass",
	id = 2114037286,
	price = 199,
	icon = "❓",
	name = "Secret Form",
	pitch = "An exclusive new look. Same powers, way more style",
	revealedName = "T-Rex",
	revealedIcon = "🦖",
} :: Item

Store.ordered = { Store.trex, Store.doubleDna, Store.bigTerrarium, Store.revive } :: { Item }

-- Tiempos de la oferta de revivir.
Store.offer = {
	seconds = 10,
	-- Con la ventana de compra de Roblox abierta se espera más.
	purchaseSeconds = 90,
	invulnerableSeconds = 3,
	-- Lo que lastima y esté a esta distancia se aleja al revivir.
	clearRadius = 28,
}

function Store.isAvailable(item: Item): boolean
	return item.id > 0
end

return Store
