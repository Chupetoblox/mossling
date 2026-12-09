--!strict
-- Terrarios de los jugadores, en anillos alrededor del punto de aparición del hub.

local TerrariumLayout = {}

TerrariumLayout.firstRadius = 40
TerrariumLayout.spacing = 26
-- Ángulo libre a cada lado del portal, en radianes.
TerrariumLayout.portalGap = 0.75
TerrariumLayout.plotRadius = 9
-- Los habitantes son miniaturas: base + extra según su Size, por el cuerpo de su forma.
TerrariumLayout.residentBaseScale = 0.9
TerrariumLayout.residentScalePerGrowth = 0.1

return TerrariumLayout
