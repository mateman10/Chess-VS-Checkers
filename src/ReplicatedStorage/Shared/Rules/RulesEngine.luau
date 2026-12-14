--[[
	RulesEngine — Chess VS Checkers!
	თამაშის ყველა წესი: სვლის შესრულება, BONK / ფარი, ჯაჭვები, უნარები, მაგიური უჯრები,
	რაუნდები, Board Collapse, მოგების პირობები.

	მთავარი ფუნქციები:
	  RulesEngine.NewGame(options)                 → state
	  RulesEngine.GetLegalActions(state)           → { action, ... }
	  RulesEngine.FindLegal(state, clientAction)   → ლეგალური action ან nil (სერვერის შემოწმება)
	  RulesEngine.ApplyAction(state, action, wantEvents) → events (state იცვლება)
	  RulesEngine.Resign(state, side)
	  RulesEngine.Clone(state)

	Action-ის ტიპები:
	  { Type = "Move", From, To, Promote? }
	  { Type = "Ability", Id, Target?, From?, To? }
	  { Type = "EndTurn" }    -- ჯაჭვის / დამატებითი სვლის გამოტოვება
]]

local Rules = script.Parent
local Shared = Rules.Parent
local BoardState = require(Rules.BoardState)
local MoveGenerator = require(Rules.MoveGenerator)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local TileConfig = require(Shared.Config.TileConfig)

local Idx = BoardState.Idx
local XY = BoardState.XY
local InBounds = BoardState.InBounds
local Opponent = BoardState.Opponent

local RulesEngine = {}
RulesEngine.BoardState = BoardState
RulesEngine.MoveGenerator = MoveGenerator

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function emit(ev, e)
	if ev then
		table.insert(ev, e)
	end
end

local function sign(v: number): number
	if v > 0 then
		return 1
	elseif v < 0 then
		return -1
	end
	return 0
end

local function addEnergy(state, side: string, amount: number, ev, reason: string)
	if amount == 0 then
		return
	end
	local before = state.Energy[side]
	state.Energy[side] = math.clamp(before + amount, 0, BalanceConfig.MaxEnergy)
	if state.Energy[side] ~= before then
		emit(ev, { Type = "Energy", Side = side, Value = state.Energy[side], Delta = state.Energy[side] - before, Reason = reason })
	end
end

local function chebyshev(ax, ay, bx, by): number
	return math.max(math.abs(ax - bx), math.abs(ay - by))
end

local function setWinner(state, winner: string, reason: string, ev)
	if state.Winner then
		return
	end
	state.Winner = winner
	state.WinReason = reason
	state.Chain = nil
	state.Extra = nil
	emit(ev, { Type = "GameOver", Winner = winner, Reason = reason })
end

-- მყისიერი მოგების შემოწმება (მეფე / ყველა შაში)
local function checkInstantWin(state, ev)
	if state.Winner then
		return
	end
	local kingAlive = BoardState.FindKing(state) ~= nil
	local checkersAlive = BoardState.CountSide(state, "Checkers") > 0
	-- ♔ ჭადრაკის მიზანი: ChessCaptureGoal აყვანილი შაში
	if BalanceConfig.BreakthroughEnabled and (BalanceConfig.ChessCaptureGoal or 0) > 0 and kingAlive and state.StartHP then
		local captured = state.StartHP.Checkers - BoardState.CountSide(state, "Checkers") - (state.Breakthroughs or 0)
		if captured >= BalanceConfig.ChessCaptureGoal then
			setWinner(state, "Chess", "CaptureGoal", ev)
			return
		end
	end
	if not kingAlive and not checkersAlive then
		setWinner(state, "Draw", "DoubleKnockout", ev)
	elseif not kingAlive then
		setWinner(state, "Checkers", "ToppleKing", ev)
	elseif not checkersAlive then
		setWinner(state, "Chess", "CleanSweep", ev)
	end
end

---------------------------------------------------------------------------
-- ❤️ დაზიანება: BONK / ფარის გატეხვა / კოშკის ფენა
---------------------------------------------------------------------------
local function damage(state, victim, attackerSide: string, ev): string
	victim.HP -= 1
	if victim.HP <= 0 then
		BoardState.RemovePiece(state, victim, true)
		state.Stats[attackerSide].Bonks += 1
		emit(ev, { Type = "Bonk", PieceId = victim.Id, Side = victim.Side, Kind = victim.Kind, X = victim.X, Y = victim.Y })
		addEnergy(state, attackerSide, BalanceConfig.EnergyPerBonk, ev, "Bonk")
		return "Bonk"
	elseif victim.Side == "Checkers" and victim.Stack > 1 then
		victim.Stack -= 1
		table.insert(state.Bench.Checkers, "Man")
		state.Stats[attackerSide].Bonks += 1
		emit(ev, { Type = "Bonk", PieceId = victim.Id, Side = victim.Side, Kind = "Man", Layer = true, X = victim.X, Y = victim.Y })
		addEnergy(state, attackerSide, BalanceConfig.EnergyPerBonk, ev, "Bonk")
		return "Layer"
	else
		state.Stats[attackerSide].Cracks += 1
		emit(ev, { Type = "ShieldCrack", PieceId = victim.Id, HP = victim.HP })
		return "Crack"
	end
end

---------------------------------------------------------------------------
-- 👑 გარდაქმნები
---------------------------------------------------------------------------
local function tryPromote(state, piece, choice: string?, ev): boolean
	if piece.Kind == "Pawn" and piece.Y == state.Max then
		local kind = "Queen"
		if choice then
			for _, c in BalanceConfig.PromotionChoices do
				if c == choice then
					kind = choice
				end
			end
		end
		piece.Kind = kind
		piece.HP = BalanceConfig.PromotedHP
		piece.Promoted = true
		state.Stats.Chess.Promotions += 1
		emit(ev, { Type = "Promote", PieceId = piece.Id, Kind = kind })
		return true
	end
	return false
end

local function tryCrown(state, piece, ev): boolean
	-- 🚀 გარღვევა: შაში ჭადრაკის ბოლო რიგზე → ტოვებს დაფას და ითვლება
	if BalanceConfig.BreakthroughEnabled and piece.Side == "Checkers" and piece.Y == state.Min then
		state.Breakthroughs = (state.Breakthroughs or 0) + 1
		state.Stats.Checkers.Breakthroughs = (state.Stats.Checkers.Breakthroughs or 0) + 1
		emit(ev, { Type = "Breakthrough", PieceId = piece.Id, Count = state.Breakthroughs, Goal = BalanceConfig.BreakthroughGoal })
		BoardState.RemovePiece(state, piece, false)
		if state.Breakthroughs >= BalanceConfig.BreakthroughGoal then
			setWinner(state, "Checkers", "Breakthrough", ev)
		end
		return true
	end
	if piece.Kind == "Man" and piece.Y == state.Min then
		piece.Kind = "Dame"
		state.Stats.Checkers.Crowns += 1
		emit(ev, { Type = "Crown", PieceId = piece.Id })
		return true
	end
	return false
