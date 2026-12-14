--[[
	BoardState — Chess VS Checkers!
	დაფის მდგომარეობა: ფიგურები, უჯრები, ენერგია, რაუნდი.
	ეს მოდული „სუფთა“ ლოგიკაა (Roblox-ის API-ს არ იყენებს) — მუშაობს სერვერზეც, კლიენტზეც და ტესტებშიც.

	უჯრის ინდექსი: Idx(x, y) = (y - 1) * 8 + x   (1..64)
	Cells[idx] = ფიგურის Id ან 0 (ცარიელი)
]]

local Shared = script.Parent.Parent
local BalanceConfig = require(Shared.Config.BalanceConfig)
local PieceConfig = require(Shared.Config.PieceConfig)
local TileConfig = require(Shared.Config.TileConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)

local SIZE = BalanceConfig.BoardSize

local BoardState = {}
BoardState.Size = SIZE

---------------------------------------------------------------------------
-- კოორდინატები
---------------------------------------------------------------------------
function BoardState.Idx(x: number, y: number): number
	return (y - 1) * SIZE + x
end

function BoardState.XY(i: number): (number, number)
	return (i - 1) % SIZE + 1, (i - 1) // SIZE + 1
end

function BoardState.InBounds(state, x: number, y: number): boolean
	return x >= state.Min and x <= state.Max and y >= state.Min and y <= state.Max
end

function BoardState.Opponent(side: string): string
	return if side == "Chess" then "Checkers" else "Chess"
end

function BoardState.SquareName(i: number): string
	local x, y = BoardState.XY(i)
	return string.sub("ABCDEFGH", x, x) .. tostring(y)
end

---------------------------------------------------------------------------
-- შემთხვევითი რიცხვები (დეტერმინისტული, რომ ბოტიც და სერვერიც ერთნაირად ითვლიდეს)
---------------------------------------------------------------------------
function BoardState.Random(state): number
	state.Seed = (state.Seed * 16807) % 2147483647
	return state.Seed / 2147483647
end

function BoardState.RandomInt(state, a: number, b: number): number
	return a + math.floor(BoardState.Random(state) * (b - a + 1)) % (b - a + 1)
end

---------------------------------------------------------------------------
-- ფიგურები
---------------------------------------------------------------------------
function BoardState.NewPiece(state, side: string, kind: string, x: number, y: number)
	state.NextId += 1
	local piece = {
		Id = state.NextId,
		Side = side,
		Kind = kind,
		X = x,
		Y = y,
		HP = BalanceConfig.StartHP[kind] or 1,
		Stack = 1,
		Moved = false,
		Promoted = false,
		FrozenUntil = 0,
	}
	state.Pieces[piece.Id] = piece
	state.Cells[BoardState.Idx(x, y)] = piece.Id
	return piece
end

function BoardState.PieceAt(state, x: number, y: number)
	if x < 1 or x > SIZE or y < 1 or y > SIZE then
		return nil
	end
	local id = state.Cells[BoardState.Idx(x, y)]
	if id == 0 then
		return nil
	end
	return state.Pieces[id]
end

function BoardState.IsFrozen(state, piece): boolean
	return state.TurnNumber <= piece.FrozenUntil
end

function BoardState.MovePieceTo(state, piece, x: number, y: number)
	state.Cells[BoardState.Idx(piece.X, piece.Y)] = 0
	piece.X = x
	piece.Y = y
	state.Cells[BoardState.Idx(x, y)] = piece.Id
end

function BoardState.RemovePiece(state, piece, toBench: boolean)
	if state.Cells[BoardState.Idx(piece.X, piece.Y)] == piece.Id then
		state.Cells[BoardState.Idx(piece.X, piece.Y)] = 0
	end
	state.Pieces[piece.Id] = nil
	if toBench then
		table.insert(state.Bench[piece.Side], piece.Kind)
	end
end

function BoardState.FindKing(state)
	for _, p in state.Pieces do
		if p.Kind == "King" then
			return p
		end
	end
	return nil
end

function BoardState.CountSide(state, side: string): number
	local n = 0
	for _, p in state.Pieces do
		if p.Side == side then
			n += 1
		end
	end
	return n
end

function BoardState.CountDames(state): number
	local n = 0
	for _, p in state.Pieces do
		if p.Kind == "Dame" then
			n += 1
		end
	end
	return n
end

function BoardState.ArmyHP(state, side: string): number
	local hp = 0
	for _, p in state.Pieces do
		if p.Side == side then
			hp += p.HP
		end
	end
	return hp
end

---------------------------------------------------------------------------
-- მაგიური უჯრები
---------------------------------------------------------------------------
local function mirror(x: number, y: number): (number, number)
	return SIZE + 1 - x, SIZE + 1 - y
