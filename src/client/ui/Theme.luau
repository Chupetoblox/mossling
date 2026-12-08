--!strict
-- Paleta y tipografía de la interfaz: cálida y redondeada.

local Theme = {}

Theme.font = Enum.Font.FredokaOne

Theme.colors = {
	cream = Color3.fromRGB(255, 246, 228),
	cocoa = Color3.fromRGB(96, 62, 58),
	honey = Color3.fromRGB(255, 190, 62),
	berry = Color3.fromRGB(232, 108, 118),
	leaf = Color3.fromRGB(128, 190, 90),
}

-- Alto de referencia: la UI se escala desde acá para que se lea igual en celular.
Theme.referenceHeight = 720
Theme.minScale = 0.6
Theme.maxScale = 1.4

return Theme