end

---------------------------------------------------------------------------
-- ✨ მაგიური უჯრები (სვლის დასრულებისას)
-- აბრუნებს true-ს, თუ ფიგურა გადაადგილდა (სრიალი / ტელეპორტი) → ჯაჭვი მთავრდება
---------------------------------------------------------------------------
local function mysteryEffect(state, piece, ev)
	local r = BoardState.Random(state)
	local acc = 0
	local effect = "Confetti"
	for _, w in TileConfig.MysteryWeights do
		acc += w.Weight
		if r <= acc then
			effect = w.Effect
			break
		end
	end
	if effect == "Energy" then
		addEnergy(state, piece.Side, BalanceConfig.MysteryEnergy, ev, "Mystery")
	elseif effect == "Shield" then
		if piece.HP < BalanceConfig.MaxHP then
			piece.HP += 1
			emit(ev, { Type = "Shield", PieceId = piece.Id, HP = piece.HP })
		else
			effect = "Confetti"
		end
	elseif effect == "Teleport" then
		local free = {}
		for y = state.Min, state.Max do
			for x = state.Min, state.Max do
				local i = Idx(x, y)
				if state.Cells[i] == 0 and not state.Tiles[i] and not state.Goo[i] then
					table.insert(free, i)
				end
			end
		end
		if #free > 0 then
			local dest = free[BoardState.RandomInt(state, 1, #free)]
			local fromIdx = Idx(piece.X, piece.Y)
			local dx, dy = XY(dest)
			BoardState.MovePieceTo(state, piece, dx, dy)
			emit(ev, { Type = "Teleport", PieceId = piece.Id, From = fromIdx, To = dest })
		else
			effect = "Confetti"
		end
	end
	emit(ev, { Type = "Mystery", PieceId = piece.Id, Effect = effect })
	return effect == "Teleport"
end

-- 🥪 SQUISH! შაში, რომელიც ჭადრაკის ფიგურას „სენდვიჩში“ მოაქცევს (ფიგურა ორ შაშს შორისაა), აზიანებს მას
local SQUEEZE_DIRS = {
	All8 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } },
	Ortho = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } },
	Diag = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } },
}

local function squeezeFrom(state, piece, ev)
	if not state.Pieces[piece.Id] then
		return -- ქვა უკვე დაფიდან გავიდა (გარღვევა)
	end
	if piece.Side ~= "Checkers" or not BalanceConfig.SqueezeEnabled or state.Winner then
		return
	end
	if not state.Pieces[piece.Id] then
		return
	end
	local victims = {}
	for _, d in SQUEEZE_DIRS[BalanceConfig.SqueezeDirections] or SQUEEZE_DIRS.All8 do
		local vx, vy = piece.X + d[1], piece.Y + d[2]
		local bx, by = piece.X + 2 * d[1], piece.Y + 2 * d[2]
		if InBounds(state, vx, vy) and InBounds(state, bx, by) then
			local victim = BoardState.PieceAt(state, vx, vy)
			local buddy = BoardState.PieceAt(state, bx, by)
			if victim and victim.Side == "Chess" and buddy and buddy.Side == "Checkers" then
				table.insert(victims, victim)
			end
		end
	end
	for _, victim in victims do
		if state.Pieces[victim.Id] and not state.Winner then
			emit(ev, { Type = "Squeeze", PieceId = victim.Id, By = piece.Id, X = victim.X, Y = victim.Y })
			damage(state, victim, "Checkers", ev)
			checkInstantWin(state, ev)
		end
	end
end
RulesEngine.SqueezeFrom = squeezeFrom

local function landingEffects(state, piece, dirX: number, dirY: number, ev): boolean
	local moved = false
	local i = Idx(piece.X, piece.Y)
	local tile = state.Tiles[i]

	-- ❄️ Ice Slide
	if tile and tile.Type == "Ice" and piece.Kind ~= "Knight" and (dirX ~= 0 or dirY ~= 0) then
		local sx, sy = piece.X + sign(dirX), piece.Y + sign(dirY)
		if InBounds(state, sx, sy) and state.Cells[Idx(sx, sy)] == 0 then
			BoardState.MovePieceTo(state, piece, sx, sy)
			emit(ev, { Type = "Slide", PieceId = piece.Id, From = i, To = Idx(sx, sy) })
			moved = true
			i = Idx(sx, sy)
			tile = state.Tiles[i]
		end
	end

	-- 🌀 Portal
	if tile and tile.Type == "Portal" and tile.Pair then
		local px, py = XY(tile.Pair)
		if InBounds(state, px, py) and state.Cells[tile.Pair] == 0 then
			BoardState.MovePieceTo(state, piece, px, py)
			emit(ev, { Type = "Teleport", PieceId = piece.Id, From = i, To = tile.Pair })
			moved = true
			i = tile.Pair
			tile = state.Tiles[i]
		end
	end

	-- ⚡ Crystal / ❓ Mystery
	if tile and tile.Active then
		if tile.Type == "Crystal" then
			tile.Active = false
			tile.RespawnRound = state.Round + BalanceConfig.CrystalRespawnRounds
			emit(ev, { Type = "Crystal", Side = piece.Side, Tile = i })
			addEnergy(state, piece.Side, BalanceConfig.CrystalEnergy, ev, "Crystal")
		elseif tile.Type == "Mystery" then
			tile.Active = false
			tile.RespawnRound = state.Round + BalanceConfig.MysteryRespawnRounds
			if mysteryEffect(state, piece, ev) then
				moved = true
			end
		end
	end

	-- 🍯 Sticky Goo (მხოლოდ ჭადრაკზე მოქმედებს)
	local finalIdx = Idx(piece.X, piece.Y)
	if piece.Side == "Chess" and state.Goo[finalIdx] then
		piece.FrozenUntil = state.TurnNumber + 2
		emit(ev, { Type = "Stuck", PieceId = piece.Id })
	end

	-- 🥪 SQUISH
	squeezeFrom(state, piece, ev)

	return moved
end

---------------------------------------------------------------------------
-- 🔄 სვლის / რაუნდის მართვა
---------------------------------------------------------------------------
local startTurn -- forward