end

local function isCrownSquare(x: number, y: number): boolean
	for _, c in TileConfig.CrownTiles do
		if c.X == x and c.Y == y then
			return true
		end
	end
	return false
end

local function placeTiles(state, templateIndex: number?, mystery: boolean)
	local idx = BoardState.Idx
	local templates = TileConfig.Templates
	local tIndex = templateIndex or BoardState.RandomInt(state, 1, #templates)
	state.TemplateIndex = tIndex

	for _, entry in templates[tIndex] do
		local mx, my = mirror(entry.X, entry.Y)
		local a, b = idx(entry.X, entry.Y), idx(mx, my)
		if entry.Type == "Portal" then
			state.Tiles[a] = { Type = "Portal", Pair = b, Active = true, RespawnRound = 0 }
			state.Tiles[b] = { Type = "Portal", Pair = a, Active = true, RespawnRound = 0 }
		else
			state.Tiles[a] = { Type = entry.Type, Active = true, RespawnRound = 0 }
			state.Tiles[b] = { Type = entry.Type, Active = true, RespawnRound = 0 }
		end
	end

	if mystery then
		local free = {}
		for y = 3, 4 do
			for x = 1, SIZE do
				local mx, my = mirror(x, y)
				if not isCrownSquare(x, y) and not state.Tiles[idx(x, y)] and not state.Tiles[idx(mx, my)] then
					table.insert(free, { x, y })
				end
			end
		end
		for _ = 1, TileConfig.MysteryPairs do
			if #free == 0 then
				break
			end
			local pick = table.remove(free, BoardState.RandomInt(state, 1, #free))
			local mx, my = mirror(pick[1], pick[2])
			state.Tiles[idx(pick[1], pick[2])] = { Type = "Mystery", Active = true, RespawnRound = 0 }
			state.Tiles[idx(mx, my)] = { Type = "Mystery", Active = true, RespawnRound = 0 }
		end
	end
end

function BoardState.IsCrownSquare(x: number, y: number): boolean
	return isCrownSquare(x, y)
end

---------------------------------------------------------------------------
-- ახალი თამაში
-- options = {
--   Mode = "Quick" | "Table" | "Bot" | "Party",
--   Seed = number, TemplateIndex = number?,
--   Loadouts = { Chess = {...}, Checkers = {...} },
--   MysteryBoxes = bool, CollapseEnabled = bool,
--   StartEnergy = { Chess = n, Checkers = n }?,
--   Boosters = { Chess = { EnergyDrink = true, BonusShield = true }, Checkers = {...} }?,
-- }
---------------------------------------------------------------------------
function BoardState.New(options)
	options = options or {}
	local startEnergy = options.StartEnergy or BalanceConfig.StartEnergy
	local seed = math.floor(options.Seed or 1234567) % 2147483646 + 1

	local state = {
		Min = 1,
		Max = SIZE,
		CollapseLevel = 0,
		CollapseEnabled = BalanceConfig.CollapseEnabled and options.CollapseEnabled ~= false,
		Cells = table.create(SIZE * SIZE, 0),
		Pieces = {},
		NextId = 0,
		Turn = BalanceConfig.FirstTurnSide,
		Round = 1,
		TurnNumber = 1,
		Energy = { Chess = startEnergy.Chess, Checkers = startEnergy.Checkers },
		UltUses = { Chess = 0, Checkers = 0 },
		AbilityUses = { Chess = {}, Checkers = {} },
		Bench = { Chess = {}, Checkers = {} },
		Tiles = {},
		Goo = {},
		Phase = "Main", -- "Main" | "Chain" | "Extra"
		QuickUsed = false,
		UltUsedThisTurn = false,
		GrandTactic = false,
		Chain = nil, -- { PieceId, Kind = "Hop" | "Storm", Jumped = {}, Hops }
		Extra = nil, -- { Exclude = pieceId, StepOnly = bool }
		SwarmExtraUsed = false,
		Loadouts = options.Loadouts or AbilityConfig.DefaultLoadout,
		Mode = options.Mode or "Quick",
		Winner = nil, -- "Chess" | "Checkers" | "Draw"
		WinReason = nil,
		Seed = seed,
		TemplateIndex = 0,
		Stats = {
			Chess = { Bonks = 0, Cracks = 0, BestCombo = 0, Promotions = 0, Crowns = 0, Abilities = 0 },
			Checkers = { Bonks = 0, Cracks = 0, BestCombo = 0, Promotions = 0, Crowns = 0, Abilities = 0 },
		},
	}

	for _, s in PieceConfig.ChessSetup do
		BoardState.NewPiece(state, "Chess", s.Kind, s.X, s.Y)
	end
	for _, s in PieceConfig.CheckersSetup do
		BoardState.NewPiece(state, "Checkers", s.Kind, s.X, s.Y)
	end

	state.StartHP = { Chess = BoardState.ArmyHP(state, "Chess"), Checkers = BoardState.ArmyHP(state, "Checkers") }

	if BalanceConfig.MagicTilesEnabled ~= false then
		placeTiles(state, options.TemplateIndex, options.MysteryBoxes == true)
	end

	-- ⚗️ Boosters
	local boosters = options.Boosters or {}
	for _, side in { "Chess", "Checkers" } do
		local b = boosters[side]
		if b then
			if b.EnergyDrink then
				state.Energy[side] = math.min(BalanceConfig.MaxEnergy, state.Energy[side] + BalanceConfig.EnergyDrinkAmount)
			end
			if b.BonusShield then
				local target = nil
				if side == "Chess" then
					for _, p in state.Pieces do
						if p.Side == "Chess" and p.Kind == "Bishop" and p.HP < BalanceConfig.MaxHP then
							target = p
							break
						end
					end
				else
					target = BoardState.PieceAt(state, 4, 7)
				end
				if target then
					target.HP = math.min(BalanceConfig.MaxHP, target.HP + 1)
				end
			end
		end
	end

	return state
end

---------------------------------------------------------------------------
-- კლონი (ბოტის ძებნისთვის — სწრაფი)
---------------------------------------------------------------------------
function BoardState.Clone(s)
	local c = table.clone(s)
	c.Cells = table.clone(s.Cells)
	local pieces = {}
	for id, p in s.Pieces do
		pieces[id] = table.clone(p)
	end
	c.Pieces = pieces
	c.Energy = table.clone(s.Energy)
	c.UltUses = table.clone(s.UltUses)
	c.AbilityUses = { Chess = table.clone(s.AbilityUses.Chess), Checkers = table.clone(s.AbilityUses.Checkers) }
	c.Bench = { Chess = table.clone(s.Bench.Chess), Checkers = table.clone(s.Bench.Checkers) }
	local tiles = {}
	for i, t in s.Tiles do
		tiles[i] = table.clone(t)
	end
	c.Tiles = tiles
	c.Goo = table.clone(s.Goo)
	if s.Chain then
		c.Chain = table.clone(s.Chain)
		c.Chain.Jumped = table.clone(s.Chain.Jumped)
	end
	if s.Extra then
		c.Extra = table.clone(s.Extra)
	end
	c.Stats = { Chess = table.clone(s.Stats.Chess), Checkers = table.clone(s.Stats.Checkers) }
	return c
end

---------------------------------------------------------------------------
-- ქსელისთვის (RemoteEvent) უსაფრთხო ასლი: მხოლოდ მასივები და სტრიქონის გასაღებები
---------------------------------------------------------------------------
function BoardState.Serialize(s)
	local pieces = {}
	for _, p in s.Pieces do
		table.insert(pieces, {
			Id = p.Id,
			Side = p.Side,
			Kind = p.Kind,
			X = p.X,
			Y = p.Y,
			HP = p.HP,
			Stack = p.Stack,
			Promoted = p.Promoted,
			Moved = p.Moved,
			Frozen = BoardState.IsFrozen(s, p),
		})
	end
	table.sort(pieces, function(a, b)
		return a.Id < b.Id
	end)

	local tiles = {}
	for i, t in s.Tiles do
		local x, y = BoardState.XY(i)
		table.insert(tiles, { X = x, Y = y, Type = t.Type, Active = t.Active, Pair = t.Pair })
	end

	local jumped = {}
	if s.Chain then
		for id in s.Chain.Jumped do
			table.insert(jumped, id)
		end
	end

	local goo = {}
	for i, expires in s.Goo do
		local x, y = BoardState.XY(i)
		table.insert(goo, { X = x, Y = y, Expires = expires })
	end

	return {
		Min = s.Min,
		Max = s.Max,
		CollapseLevel = s.CollapseLevel,
		CollapseEnabled = s.CollapseEnabled,
		Turn = s.Turn,
		Round = s.Round,
		TurnNumber = s.TurnNumber,
		Energy = table.clone(s.Energy),
		UltUses = table.clone(s.UltUses),
		AbilityUses = { Chess = table.clone(s.AbilityUses.Chess), Checkers = table.clone(s.AbilityUses.Checkers) },
		SpecialUsed = { Chess = s.Stats.Chess.Abilities or 0, Checkers = s.Stats.Checkers.Abilities or 0 },
		Breakthroughs = s.Breakthroughs or 0,
		StartHP = s.StartHP, -- ⭐ კლიენტმა უნდა იცოდეს, რომ ტაქტიკა უკვე გამოყენებულია
		Bench = { Chess = table.clone(s.Bench.Chess), Checkers = table.clone(s.Bench.Checkers) },
		ArmyHP = { Chess = BoardState.ArmyHP(s, "Chess"), Checkers = BoardState.ArmyHP(s, "Checkers") },
		Pieces = pieces,
		Tiles = tiles,
		Goo = goo,
		Phase = s.Phase,
		QuickUsed = s.QuickUsed,
		UltUsedThisTurn = s.UltUsedThisTurn,
		GrandTactic = s.GrandTactic,
		Chain = if s.Chain then { PieceId = s.Chain.PieceId, Kind = s.Chain.Kind, Hops = s.Chain.Hops, Jumped = jumped } else nil,
		Extra = if s.Extra then { Exclude = s.Extra.Exclude, StepOnly = s.Extra.StepOnly } else nil,
		SwarmExtraUsed = s.SwarmExtraUsed,
		Loadouts = { Chess = table.clone(s.Loadouts.Chess), Checkers = table.clone(s.Loadouts.Checkers) },
		Mode = s.Mode,
		Winner = s.Winner,
		WinReason = s.WinReason,
		Collapse1Round = BalanceConfig.Collapse1Round,
		Collapse2Round = BalanceConfig.Collapse2Round,
		FinalRound = BalanceConfig.FinalRound,
	}
end

---------------------------------------------------------------------------
-- კლიენტზე: სერიალიზებულიდან სრული state (ლოკალური მონიშვნებისთვის)
---------------------------------------------------------------------------
function BoardState.Deserialize(d)
	local s = {
		Min = d.Min,
		Max = d.Max,
		CollapseLevel = d.CollapseLevel,
		CollapseEnabled = d.CollapseEnabled,
		Cells = table.create(SIZE * SIZE, 0),
		Pieces = {},
		NextId = 0,
		Turn = d.Turn,
		Round = d.Round,
		TurnNumber = d.TurnNumber,
		Energy = table.clone(d.Energy),
		UltUses = table.clone(d.UltUses),
		AbilityUses = { Chess = table.clone(d.AbilityUses.Chess), Checkers = table.clone(d.AbilityUses.Checkers) },
		Bench = { Chess = table.clone(d.Bench.Chess), Checkers = table.clone(d.Bench.Checkers) },
		Tiles = {},
		Goo = {},
		Phase = d.Phase,
		QuickUsed = d.QuickUsed,
		UltUsedThisTurn = d.UltUsedThisTurn,
		GrandTactic = d.GrandTactic,
		Chain = nil,
		Extra = if d.Extra then { Exclude = d.Extra.Exclude, StepOnly = d.Extra.StepOnly } else nil,
		SwarmExtraUsed = d.SwarmExtraUsed,
		Loadouts = d.Loadouts,
		Mode = d.Mode,
		Breakthroughs = d.Breakthroughs or 0,
		StartHP = d.StartHP,
		Winner = d.Winner,
		WinReason = d.WinReason,
		Seed = 1,
		TemplateIndex = 0,
		Stats = {
			Chess = { Bonks = 0, Cracks = 0, BestCombo = 0, Promotions = 0, Crowns = 0, Abilities = d.SpecialUsed and d.SpecialUsed.Chess or 0 },
			Checkers = { Bonks = 0, Cracks = 0, BestCombo = 0, Promotions = 0, Crowns = 0, Abilities = d.SpecialUsed and d.SpecialUsed.Checkers or 0 },
		},
	}
	for _, p in d.Pieces do
		local piece = {
			Id = p.Id,
			Side = p.Side,
			Kind = p.Kind,
			X = p.X,
			Y = p.Y,
			HP = p.HP,
			Stack = p.Stack,
			Moved = p.Moved,
			Promoted = p.Promoted,
			FrozenUntil = if p.Frozen then d.TurnNumber else 0,
		}
		s.Pieces[p.Id] = piece
		s.Cells[BoardState.Idx(p.X, p.Y)] = p.Id
		s.NextId = math.max(s.NextId, p.Id)
	end
	if d.Chain then
		s.Chain = { PieceId = d.Chain.PieceId, Kind = d.Chain.Kind, Hops = d.Chain.Hops, Jumped = {} }
		for _, id in d.Chain.Jumped or {} do
			s.Chain.Jumped[id] = true
		end
	end
	for _, t in d.Tiles do
		s.Tiles[BoardState.Idx(t.X, t.Y)] = { Type = t.Type, Active = t.Active, Pair = t.Pair, RespawnRound = 0 }
	end
	for _, g in d.Goo do
		s.Goo[BoardState.Idx(g.X, g.Y)] = g.Expires
	end
	return s
end

return BoardState
