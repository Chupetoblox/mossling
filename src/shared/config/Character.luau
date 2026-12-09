--!strict
-- Cuerpo físico del bicho: fijo, el crecimiento es solo visual y no rompe colisiones.

local Character = {}

Character.hitboxSize = Vector3.new(2.4, 2.4, 2.4)
Character.hipHeight = 0.4
Character.respawnSeconds = 2
-- Atributo del personaje con el Size actual (lo escribe solo el server).
Character.sizeAttribute = "BugSize"
-- Forma actual del bicho (lo escribe solo el server).
Character.formAttribute = "BugForm"

-- Atributos del jugador que describen su terrario del hub.
Character.terrariumAttribute = "Terrarium"
Character.plotAttribute = "TerrariumPlot"
-- Aspecto comprado que reemplaza al de la forma (lo escribe solo el server).
Character.skinAttribute = "BugSkin"
-- Pases que tiene el jugador, para la tienda, el hub y el terrario.
Character.passAttributes = {
	doubleDna = "PassDoubleDna",
	bigTerrarium = "PassBigTerrarium",
	trex = "PassTrex",
}

return Character