local function collapse(state, level: number, ev)
	state.CollapseLevel = level
	state.Min = 1 + level
	state.Max = BalanceConfig.BoardSize - level

	local gone = {}
	for _, p in state.Pieces do
		if not InBounds(state, p.X, p.Y) then
			table.insert(gone, p)
		end
	end
	table.sort(gone, function(a, b)
		return a.Id < b.Id
	end)
	for _, p in gone do
		BoardState.RemovePiece(state, p, true)
		emit(ev, { Type = "FloatAway", PieceId = p.Id, Side = p.Side, Kind = p.Kind })
	end
	for i in state.Tiles do
		local x, y = XY(i)
		if not InBounds(state, x, y) then
			state.Tiles[i] = nil
		end
	end
	for i in state.Goo do
		local x, y = XY(i)
		if not InBounds(state, x, y) then
			state.Goo[i] = nil
		end
	end
	for _, t in state.Tiles do
		if t.Type == "Portal" and t.Pair then
			local px, py = XY(t.Pair)
			if not InBounds(state, px, py) then
				t.Pair = nil
			end
		end
	end
	emit(ev, { Type = "Collapse", Level = level, Min = state.Min, Max = state.Max })

	-- ახალ კიდეზე მდგომი ფიგურები ავტომატურად გარდაიქმნებიან
	local list = {}
	for _, p in state.Pieces do
		table.insert(list, p)
	end
	table.sort(list, function(a, b)
		return a.Id < b.Id
	end)
	for _, p in list do
		if not tryPromote(state, p, "Queen", ev) then
			tryCrown(state, p, ev)
		end
	end

	checkInstantWin(state, ev)
end

local function finalWhistle(state, ev)
	local chessHP = BoardState.ArmyHP(state, "Chess")
	local checkersHP = BoardState.ArmyHP(state, "Checkers")
	if BalanceConfig.FinalWhistleMode == "Percent" and state.StartHP then
		-- 📊 ვინ დაკარგა ნაკლები (%-ით): სამართლიანია, როცა არმიები სხვადასხვა ზომისაა
		chessHP = chessHP / math.max(1, state.StartHP.Chess)
		checkersHP = checkersHP / math.max(1, state.StartHP.Checkers)
	end
	if chessHP > checkersHP then
		setWinner(state, "Chess", "FinalWhistle", ev)
	elseif checkersHP > chessHP then
		setWinner(state, "Checkers", "FinalWhistle", ev)
	else
		setWinner(state, "Draw", "FinalWhistle", ev)
	end
end

local function onRoundStart(state, ev)
	local round = state.Round

	for i, expires in state.Goo do
		if round >= expires then
			state.Goo[i] = nil
			emit(ev, { Type = "GooGone", Tile = i })
		end
	end
	for i, t in state.Tiles do
		if not t.Active and (t.Type == "Crystal" or t.Type == "Mystery") and round >= t.RespawnRound then
			t.Active = true
			emit(ev, { Type = "TileRespawn", Tile = i, TileType = t.Type })
		end
	end

	if state.CollapseEnabled then
		local c1, c2 = BalanceConfig.Collapse1Round, BalanceConfig.Collapse2Round
		local warn = BalanceConfig.CollapseWarningRounds
		if round == c1 - warn and state.CollapseLevel == 0 then
			emit(ev, { Type = "CollapseWarning", Level = 1, InRounds = warn })
		elseif round == c2 - warn and state.CollapseLevel == 1 then
			emit(ev, { Type = "CollapseWarning", Level = 2, InRounds = warn })
		end
		if round == c1 and state.CollapseLevel == 0 then
			collapse(state, 1, ev)
		elseif round == c2 and state.CollapseLevel == 1 then
			collapse(state, 2, ev)
		end
	end
	if state.Winner then
		return
	end

	if round > BalanceConfig.FinalRound then
		finalWhistle(state, ev)
	end
end

local function hasActionAbility(state, side: string): boolean
	for _, id in state.Loadouts[side] do
		local def = AbilityConfig.Abilities[id]
		if def and def.Type == "Action" and RulesEngine.CanUseAbility(state, side, id) then
			local targets = RulesEngine.GetAbilityActions(state, side, id)
			if #targets > 0 then
				return true
			end
		end
	end
	return false
end

local function endTurn(state, ev)
	if state.Winner then
		return
	end
	local side = state.Turn

	local crowns = if BalanceConfig.TripleCrownMode == "Total" then state.Stats.Checkers.Crowns else BoardState.CountDames(state)
	if side == "Checkers" and crowns >= BalanceConfig.TripleCrownCount then
		setWinner(state, "Checkers", "TripleCrown", ev)
		return
	end

	state.Turn = Opponent(side)
	state.TurnNumber += 1
	state.Phase = "Main"
	state.QuickUsed = false
	state.UltUsedThisTurn = false
	state.GrandTactic = false
	state.SwarmExtraUsed = false
	state.Chain = nil
	state.Extra = nil

	if state.Turn == BalanceConfig.FirstTurnSide then
		state.Round += 1
		onRoundStart(state, ev)
		if state.Winner then
			return
		end
	end
	startTurn(state, ev)
end

startTurn = function(state, ev)
	local side = state.Turn
	addEnergy(state, side, BalanceConfig.EnergyPerTurn, ev, "Turn")

	for _, c in TileConfig.CrownTiles do
		if InBounds(state, c.X, c.Y) then
			local p = BoardState.PieceAt(state, c.X, c.Y)
			if p and p.Side == side then
				addEnergy(state, side, BalanceConfig.CrownTileEnergy, ev, "Crown")
				break
			end
		end
	end

	emit(ev, { Type = "TurnStart", Side = side, Round = state.Round, TurnNumber = state.TurnNumber })

	-- 🔒 Lockdown
	if not MoveGenerator.HasAnyMove(state, side) and not hasActionAbility(state, side) then
		-- ❄️ თუ ფიგურები მხოლოდ დროებით (გაყინვით) ვერ მოძრაობენ — სვლა უბრალოდ გამოტოვებულია, არ წააგებ
		local frozen = false
		if BalanceConfig.FrozenLockdownPass then
			for _, p in state.Pieces do
				if p.Side == side and BoardState.IsFrozen(state, p) then
					frozen = true
					break
				end
			end
		end
		if frozen and (state.PassCount or 0) < 2 then
			state.PassCount = (state.PassCount or 0) + 1
			emit(ev, { Type = "Pass", Side = side })
			endTurn(state, ev)
			return
		end
		setWinner(state, Opponent(side), "Lockdown", ev)
		return
	end
	state.PassCount = 0
end

