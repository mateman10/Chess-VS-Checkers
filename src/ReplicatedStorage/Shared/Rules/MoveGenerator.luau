--[[
	MoveGenerator — Chess VS Checkers!
	ლეგალური სვლების გენერაცია ჭადრაკის ფიგურებისა და შაშის ქვებისთვის.

	სვლის ფორმატი:
	  { Type = "Move", PieceId, From = idx, To = idx, Over = idx?, Capture = pieceId?, Promotion = bool? }
	  Over      → შაშის გადახტომა (ვისზე გადახტა)
	  Capture   → ჭადრაკის თავდასხმა (ვინ დგას To-ზე)
]]

local Rules = script.Parent
local BoardState = require(Rules.BoardState)
local BalanceConfig = require(Rules.Parent.Config.BalanceConfig)

local Idx = BoardState.Idx
local InBounds = BoardState.InBounds

local MoveGenerator = {}

local ORTHO = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local DIAG = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local ALL8 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local KNIGHT = { { 1, 2 }, { 2, 1 }, { 2, -1 }, { 1, -2 }, { -1, -2 }, { -2, -1 }, { -2, 1 }, { -1, 2 } }

MoveGenerator.DIAG = DIAG
MoveGenerator.ALL8 = ALL8

-- ჭადრაკი წინ მიდის +Y მიმართულებით, შაში −Y მიმართულებით
MoveGenerator.Forward = { Chess = 1, Checkers = -1 }

local function addMove(out, piece, toX, toY, extra)
	local m = {
		Type = "Move",
		PieceId = piece.Id,
		From = Idx(piece.X, piece.Y),
		To = Idx(toX, toY),
	}
	if extra then
		for k, v in extra do
			m[k] = v
		end
	end
	table.insert(out, m)
end

---------------------------------------------------------------------------
-- ♟️ ჭადრაკი
---------------------------------------------------------------------------
local function chessTarget(state, piece, x, y)
	-- აბრუნებს: "empty" | "enemy" | "blocked"
	if not InBounds(state, x, y) then
		return "blocked", nil
	end
	local id = state.Cells[Idx(x, y)]
	if id == 0 then
		return "empty", nil
	end
	local other = state.Pieces[id]
	if other.Side ~= piece.Side then
		return "enemy", other
	end
	return "blocked", nil
end

local function chessSlide(state, piece, dirs, out)
	for _, d in dirs do
		local x, y = piece.X + d[1], piece.Y + d[2]
		while true do
			local kind, other = chessTarget(state, piece, x, y)
			if kind == "blocked" then
				break
			elseif kind == "enemy" then
				addMove(out, piece, x, y, { Capture = other.Id })
				break
			else
				addMove(out, piece, x, y, nil)
				-- 🍯 Sticky Goo: ფიგურა აქ ჩერდება, შემდეგ ვეღარ გაივლის
				if state.Goo[Idx(x, y)] then
					break
				end
			end
			x += d[1]
			y += d[2]
		end
	end
end

local function chessStep(state, piece, offsets, out)
	for _, d in offsets do
		local x, y = piece.X + d[1], piece.Y + d[2]
		local kind, other = chessTarget(state, piece, x, y)
		if kind == "empty" then
			addMove(out, piece, x, y, nil)
		elseif kind == "enemy" then
			addMove(out, piece, x, y, { Capture = other.Id })
		end
	end
end

local function pawnMoves(state, piece, out)
	local f = MoveGenerator.Forward.Chess
	local x, y = piece.X, piece.Y
	local promoRow = state.Max

	local y1 = y + f
	if InBounds(state, x, y1) and state.Cells[Idx(x, y1)] == 0 then
		addMove(out, piece, x, y1, { Promotion = (y1 == promoRow) or nil })
		local y2 = y + 2 * f
		if not piece.Moved and not state.Goo[Idx(x, y1)] and InBounds(state, x, y2) and state.Cells[Idx(x, y2)] == 0 then
			addMove(out, piece, x, y2, { Promotion = (y2 == promoRow) or nil })
		end
	end
	for _, dx in { -1, 1 } do
		local tx, ty = x + dx, y + f
		local kind, other = chessTarget(state, piece, tx, ty)
		if kind == "enemy" then
			addMove(out, piece, tx, ty, { Capture = other.Id, Promotion = (ty == promoRow) or nil })
		end
	end
end

function MoveGenerator.ChessPieceMoves(state, piece, out)
	local k = piece.Kind
	if k == "King" then
		chessStep(state, piece, ALL8, out)
		-- 🏰 როქი: მეფე და ეტლი ჯერ არ განძრეულან, მათ შორის უჯრები ცარიელია → მეფე 2 უჯრით, ეტლი გადაახტება
		if BalanceConfig.CastlingEnabled ~= false and not piece.Moved then
			for _, dx in { -1, 1 } do
				local x = piece.X + dx
				while InBounds(state, x, piece.Y) and state.Cells[Idx(x, piece.Y)] == 0 do
					x += dx
				end
				if InBounds(state, x, piece.Y) and math.abs(x - piece.X) >= 3 then
					local rook = state.Pieces[state.Cells[Idx(x, piece.Y)]]
					local kx = piece.X + 2 * dx
					if rook and rook.Side == piece.Side and rook.Kind == "Rook" and not rook.Moved and InBounds(state, kx, piece.Y) then
						addMove(out, piece, kx, piece.Y, { Castle = rook.Id, RookTo = Idx(piece.X + dx, piece.Y) })
					end
				end
			end
		end
	elseif k == "Queen" then
		chessSlide(state, piece, ALL8, out)
	elseif k == "Rook" then
		chessSlide(state, piece, ORTHO, out)
	elseif k == "Bishop" then
		chessSlide(state, piece, DIAG, out)
	elseif k == "Knight" then
		chessStep(state, piece, KNIGHT, out)
	elseif k == "Pawn" then
		pawnMoves(state, piece, out)
	end
