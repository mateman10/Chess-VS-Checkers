--[[
	TileConfig — Chess VS Checkers!
	მაგიური უჯრები. ყველა შაბლონი ავტომატურად სარკისებურია: (X, Y) → (9-X, 9-Y),
	ამიტომ თითოეულ გუნდს თანაბარ მანძილზე აქვს ყველა უჯრა.
]]

local TileConfig = {}

TileConfig.Types = {
	Crown = { Name = "Crown Tile", Icon = "👑", Color = "#969696" },
	Crystal = { Name = "Energy Crystal", Icon = "⚡", Color = "#c8c8c8" },
	Portal = { Name = "Portal", Icon = "🌀", Color = "#6e6e6e" },
	Ice = { Name = "Ice Slide", Icon = "❄️", Color = "#d7d7d7" },
	Mystery = { Name = "Mystery Box", Icon = "❓", Color = "#828282" },
}

-- ცენტრალური 4 უჯრა (მუდმივი)
TileConfig.CrownTiles = {
	{ X = 4, Y = 4 },
	{ X = 5, Y = 4 },
	{ X = 4, Y = 5 },
	{ X = 5, Y = 5 },
}

-- 12 შაბლონი. თითოეული ჩანაწერი ჭადრაკის ნახევარზეა (Y = 3..4) და სარკისებურად ემატება შაშის ნახევარზე.
-- Portal-ის წყვილი: (X, Y) ↔ (9-X, 9-Y)
TileConfig.Templates = {
	{ { Type = "Crystal", X = 2, Y = 4 }, { Type = "Portal", X = 7, Y = 3 } },
	{ { Type = "Crystal", X = 7, Y = 4 }, { Type = "Portal", X = 2, Y = 3 } },
	{ { Type = "Crystal", X = 3, Y = 3 }, { Type = "Ice", X = 6, Y = 4 } },
	{ { Type = "Crystal", X = 6, Y = 3 }, { Type = "Ice", X = 3, Y = 4 } },
	{ { Type = "Crystal", X = 1, Y = 4 }, { Type = "Portal", X = 6, Y = 3 } },
	{ { Type = "Crystal", X = 8, Y = 4 }, { Type = "Portal", X = 3, Y = 3 } },
	{ { Type = "Crystal", X = 2, Y = 3 }, { Type = "Ice", X = 7, Y = 4 } },
	{ { Type = "Crystal", X = 7, Y = 3 }, { Type = "Ice", X = 2, Y = 4 } },
	{ { Type = "Crystal", X = 3, Y = 4 }, { Type = "Portal", X = 8, Y = 3 } },
	{ { Type = "Crystal", X = 6, Y = 4 }, { Type = "Portal", X = 1, Y = 3 } },
	{ { Type = "Crystal", X = 4, Y = 3 }, { Type = "Ice", X = 1, Y = 4 } },
	{ { Type = "Crystal", X = 5, Y = 3 }, { Type = "Ice", X = 8, Y = 4 } },
}

-- Mystery Box-ების რაოდენობა (წყვილებში), როცა ჩართულია (Party / Bot Easy)
TileConfig.MysteryPairs = 2

-- Mystery Box-ის ეფექტების ალბათობები (ჯამი = 1)
TileConfig.MysteryWeights = {
	{ Effect = "Energy", Weight = 0.3 },
	{ Effect = "Shield", Weight = 0.25 },
	{ Effect = "Teleport", Weight = 0.25 },
	{ Effect = "Confetti", Weight = 0.2 },
}

return TileConfig