-- ჩვეულებრივი მოქმედების დასრულება (Grand Tactic-ის გათვალისწინებით)
local function finishAction(state, movedPieceId: number?, ev)
	if state.Winner then
		return
	end
	if state.Extra then
		-- 💪 Triple Strike: კიდევ ერთი დამატებითი სვლა
		if (state.GrandTacticExtra or 0) > 0 and state.Turn == "Chess" then
			state.GrandTacticExtra -= 1
			state.Extra = { Exclude = movedPieceId or 0 }
			state.Phase = "Extra"
			if #MoveGenerator.GetMoves(state, state.Turn) > 0 then
				emit(ev, { Type = "ExtraMove", Side = state.Turn })
				return
			end
		end
		state.GrandTacticExtra = 0
		state.Extra = nil
		endTurn(state, ev)
		return
	end
	-- 🔴 Swarm Rush: შაში ყოველ სვლაში ამოძრავებს 2 სხვადასხვა ქვას
	if state.Turn == "Checkers" and BalanceConfig.CheckersMovesPerTurn >= 2 and not state.SwarmExtraUsed then
		state.SwarmExtraUsed = true
		state.Extra = { Exclude = movedPieceId or 0, StepOnly = BalanceConfig.SwarmSecondMove == "StepOnly" }
		state.Phase = "Extra"
		if #MoveGenerator.GetMoves(state, state.Turn) == 0 then
			state.Extra = nil
			endTurn(state, ev)
		else
			emit(ev, { Type = "ExtraMove", Side = state.Turn, Swarm = true })
		end
		return
	end
	if state.GrandTactic then
		state.GrandTactic = false
		state.Extra = { Exclude = movedPieceId or 0 }
		state.Phase = "Extra"
		if #MoveGenerator.GetMoves(state, state.Turn) == 0 then
			state.Extra = nil
			endTurn(state, ev)
		else
			emit(ev, { Type = "ExtraMove", Side = state.Turn })
		end
		return
	end
	endTurn(state, ev)
end

---------------------------------------------------------------------------
-- ♟️ სვლის შესრულება
---------------------------------------------------------------------------
local function applyChessMove(state, piece, a, ev): boolean
	-- აბრუნებს: true თუ დაარტყა ვინმეს (Queen's Storm-ისთვის)
	local fromX, fromY = piece.X, piece.Y
	local toX, toY = XY(a.To)
	local targetId = state.Cells[a.To]
	local hit = false

	if targetId ~= 0 then
		local victim = state.Pieces[targetId]
		hit = true
		if victim.HP > 1 then
			local result = damage(state, victim, piece.Side, ev)
			emit(ev, { Type = "Bounce", PieceId = piece.Id, From = Idx(fromX, fromY), Target = a.To, Result = result })
			piece.Moved = true
			return hit
		end
		damage(state, victim, piece.Side, ev)
		BoardState.MovePieceTo(state, piece, toX, toY)
		emit(ev, { Type = "Move", PieceId = piece.Id, From = Idx(fromX, fromY), To = a.To, Capture = true })

		-- 🐝 Swarm Strike: თუ შაშის ქვას მეზობლად მეგობარი ჰყავდა, თავდამსხმელი იღებს 1 დარტყმას
		if BalanceConfig.SwarmStrikeEnabled and victim.Side == "Checkers" then
			local striker = nil
			for _, d in MoveGenerator.ALL8 do
				local nx, ny = toX + d[1], toY + d[2]
				if InBounds(state, nx, ny) then
					local q = BoardState.PieceAt(state, nx, ny)
					if q and q.Side == "Checkers" then
						striker = q
						break
					end
				end
			end
			if striker then
				emit(ev, { Type = "SwarmStrike", PieceId = piece.Id, By = striker.Id, X = toX, Y = toY })
				damage(state, piece, "Checkers", ev)
				checkInstantWin(state, ev)
				if not state.Pieces[piece.Id] or state.Winner then
					return hit
				end
			end
		end
	else
		BoardState.MovePieceTo(state, piece, toX, toY)
		emit(ev, { Type = "Move", PieceId = piece.Id, From = Idx(fromX, fromY), To = a.To })
		-- 🏰 როქი: ეტლიც გადადის მეფის გვერდით
		local rook = a.Castle and state.Pieces[a.Castle]
		if rook and a.RookTo then
			local rFrom = Idx(rook.X, rook.Y)
			local rx, ry = XY(a.RookTo)
			BoardState.MovePieceTo(state, rook, rx, ry)
			rook.Moved = true
			emit(ev, { Type = "Move", PieceId = rook.Id, From = rFrom, To = a.RookTo, Castle = true })
		end
	end
	piece.Moved = true

	checkInstantWin(state, ev)
	if state.Winner then
		return hit
	end

	landingEffects(state, piece, toX - fromX, toY - fromY, ev)
	tryPromote(state, piece, a.Promote, ev)
	return hit
end

local function applyCheckerMove(state, piece, a, ev)
	local fromX, fromY = piece.X, piece.Y
	local toX, toY = XY(a.To)

	if a.Over then
		local victim = state.Pieces[state.Cells[a.Over]]
		BoardState.MovePieceTo(state, piece, toX, toY)
		emit(ev, { Type = "Jump", PieceId = piece.Id, From = Idx(fromX, fromY), To = a.To, Over = a.Over })

		local chain = state.Chain
		if not chain then
			chain = { PieceId = piece.Id, Kind = "Hop", Jumped = {}, Hops = 0 }
			state.Chain = chain
		end
		chain.Jumped[victim.Id] = true
		chain.Hops += 1

		damage(state, victim, "Checkers", ev)
		if chain.Hops >= 2 then
			addEnergy(state, "Checkers", BalanceConfig.EnergyPerExtraHop, ev, "Combo")
			emit(ev, { Type = "Combo", Count = chain.Hops, PieceId = piece.Id })
		end
		if chain.Hops > state.Stats.Checkers.BestCombo then
			state.Stats.Checkers.BestCombo = chain.Hops
		end

		checkInstantWin(state, ev)
		if state.Winner then
			return
		end

		local dirX, dirY = sign(toX - fromX), sign(toY - fromY)
		local chainEnds = landingEffects(state, piece, dirX, dirY, ev)
		if tryCrown(state, piece, ev) then
			chainEnds = true
		end

		if not chainEnds then
			local more = {}
			MoveGenerator.CheckerJumps(state, piece, chain.Jumped, more)
			if #more > 0 then
				state.Phase = "Chain"
				return
			end
		end
		state.Chain = nil
		finishAction(state, piece.Id, ev)
	else
		BoardState.MovePieceTo(state, piece, toX, toY)
		emit(ev, { Type = "Move", PieceId = piece.Id, From = Idx(fromX, fromY), To = a.To })
		piece.Moved = true
		landingEffects(state, piece, toX - fromX, toY - fromY, ev)
		tryCrown(state, piece, ev)
		finishAction(state, piece.Id, ev)
	end
end

local function applyMove(state, a, ev)
	local piece = state.Pieces[state.Cells[a.From]]
	if piece.Side == "Checkers" then
		applyCheckerMove(state, piece, a, ev)
		return
	end

	local storm = state.Chain and state.Chain.Kind == "Storm"
	applyChessMove(state, piece, a, ev)
	if state.Winner then
		return
	end
	if storm then
		local chain = state.Chain
		chain.Hops = (chain.Hops or 0) + 1
		local alive = state.Pieces[piece.Id] ~= nil
		if BalanceConfig.PowerSpecials and alive and a.Capture and chain.Hops < 3 then
			emit(ev, { Type = "ExtraMove", Side = piece.Side, PieceId = piece.Id })
			return -- 🌪️ ლაზიერი აგრძელებს, სანამ იჭერს (მაქს. 3)
		end
		state.Chain = nil
	end
	finishAction(state, piece.Id, ev)
end

---------------------------------------------------------------------------
-- ⚡ უნარები
---------------------------------------------------------------------------
local Handlers = {}

local function ownPieces(state, side)
	local list = {}
	for _, p in state.Pieces do
		if p.Side == side then
			table.insert(list, p)
		end
	end
	table.sort(list, function(a, b)
		return a.Id < b.Id
	end)
	return list
end

local function ability(id, extra)
	local a = { Type = "Ability", Id = id }
	if extra then
		for k, v in extra do
			a[k] = v
		end
	end
	return a
end

-- 🛡️ Royal Guard
Handlers.RoyalGuard = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, side) do
			if p.HP < BalanceConfig.MaxHP then
				table.insert(out, ability("RoyalGuard", { Target = Idx(p.X, p.Y) }))
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.Target]]
		p.HP += 1
		emit(ev, { Type = "Shield", PieceId = p.Id, HP = p.HP })
	end,
}

