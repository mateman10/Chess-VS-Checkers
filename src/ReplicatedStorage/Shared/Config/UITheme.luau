--[[
	UITheme — Chess VS Checkers!
	UI ფერები, შრიფტები და ზომები (მხოლოდ კლიენტზე გამოიყენება).
]]

local UITheme = {}

UITheme.Colors = {
	Background = Color3.fromRGB(14, 13, 12),
	Panel = Color3.fromRGB(26, 24, 23),
	PanelLight = Color3.fromRGB(44, 41, 38),
	Stroke = Color3.fromRGB(96, 88, 80),
	Text = Color3.fromRGB(255, 255, 255),
	TextDim = Color3.fromRGB(184, 176, 164),
	Outline = Color3.fromRGB(0, 0, 0),

	-- ჭადრაკი = სპილოს ძვალი + მუქი ზღვისფერი · შაში = შავი + ღვინისფერი
	Chess = Color3.fromRGB(228, 220, 202),
	ChessDark = Color3.fromRGB(30, 70, 78),
	Checkers = Color3.fromRGB(128, 32, 44),
	CheckersDark = Color3.fromRGB(30, 22, 22),

	-- აქცენტები — მშვიდი, კლასიკური
	Gold = Color3.fromRGB(236, 228, 208), -- სპილოს ძვალი (მთავარი აქცენტი)
	GoldDark = Color3.fromRGB(150, 118, 84),
	Green = Color3.fromRGB(70, 150, 140),
	GreenDark = Color3.fromRGB(30, 74, 72),
	Purple = Color3.fromRGB(80, 96, 108),
	PurpleDark = Color3.fromRGB(36, 44, 52),
	Pink = Color3.fromRGB(150, 60, 70),
	Danger = Color3.fromRGB(176, 52, 58),
	Energy = Color3.fromRGB(236, 228, 208),
}

UITheme.Gradients = {
	Chess = { Color3.fromRGB(70, 120, 124), Color3.fromRGB(24, 56, 62) },
	Checkers = { Color3.fromRGB(150, 44, 56), Color3.fromRGB(60, 16, 22) },
	Gold = { Color3.fromRGB(246, 240, 226), Color3.fromRGB(196, 182, 156) },
	Green = { Color3.fromRGB(64, 132, 124), Color3.fromRGB(26, 66, 64) },
	Purple = { Color3.fromRGB(72, 70, 68), Color3.fromRGB(34, 32, 30) },
	Panel = { Color3.fromRGB(40, 37, 34), Color3.fromRGB(18, 17, 16) },
	Danger = { Color3.fromRGB(170, 56, 62), Color3.fromRGB(90, 22, 28) },
}

UITheme.Fonts = {
	Title = Enum.Font.GothamBlack, -- მკვეთრი, „esports“ სტილი
	Body = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Black = Enum.Font.GothamBlack,
}

UITheme.Corner = UDim.new(0, 10)
UITheme.SmallCorner = UDim.new(0, 6)

return UITheme
