--[[
	LightingService — Chess VS Checkers!
	„ღამის არენის“ ატმოსფერო (ოქრო + ელექტრო-ლურჯი): Atmosphere, Bloom, SunRays, ColorCorrection, DepthOfField, Sky, Clouds.
]]

local Lighting = game:GetService("Lighting")

local LightingService = {}

local function ensure(className: string, parent: Instance, name: string?)
	local existing = parent:FindFirstChildOfClass(className)
	if existing then
		return existing
	end
	local obj = Instance.new(className)
	if name then
		obj.Name = name
	end
	obj.Parent = parent
	return obj
end

function LightingService.Init()
	-- Future განათება (თუ Studio-ს Properties-ში უკვე არ არის დაყენებული)
	pcall(function()
		(Lighting :: any).Technology = Enum.Technology.Future
	end)

	Lighting.Ambient = Color3.fromRGB(76, 72, 68)
	Lighting.OutdoorAmbient = Color3.fromRGB(125, 125, 128)
	Lighting.Brightness = 2.2
	Lighting.ClockTime = 14
	Lighting.GeographicLatitude = 24
	Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
	Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.85
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.35
	Lighting.ExposureCompensation = 0

	local atmosphere = ensure("Atmosphere", Lighting)
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.18
	atmosphere.Color = Color3.fromRGB(206, 202, 196)
	atmosphere.Decay = Color3.fromRGB(100, 100, 104)
	atmosphere.Glare = 0
	atmosphere.Haze = 1.2

	local sky = ensure("Sky", Lighting)
	sky.SunAngularSize = 16
	sky.MoonAngularSize = 9
	sky.StarCount = 3500
	sky.CelestialBodiesShown = true

	local bloom = ensure("BloomEffect", Lighting)
	bloom.Intensity = 0.15
	bloom.Size = 12
	bloom.Threshold = 2

	local rays = ensure("SunRaysEffect", Lighting)
	rays.Intensity = 0
	rays.Spread = 0.65

	local cc = ensure("ColorCorrectionEffect", Lighting)
	cc.Saturation = -0.15
	cc.Contrast = 0.1
	cc.Brightness = 0.02
	cc.TintColor = Color3.fromRGB(255, 255, 255)

	local dof = ensure("DepthOfFieldEffect", Lighting)
	dof.FarIntensity = 0.18
	dof.FocusDistance = 70
	dof.InFocusRadius = 90
	dof.NearIntensity = 0

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.55
		clouds.Color = Color3.fromRGB(235, 235, 235)
		clouds.Parent = terrain
	end
end

return LightingService
