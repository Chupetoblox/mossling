--!strict
-- Preset de iluminación propio: luz baja cálida, bruma suave y profundidad macro.
-- Cada entrada se aplica como propiedades de Lighting o de un efecto hijo.

local GoldenHour = {}

GoldenHour.lighting = {
	ClockTime = 17.3,
	GeographicLatitude = 20,
	Brightness = 2.8,
	Ambient = Color3.fromRGB(142, 112, 118),
	OutdoorAmbient = Color3.fromRGB(174, 142, 138),
	ColorShift_Top = Color3.fromRGB(255, 190, 108),
	EnvironmentDiffuseScale = 0.6,
	EnvironmentSpecularScale = 0.4,
	ExposureCompensation = 0.08,
	ShadowSoftness = 0.35,
}

GoldenHour.effects = {
	{
		className = "Atmosphere",
		properties = {
			Density = 0.36,
			Offset = 0.25,
			Color = Color3.fromRGB(255, 200, 154),
			Decay = Color3.fromRGB(206, 122, 108),
			Glare = 0.8,
			Haze = 2.2,
		},
	},
	{
		className = "ColorCorrectionEffect",
		properties = {
			Brightness = 0.02,
			Contrast = 0.07,
			Saturation = 0.12,
			TintColor = Color3.fromRGB(255, 240, 222),
		},
	},
	{ className = "BloomEffect", properties = { Intensity = 0.45, Size = 28, Threshold = 1.6 } },
	{ className = "SunRaysEffect", properties = { Intensity = 0.08, Spread = 0.8 } },
	{
		className = "DepthOfFieldEffect",
		properties = {
			FarIntensity = 0.28,
			NearIntensity = 0,
			FocusDistance = 40,
			InFocusRadius = 60,
		},
	},
	{ className = "Sky", properties = { SunAngularSize = 18 } },
} :: { { className: string, properties: { [string]: any } } }

return GoldenHour