-- 🏰 Castle Swap
Handlers.CastleSwap = {
	Targets = function(state, side)
		local out = {}
		local king = BoardState.FindKing(state)
		if not king then
			return out
		end
		local range = AbilityConfig.Abilities.CastleSwap.Range
		for _, p in ownPieces(state, side) do
			if p.Id ~= king.Id and chebyshev(p.X, p.Y, king.X, king.Y) <= range then
				table.insert(out, ability("CastleSwap", { Target = Idx(p.X, p.Y) }))
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local king = BoardState.FindKing(state)
		local other = state.Pieces[state.Cells[a.Target]]
		local kx, ky, ox, oy = king.X, king.Y, other.X, other.Y
		king.X, king.Y, other.X, other.Y = ox, oy, kx, ky
		state.Cells[Idx(ox, oy)] = king.Id
		state.Cells[Idx(kx, ky)] = other.Id
		emit(ev, { Type = "Swap", A = king.Id, B = other.Id, AFrom = Idx(kx, ky), BFrom = Idx(ox, oy) })
		tryPromote(state, other, "Queen", ev)
	end,
}

-- ♟️ Reinforcements
Handlers.Reinforcements = {
	Targets = function(state, side)
		local out = {}
		for y = state.Min, state.Min + 1 do
			for x = state.Min, state.Max do
				local i = Idx(x, y)
				if state.Cells[i] == 0 and not state.Goo[i] then
					table.insert(out, ability("Reinforcements", { Target = i }))
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local x, y = XY(a.Target)
		local p = BoardState.NewPiece(state, "Chess", "Pawn", x, y)
		p.Moved = (y ~= state.Min + 1) and (y ~= state.Min)
		emit(ev, { Type = "Spawn", PieceId = p.Id, Side = "Chess", Kind = "Pawn", To = a.Target })
	end,
}

-- ⭐ Grand Tactic
Handlers.GrandTactic = {
	Targets = function(state, side)
		return { ability("GrandTactic", nil) }
	end,
	Apply = function(state, side, a, ev)
		state.GrandTactic = true
		state.GrandTacticExtra = if BalanceConfig.PowerSpecials then 1 else 0 -- სულ 3 სვლა
	end,
}

-- 🔮 Bishop Blink
Handlers.BishopBlink = {
	Targets = function(state, side)
		local out = {}
		local range = AbilityConfig.Abilities.BishopBlink.Range
		for _, p in ownPieces(state, side) do
			if p.Kind == "Bishop" and not BoardState.IsFrozen(state, p) then
				for y = math.max(state.Min, p.Y - range), math.min(state.Max, p.Y + range) do
					for x = math.max(state.Min, p.X - range), math.min(state.Max, p.X + range) do
						local i = Idx(x, y)
						if (x + y) % 2 == (p.X + p.Y) % 2 and state.Cells[i] == 0 and not (x == p.X and y == p.Y) then
							table.insert(out, ability("BishopBlink", { From = Idx(p.X, p.Y), To = i }))
						end
					end
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.From]]
		local x, y = XY(a.To)
		BoardState.MovePieceTo(state, p, x, y)
		emit(ev, { Type = "Teleport", PieceId = p.Id, From = a.From, To = a.To })
		landingEffects(state, p, 0, 0, ev)
		return p.Id
	end,
}

-- ❄️ Royal Freeze
Handlers.RoyalFreeze = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, Opponent(side)) do
			if not BoardState.IsFrozen(state, p) then
				table.insert(out, ability("RoyalFreeze", { Target = Idx(p.X, p.Y) }))
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.Target]]
		p.FrozenUntil = state.TurnNumber + 1
		emit(ev, { Type = "Freeze", PieceId = p.Id })
	end,
}

-- 🌪️ Queen's Storm
Handlers.QueensStorm = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, side) do
			if p.Kind == "Queen" and not BoardState.IsFrozen(state, p) then
				local moves = {}
				MoveGenerator.ChessPieceMoves(state, p, moves)
				for _, m in moves do
					table.insert(out, ability("QueensStorm", { From = m.From, To = m.To, Capture = m.Capture }))
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local queen = state.Pieces[state.Cells[a.From]]
		local hit = applyChessMove(state, queen, { To = a.To }, ev)
		if state.Winner then
			return "Handled"
		end
		local alive = state.Pieces[queen.Id] ~= nil
		if hit and alive then
			state.Chain = { PieceId = queen.Id, Kind = "Storm", Jumped = {}, Hops = 0 }
			state.Phase = "Chain"
			emit(ev, { Type = "ExtraMove", Side = side, PieceId = queen.Id })
			return "Handled"
		end
		return queen.Id
	end,
}

-- 💨 Dash
Handlers.Dash = {
	Targets = function(state, side)
		local out = {}
		local f = MoveGenerator.Forward.Checkers
		for _, p in ownPieces(state, side) do
			if p.Kind == "Man" and not BoardState.IsFrozen(state, p) then
				for _, dx in { -1, 1 } do
					local x1, y1 = p.X + dx, p.Y + f
					local x2, y2 = p.X + 2 * dx, p.Y + 2 * f
					if InBounds(state, x1, y1) and InBounds(state, x2, y2)
						and state.Cells[Idx(x1, y1)] == 0 and state.Cells[Idx(x2, y2)] == 0 then
						table.insert(out, ability("Dash", { From = Idx(p.X, p.Y), To = Idx(x2, y2) }))
					end
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.From]]
		local fx, fy = p.X, p.Y
		local x, y = XY(a.To)
		BoardState.MovePieceTo(state, p, x, y)
		emit(ev, { Type = "Move", PieceId = p.Id, From = a.From, To = a.To, Dash = true })
		landingEffects(state, p, x - fx, y - fy, ev)
		tryCrown(state, p, ev)
		return p.Id
	end,
}

