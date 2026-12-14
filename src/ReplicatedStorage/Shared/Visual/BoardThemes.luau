--[[
	BoardThemes — Chess VS Checkers!
	დაფის თემები (მაღაზიაში იყიდება ეტაპი 4-ში). თითოეული მოთამაშე ხედავს თავის თემას.
]]

local M = Enum.Material

local BoardThemes = {}

BoardThemes.Themes = {
	ClassicWood = {
		Name = "Classic Wood",
		Light = Color3.fromRGB(232, 210, 172), LightMat = M.Wood,
		Dark = Color3.fromRGB(139, 90, 60), DarkMat = M.Wood,
		Frame = Color3.fromRGB(59, 36, 22), FrameMat = M.Wood,
		Grout = Color3.fromRGB(40, 25, 15),
		Trim = Color3.fromRGB(59, 36, 22),
		Glow = Color3.fromRGB(59, 36, 22),
		Coord = Color3.fromRGB(232, 210, 172),
	},
	NeonGrid = {
		Name = "Tournament",
		Light = Color3.fromRGB(236, 236, 210), LightMat = M.SmoothPlastic,
		Dark = Color3.fromRGB(110, 142, 80), DarkMat = M.SmoothPlastic,
		Frame = Color3.fromRGB(40, 36, 30), FrameMat = M.Wood,
		Grout = Color3.fromRGB(28, 26, 22),
		Trim = Color3.fromRGB(40, 36, 30),
		Glow = Color3.fromRGB(40, 36, 30),
		Coord = Color3.fromRGB(236, 236, 210),
	},
	CandyLand = {
		Name = "Midnight Slate",
		Light = Color3.fromRGB(140, 142, 146), LightMat = M.Slate,
		Dark = Color3.fromRGB(36, 37, 40), DarkMat = M.Slate,
		Frame = Color3.fromRGB(22, 22, 24), FrameMat = M.Metal,
		Grout = Color3.fromRGB(12, 12, 14),
		Trim = Color3.fromRGB(22, 22, 24),
		Glow = Color3.fromRGB(22, 22, 24),
		Coord = Color3.fromRGB(190, 190, 194),
	},
	IceKingdom = {
		Name = "Marble",
		Light = Color3.fromRGB(230, 228, 222), LightMat = M.Marble,
		Dark = Color3.fromRGB(54, 54, 58), DarkMat = M.Marble,
		Frame = Color3.fromRGB(30, 30, 32), FrameMat = M.Granite,
		Grout = Color3.fromRGB(18, 18, 20),
		Trim = Color3.fromRGB(30, 30, 32),
		Glow = Color3.fromRGB(30, 30, 32),
		Coord = Color3.fromRGB(230, 228, 222),
	},
	Galaxy = {
		Name = "Granite",
		Light = Color3.fromRGB(156, 150, 142), LightMat = M.Granite,
		Dark = Color3.fromRGB(72, 68, 64), DarkMat = M.Granite,
		Frame = Color3.fromRGB(40, 38, 36), FrameMat = M.Slate,
		Grout = Color3.fromRGB(26, 24, 22),
		Trim = Color3.fromRGB(40, 38, 36),
		Glow = Color3.fromRGB(40, 38, 36),
		Coord = Color3.fromRGB(210, 206, 200),
	},
	RoyalGold = {
		Name = "Royal Walnut",
		Light = Color3.fromRGB(206, 176, 136), LightMat = M.Wood,
		Dark = Color3.fromRGB(88, 54, 34), DarkMat = M.WoodPlanks,
		Frame = Color3.fromRGB(28, 18, 12), FrameMat = M.Wood,
		Grout = Color3.fromRGB(18, 12, 8),
		Trim = Color3.fromRGB(28, 18, 12),
		Glow = Color3.fromRGB(28, 18, 12),
		Coord = Color3.fromRGB(206, 176, 136),
	},
}

BoardThemes.Default = "ClassicWood"

function BoardThemes.Get(id: string?)
	return BoardThemes.Themes[id or BoardThemes.Default] or BoardThemes.Themes[BoardThemes.Default]
end

return BoardThemes
