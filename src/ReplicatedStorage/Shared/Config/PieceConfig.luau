--[[
	PieceConfig — Chess VS Checkers!
	ფიგურების აღწერა და საწყისი განლაგება.
	კოორდინატები: X = სვეტი (1..8 = A..H), Y = რიგი (1..8). ჭადრაკი ქვემოთაა (Y 1-2), შაში ზემოთ (Y 7-8).
]]

local PieceConfig = {}

PieceConfig.Kinds = {
	King = { Side = "Chess", DisplayName = "King", Short = "K", Value = 0 },
	Queen = { Side = "Chess", DisplayName = "Queen", Short = "Q", Value = 9 },
	Rook = { Side = "Chess", DisplayName = "Rook", Short = "R", Value = 5 },
	Bishop = { Side = "Chess", DisplayName = "Bishop", Short = "B", Value = 3.2 },
	Knight = { Side = "Chess", DisplayName = "Knight", Short = "N", Value = 3 },
	Pawn = { Side = "Chess", DisplayName = "Pawn", Short = "P", Value = 1 },
	Man = { Side = "Checkers", DisplayName = "Checker", Short = "o", Value = 1.8 },
	Dame = { Side = "Checkers", DisplayName = "Dame", Short = "D", Value = 5.5 },
}

PieceConfig.ChessSetup = {
	{ Kind = "Rook", X = 1, Y = 1 },
	{ Kind = "Knight", X = 2, Y = 1 },
	{ Kind = "Bishop", X = 3, Y = 1 },
	{ Kind = "Queen", X = 4, Y = 1 },
	{ Kind = "King", X = 5, Y = 1 },
	{ Kind = "Bishop", X = 6, Y = 1 },
	{ Kind = "Knight", X = 7, Y = 1 },
	{ Kind = "Rook", X = 8, Y = 1 },
}
-- ♙ სრული ჭადრაკი: 8 პაიკი
for x = 1, 8 do
	table.insert(PieceConfig.ChessSetup, { Kind = "Pawn", X = x, Y = 2 })
end

-- 🐝 24 ქვა: რიგები 6–8 სავსე (ბალანსი ბოტების ტესტით, 16 ფიგურის წინააღმდეგ)
PieceConfig.CheckersSetup = {}
for y = 6, 8 do
	for x = 1, 8 do
		table.insert(PieceConfig.CheckersSetup, { Kind = "Man", X = x, Y = y })
	end
end

PieceConfig.SideNames = {
	Chess = "Royal Court",
	Checkers = "Checker Swarm",
}

return PieceConfig