-- 🏰 Stack Up
local function stackable(state, p)
	return p.HP == 1 and p.Stack == 1 and not BoardState.IsFrozen(state, p)
end

Handlers.StackUp = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, side) do
			if stackable(state, p) then
				for _, d in MoveGenerator.ALL8 do
					local x, y = p.X + d[1], p.Y + d[2]
					if InBounds(state, x, y) then
						local q = BoardState.PieceAt(state, x, y)
						if q and q.Side == side and q.HP == 1 and q.Stack == 1 then
							table.insert(out, ability("StackUp", { From = Idx(p.X, p.Y), To = Idx(x, y) }))
						end
					end
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local top = state.Pieces[state.Cells[a.From]]
		local base = state.Pieces[state.Cells[a.To]]
		BoardState.RemovePiece(state, top, false)
		base.HP = 2
		base.Stack = 2
		if top.Kind == "Dame" then
			base.Kind = "Dame"
		end
		emit(ev, { Type = "Stack", PieceId = base.Id, Removed = top.Id, From = a.From, To = a.To })
		return base.Id
	end,
}

-- 🎈 Bounce Back
Handlers.BounceBack = {
	Targets = function(state, side)
		local out = {}
		if #state.Bench.Checkers == 0 then
			return out
		end
		local y = state.Max
		for x = state.Min, state.Max do
			local i = Idx(x, y)
			if state.Cells[i] == 0 then
				table.insert(out, ability("BounceBack", { Target = i }))
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		table.remove(state.Bench.Checkers)
		local x, y = XY(a.Target)
		local p = BoardState.NewPiece(state, "Checkers", "Man", x, y)
		emit(ev, { Type = "Spawn", PieceId = p.Id, Side = "Checkers", Kind = "Man", To = a.Target, Balloon = true })
		squeezeFrom(state, p, ev)
		return p.Id
	end,
}

-- 👑 King Me!
Handlers.KingMe = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, side) do
			if p.Kind == "Man" then
				table.insert(out, ability("KingMe", { Target = Idx(p.X, p.Y) }))
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.Target]]
		p.Kind = "Dame"
		state.Stats.Checkers.Crowns += 1
		emit(ev, { Type = "Crown", PieceId = p.Id, Ability = true })
	end,
}

-- 🔁 Swap Hop
Handlers.SwapHop = {
	Targets = function(state, side)
		local out = {}
		local range = AbilityConfig.Abilities.SwapHop.Range
		local list = ownPieces(state, side)
		for i = 1, #list do
			local a = list[i]
			if not BoardState.IsFrozen(state, a) then
				for j = i + 1, #list do
					local b = list[j]
					if not BoardState.IsFrozen(state, b) and (a.Kind ~= b.Kind or a.HP ~= b.HP or a.Stack ~= b.Stack) then
						if chebyshev(a.X, a.Y, b.X, b.Y) <= range then
							table.insert(out, ability("SwapHop", { From = Idx(a.X, a.Y), To = Idx(b.X, b.Y) }))
						end
					end
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.From]]
		local q = state.Pieces[state.Cells[a.To]]
		local px, py, qx, qy = p.X, p.Y, q.X, q.Y
		p.X, p.Y, q.X, q.Y = qx, qy, px, py
		state.Cells[Idx(qx, qy)] = p.Id
		state.Cells[Idx(px, py)] = q.Id
		emit(ev, { Type = "Swap", A = p.Id, B = q.Id, AFrom = a.From, BFrom = a.To })
		tryCrown(state, p, ev)
		tryCrown(state, q, ev)
		squeezeFrom(state, p, ev)
		squeezeFrom(state, q, ev)
		return p.Id
	end,
}

-- 🍯 Sticky Goo
Handlers.StickyGoo = {
	Targets = function(state, side)
		local out = {}
		for y = state.Min, state.Max do
			for x = state.Min, state.Max do
				local i = Idx(x, y)
				if state.Cells[i] == 0 and not state.Tiles[i] and not state.Goo[i] then
					table.insert(out, ability("StickyGoo", { Target = i }))
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		state.Goo[a.Target] = state.Round + BalanceConfig.GooRounds
		emit(ev, { Type = "Goo", Tile = a.Target, Expires = state.Goo[a.Target] })
	end,
}

-- 🌈 Rainbow Rush
local function rainbowSteps(state, side)
	-- აბრუნებს გადაადგილებების სიას (წინა რიგიდან უკანა რიგისკენ)
	local men = {}
	for _, p in ownPieces(state, side) do
		if p.Kind == "Man" and not BoardState.IsFrozen(state, p) then
			table.insert(men, p)
		end
	end
	table.sort(men, function(a, b)
		if a.Y ~= b.Y then
			return a.Y < b.Y
		end
		return a.X < b.X
	end)
	local f = MoveGenerator.Forward.Checkers
	local occupied = table.clone(state.Cells)
	local steps = {}
	for _, p in men do
		local center = (state.Min + state.Max) / 2
		local first = if p.X < center then 1 else -1
		for _, dx in { first, -first } do
			local x, y = p.X + dx, p.Y + f
			if InBounds(state, x, y) and occupied[Idx(x, y)] == 0 then
				occupied[Idx(p.X, p.Y)] = 0
				occupied[Idx(x, y)] = p.Id
				table.insert(steps, { Piece = p, X = x, Y = y })
				break
			end
		end
	end
	return steps
end

Handlers.RainbowRush = {
	Targets = function(state, side)
		if #rainbowSteps(state, side) == 0 then
			return {}
		end
		return { ability("RainbowRush", nil) }
	end,
	Apply = function(state, side, a, ev)
		local moved = {}
		for _, step in rainbowSteps(state, side) do
			local from = Idx(step.Piece.X, step.Piece.Y)
			BoardState.MovePieceTo(state, step.Piece, step.X, step.Y)
			emit(ev, { Type = "Move", PieceId = step.Piece.Id, From = from, To = Idx(step.X, step.Y), Rainbow = true })
			tryCrown(state, step.Piece, ev)
			table.insert(moved, step.Piece)
		end
		for _, p in moved do
			squeezeFrom(state, p, ev)
		end
	end,
}