end

---------------------------------------------------------------------------
-- 🔴 შაში
---------------------------------------------------------------------------
-- გადახტომები (jumped = ამ ჯაჭვში უკვე გადახტომილი ფიგურები)
function MoveGenerator.CheckerJumps(state, piece, jumped, out)
	local x, y = piece.X, piece.Y
	if piece.Kind == "Dame" then
		for _, d in DIAG do
			local cx, cy = x + d[1], y + d[2]
			-- ვეძებთ პირველ ფიგურას დიაგონალზე
			while InBounds(state, cx, cy) and state.Cells[Idx(cx, cy)] == 0 do
				cx += d[1]
				cy += d[2]
			end
			if InBounds(state, cx, cy) then
				local victim = state.Pieces[state.Cells[Idx(cx, cy)]]
				if victim.Side ~= piece.Side and not jumped[victim.Id] then
					local lx, ly = cx + d[1], cy + d[2]
					while InBounds(state, lx, ly) and state.Cells[Idx(lx, ly)] == 0 do
						addMove(out, piece, lx, ly, { Over = Idx(cx, cy), Capture = victim.Id })
						lx += d[1]
						ly += d[2]
					end
				end
			end
		end
	else
		for _, d in DIAG do
			local ox, oy = x + d[1], y + d[2]
			local lx, ly = x + 2 * d[1], y + 2 * d[2]
			if InBounds(state, ox, oy) and InBounds(state, lx, ly) then
				local vid = state.Cells[Idx(ox, oy)]
				if vid ~= 0 and state.Cells[Idx(lx, ly)] == 0 then
					local victim = state.Pieces[vid]
					if victim.Side ~= piece.Side and not jumped[victim.Id] then
						addMove(out, piece, lx, ly, { Over = Idx(ox, oy), Capture = victim.Id })
					end
				end
			end
		end
	end
end

function MoveGenerator.CheckerSteps(state, piece, out)
	local x, y = piece.X, piece.Y
	if piece.Kind == "Dame" then
		for _, d in DIAG do
			local cx, cy = x + d[1], y + d[2]
			while InBounds(state, cx, cy) and state.Cells[Idx(cx, cy)] == 0 do
				addMove(out, piece, cx, cy, nil)
				cx += d[1]
				cy += d[2]
			end
		end
	else
		local f = MoveGenerator.Forward.Checkers
		local dirs = if BalanceConfig.ManCanRetreat then { f, -f } else { f }
		for _, dy in dirs do
			for _, dx in { -1, 1 } do
				local tx, ty = x + dx, y + dy
				if InBounds(state, tx, ty) and state.Cells[Idx(tx, ty)] == 0 then
					addMove(out, piece, tx, ty, nil)
				end
			end
		end
	end
end

local EMPTY = {}

function MoveGenerator.CheckerPieceMoves(state, piece, out)
	MoveGenerator.CheckerJumps(state, piece, EMPTY, out)
	MoveGenerator.CheckerSteps(state, piece, out)
end

---------------------------------------------------------------------------
-- ყველა სვლა მიმდინარე ფაზის მიხედვით
---------------------------------------------------------------------------
function MoveGenerator.PieceMoves(state, piece, out)
	if piece.Side == "Chess" then
		MoveGenerator.ChessPieceMoves(state, piece, out)
	else
		MoveGenerator.CheckerPieceMoves(state, piece, out)
	end
end

function MoveGenerator.GetMoves(state, side: string?)
	local out = {}
	side = side or state.Turn

	local chain = state.Chain
	if chain then
		local piece = state.Pieces[chain.PieceId]
		if piece then
			if chain.Kind == "Hop" then
				MoveGenerator.CheckerJumps(state, piece, chain.Jumped, out)
			else -- "Storm": დედოფლის დამატებითი სვლა
				MoveGenerator.ChessPieceMoves(state, piece, out)
			end
		end
		return out
	end

	local exclude = state.Extra and state.Extra.Exclude or nil
	local stepOnly = state.Extra and state.Extra.StepOnly or false
	for _, piece in state.Pieces do
		if piece.Side == side and not BoardState.IsFrozen(state, piece) then
			if exclude == nil or (piece.Id ~= exclude and piece.Kind ~= "King") then
				if stepOnly and piece.Side == "Checkers" then
					MoveGenerator.CheckerSteps(state, piece, out)
				else
					MoveGenerator.PieceMoves(state, piece, out)
				end
			end
		end
	end
	return out
end

-- სწრაფი შემოწმება: აქვს თუ არა მხარეს ერთი სვლა მაინც
function MoveGenerator.HasAnyMove(state, side: string): boolean
	local out = {}
	for _, piece in state.Pieces do
		if piece.Side == side and not BoardState.IsFrozen(state, piece) then
			MoveGenerator.PieceMoves(state, piece, out)
			if #out > 0 then
				return true
			end
		end
	end
	return false
end

-- რამდენი ფიგურა უტევს უჯრას (ბოტის შეფასებისთვის) — შაშის მეზობლები
function MoveGenerator.CheckerThreatsOn(state, target): number
	local threats = 0
	for _, d in DIAG do
		local ax, ay = target.X + d[1], target.Y + d[2]
		local lx, ly = target.X - d[1], target.Y - d[2]
		if InBounds(state, ax, ay) and InBounds(state, lx, ly) and state.Cells[Idx(lx, ly)] == 0 then
			local aid = state.Cells[Idx(ax, ay)]
			if aid ~= 0 and state.Pieces[aid].Side ~= target.Side then
				threats += 1
			end
		end
	end
	return threats
end

return MoveGenerator