---------------------------------------------------------------------------
-- 💪 ძლიერი სპეციალური ტაქტიკები (BalanceConfig.PowerSpecials)
---------------------------------------------------------------------------
local Power = {}

local function emptyRowSquares(state, y, count)
	-- ცენტრიდან კიდეებისკენ: 4,5,3,6,2,7,1,8
	local out = {}
	for _, x in { 4, 5, 3, 6, 2, 7, 1, 8 } do
		if #out >= count then
			break
		end
		if InBounds(state, x, y) and state.Cells[Idx(x, y)] == 0 and not state.Goo[Idx(x, y)] then
			table.insert(out, { x, y })
		end
	end
	return out
end

-- 💣 Cannon Shot: აირჩიე შაში — ის და მის გვერდით (მარცხნივ/მარჯვნივ) მდგომი შაშები იჭმება
Power.CastleSwap = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, Opponent(side)) do
			table.insert(out, ability("CastleSwap", { Target = Idx(p.X, p.Y) }))
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local tx, ty = XY(a.Target)
		for _, dx in { 0, -1, 1 } do
			local x = tx + dx
			if InBounds(state, x, ty) then
				local v = BoardState.PieceAt(state, x, ty)
				if v and v.Side ~= side then
					damage(state, v, side, ev)
				end
			end
		end
		checkInstantWin(state, ev)
	end,
}

-- ♟️ Reinforcements: 3 ახალი პაიკი მე-2 რიგზე (ერთი დაჭერით)
Power.Reinforcements = {
	Targets = function(state, side)
		if #emptyRowSquares(state, state.Min + 1, 1) + #emptyRowSquares(state, state.Min, 1) == 0 then
			return {}
		end
		return { ability("Reinforcements", nil) }
	end,
	Apply = function(state, side, a, ev)
		local spots = emptyRowSquares(state, state.Min + 1, 3)
		if #spots < 3 then
			for _, s2 in emptyRowSquares(state, state.Min, 3 - #spots) do
				table.insert(spots, s2)
			end
		end
		for _, sq in spots do
			local pc = BoardState.NewPiece(state, "Chess", "Pawn", sq[1], sq[2])
			pc.Moved = sq[2] ~= state.Min + 1
			emit(ev, { Type = "Spawn", PieceId = pc.Id, Side = "Chess", Kind = "Pawn", To = Idx(sq[1], sq[2]) })
		end
	end,
}

-- ❄️ Ice Wall: სამიზნე შაში და ყველა შაში მის გარშემო (3×3) იყინება 2 სვლით
Power.RoyalFreeze = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, Opponent(side)) do
			table.insert(out, ability("RoyalFreeze", { Target = Idx(p.X, p.Y) }))
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local tx, ty = XY(a.Target)
		for dy = -1, 1 do
			for dx = -1, 1 do
				local x, y = tx + dx, ty + dy
				if InBounds(state, x, y) then
					local v = BoardState.PieceAt(state, x, y)
					if v and v.Side ~= side then
						v.FrozenUntil = state.TurnNumber + 2 * (BalanceConfig.IceWallTurns or 2) - 1
						emit(ev, { Type = "Freeze", PieceId = v.Id })
					end
				end
			end
		end
	end,
}

-- ⚡ Charge: შაში დიაგონალზე წინ მიდის 3 უჯრამდე (ცარიელ უჯრებზე) — გარღვევისკენ!
Power.Dash = {
	Targets = function(state, side)
		local out = {}
		local f = MoveGenerator.Forward.Checkers
		for _, p in ownPieces(state, side) do
			if not BoardState.IsFrozen(state, p) then
				for _, dx in { -1, 1 } do
					for dist = 1, 3 do
						local x, y = p.X + dx * dist, p.Y + f * dist
						if not InBounds(state, x, y) or state.Cells[Idx(x, y)] ~= 0 then
							break
						end
						if dist >= 2 then
							table.insert(out, ability("Dash", { From = Idx(p.X, p.Y), To = Idx(x, y) }))
						end
					end
				end
			end
		end
		return out
	end,
	Apply = Handlers.Dash.Apply,
}

-- ♻️ Respawn x3: 3-მდე აყვანილი შაში ბრუნდება ბოლო რიგზე (ერთი დაჭერით)
Power.BounceBack = {
	Targets = function(state, side)
		if #state.Bench.Checkers == 0 or #emptyRowSquares(state, state.Max, 1) == 0 then
			return {}
		end
		return { ability("BounceBack", nil) }
	end,
	Apply = function(state, side, a, ev)
		local n = math.min(3, #state.Bench.Checkers)
		for _, sq in emptyRowSquares(state, state.Max, n) do
			table.remove(state.Bench.Checkers)
			local pc = BoardState.NewPiece(state, "Checkers", "Man", sq[1], sq[2])
			emit(ev, { Type = "Spawn", PieceId = pc.Id, Side = "Checkers", Kind = "Man", To = Idx(sq[1], sq[2]), Balloon = true })
		end
	end,
}

-- 👑 Double Crown: არჩეული შაში + ყველაზე წინ წასული სხვა შაში ხდება დამკა
Power.KingMe = {
	Targets = Handlers.KingMe.Targets,
	Apply = function(state, side, a, ev)
		local p = state.Pieces[state.Cells[a.Target]]
		p.Kind = "Dame"
		state.Stats.Checkers.Crowns += 1
		emit(ev, { Type = "Crown", PieceId = p.Id, Ability = true })
		local best = nil
		for _, q in ownPieces(state, side) do
			if q.Kind == "Man" and (best == nil or q.Y < best.Y) then
				best = q
			end
		end
		if best then
			best.Kind = "Dame"
			state.Stats.Checkers.Crowns += 1
			emit(ev, { Type = "Crown", PieceId = best.Id, Ability = true })
		end
	end,
}

-- 💣 Swarm Bomb: შენი შაში აფეთქდება — ყველა ჭადრაკის ფიგურა მის გარშემო (მეფის გარდა) იჭმება, შაშიც იკარგება
Power.SwapHop = {
	Targets = function(state, side)
		local out = {}
		for _, p in ownPieces(state, side) do
			for _, d in MoveGenerator.ALL8 do
				local x, y = p.X + d[1], p.Y + d[2]
				if InBounds(state, x, y) then
					local v = BoardState.PieceAt(state, x, y)
					if v and v.Side ~= side and v.Kind ~= "King" then
						table.insert(out, ability("SwapHop", { Target = Idx(p.X, p.Y) }))
						break
					end
				end
			end
		end
		return out
	end,
	Apply = function(state, side, a, ev)
		local bomb = state.Pieces[state.Cells[a.Target]]
		local bx, by = bomb.X, bomb.Y
		for _, d in MoveGenerator.ALL8 do
			local x, y = bx + d[1], by + d[2]
			if InBounds(state, x, y) then
				local v = BoardState.PieceAt(state, x, y)
				if v and v.Side ~= side and v.Kind ~= "King" then
					damage(state, v, side, ev)
				end
			end
		end
		damage(state, bomb, Opponent(side), ev)
		checkInstantWin(state, ev)
	end,
}

for id, h in Power do
	local base = Handlers[id]
	Handlers[id] = {
		Targets = function(state, side)
			if BalanceConfig.PowerSpecials then
				return h.Targets(state, side)
			end
			return base.Targets(state, side)
		end,
		Apply = function(state, side, a, ev)
			if BalanceConfig.PowerSpecials then
				return h.Apply(state, side, a, ev)
			end
			return base.Apply(state, side, a, ev)
		end,
	}
end

RulesEngine.Handlers = Handlers

---------------------------------------------------------------------------
-- უნარის ხელმისაწვდომობა
---------------------------------------------------------------------------
function RulesEngine.CanUseAbility(state, side: string, id: string): (boolean, string?)
	local def = AbilityConfig.Abilities[id]
	if not def or def.Side ~= side then
		return false, "Unknown"
	end
	if state.Winner or state.Turn ~= side then
		return false, "NotYourTurn"
	end
	if state.Phase ~= "Main" then
		return false, "AfterMove"
	end
	local inLoadout = false
	for _, l in state.Loadouts[side] do
		if l == id then
			inLoadout = true
		end
	end
	if not inLoadout then
		return false, "NotEquipped"
	end
	if BalanceConfig.SpecialOncePerMatch then
		if (state.Stats[side].Abilities or 0) >= 1 then
			return false, "MaxUses"
		end
	elseif state.Energy[side] < def.Cost then
		return false, "Energy"
	end
	if def.Ultimate then
		if state.UltUsedThisTurn or state.UltUses[side] >= BalanceConfig.UltimateMaxUses then
			return false, "UltLimit"
		end
		if id == "GrandTactic" and state.GrandTactic then
			return false, "Active"
		end
	elseif def.Type == "Quick" and state.QuickUsed then
		return false, "QuickUsed"
	end
	if def.MaxUses and (state.AbilityUses[side][id] or 0) >= def.MaxUses then
		return false, "MaxUses"
	end
	return true, nil
end

function RulesEngine.GetAbilityActions(state, side: string, id: string)
	local handler = Handlers[id]
	if not handler then
		return {}
	end
	return handler.Targets(state, side)
end

---------------------------------------------------------------------------
-- ლეგალური მოქმედებები
---------------------------------------------------------------------------
function RulesEngine.GetLegalActions(state, options)
	if state.Winner then
		return {}
	end
	options = options or {}
	local side = state.Turn
	local actions = MoveGenerator.GetMoves(state, side)

	if state.Phase == "Chain" or state.Phase == "Extra" then
		table.insert(actions, { Type = "EndTurn" })
		return actions
	end

	if options.IncludeAbilities ~= false then
		for _, id in state.Loadouts[side] do
			if RulesEngine.CanUseAbility(state, side, id) then
				for _, a in RulesEngine.GetAbilityActions(state, side, id) do
					table.insert(actions, a)
				end
			end
		end
	end
	return actions
end

function RulesEngine.ActionKey(a): string
	return table.concat({
		tostring(a.Type),
		tostring(a.Id or ""),
		tostring(a.From or 0),
		tostring(a.To or 0),
		tostring(a.Target or 0),
	}, ":")
end

-- კლიენტის მოთხოვნის შემოწმება: აბრუნებს სერვერის ლეგალურ ასლს ან nil-ს
function RulesEngine.FindLegal(state, request)
	if type(request) ~= "table" then
		return nil
	end
	local clean = {
		Type = request.Type,
		Id = request.Id,
		From = tonumber(request.From),
		To = tonumber(request.To),
		Target = tonumber(request.Target),
	}
	local key = RulesEngine.ActionKey(clean)
	for _, a in RulesEngine.GetLegalActions(state) do
		if RulesEngine.ActionKey(a) == key then
			local copy = table.clone(a)
			if copy.Type == "Move" and type(request.Promote) == "string" then
				copy.Promote = request.Promote
			end
			return copy
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- მოქმედების შესრულება
---------------------------------------------------------------------------
function RulesEngine.ApplyAction(state, a, wantEvents: boolean?)
	local ev = if wantEvents then {} else nil
	if state.Winner then
		return ev
	end
	local side = state.Turn

	if a.Type == "Move" then
		applyMove(state, a, ev)
	elseif a.Type == "EndTurn" then
		state.Chain = nil
		if state.Extra then
			state.Extra = nil
		end
		state.GrandTactic = false
		endTurn(state, ev)
	elseif a.Type == "Ability" then
		local def = AbilityConfig.Abilities[a.Id]
		local cost = if BalanceConfig.SpecialOncePerMatch then 0 else def.Cost
		state.Energy[side] -= cost
		emit(ev, { Type = "Ability", Side = side, Id = a.Id, Target = a.Target, From = a.From, To = a.To })
		emit(ev, { Type = "Energy", Side = side, Value = state.Energy[side], Delta = -cost, Reason = "Ability" })
		state.Stats[side].Abilities += 1
		if def.MaxUses then
			state.AbilityUses[side][a.Id] = (state.AbilityUses[side][a.Id] or 0) + 1
		end
		if def.Ultimate then
			state.UltUses[side] += 1
			state.UltUsedThisTurn = true
		elseif def.Type == "Quick" then
			state.QuickUsed = true
		end

		local result = Handlers[a.Id].Apply(state, side, a, ev)
		checkInstantWin(state, ev)
		if not state.Winner and def.Type == "Action" and result ~= "Handled" then
			finishAction(state, if type(result) == "number" then result else nil, ev)
		end
	end
	return ev
end

---------------------------------------------------------------------------
-- სხვა
---------------------------------------------------------------------------
function RulesEngine.NewGame(options)
	local state = BoardState.New(options)
	state.Phase = "Main"
	-- პირველი სვლის დაწყება: ორივე გუნდი ყოველ თავის სვლაზე იღებს +1 ⚡ (პირველზეც)
	startTurn(state, nil)
	return state
end

function RulesEngine.Resign(state, side: string)
	local ev = {}
	setWinner(state, Opponent(side), "Resign", ev)
	return ev
end

function RulesEngine.ForceWin(state, winner: string, reason: string)
	local ev = {}
	setWinner(state, winner, reason, ev)
	return ev
end

RulesEngine.Clone = BoardState.Clone
RulesEngine.Serialize = BoardState.Serialize
RulesEngine.Deserialize = BoardState.Deserialize
RulesEngine.ArmyHP = BoardState.ArmyHP

return RulesEngine
