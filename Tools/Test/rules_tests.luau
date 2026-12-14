ONLY_UNIT = false
-- Chess VS Checkers! — rules & bot tests (run with Tools/Test/run_tests.py)
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local RulesEngine = require(RS.Shared.Rules.RulesEngine)
local BoardState = require(RS.Shared.Rules.BoardState)
local BalanceConfig = require(RS.Shared.Config.BalanceConfig)
local BotService = require(SSS.Server.Services.BotService)

local Idx = BoardState.Idx
local failures = 0
local passes = 0

local function check(cond, msg)
	if cond then
		passes += 1
	else
		failures += 1
		print("FAIL: " .. msg)
	end
end

local function invariants(state, label)
	local count = 0
	for id, p in state.Pieces do
		count += 1
		if p.Id ~= id then
			error(label .. ": piece id mismatch")
		end
		if state.Cells[Idx(p.X, p.Y)] ~= id then
			error(label .. ": cell mismatch for piece " .. id .. " " .. p.Kind .. " at " .. p.X .. "," .. p.Y)
		end
		if not BoardState.InBounds(state, p.X, p.Y) then
			error(label .. ": piece out of bounds")
		end
		if p.HP < 1 or p.HP > BalanceConfig.MaxHP then
			error(label .. ": bad HP " .. p.HP)
		end
	end
	local cellCount = 0
	for i = 1, 64 do
		local id = state.Cells[i]
		if id ~= 0 then
			cellCount += 1
			local p = state.Pieces[id]
			if not p or Idx(p.X, p.Y) ~= i then
				error(label .. ": dangling cell " .. i)
			end
		end
	end
	if cellCount ~= count then
		error(label .. ": count mismatch")
	end
	for _, side in { "Chess", "Checkers" } do
		if state.Energy[side] < 0 or state.Energy[side] > BalanceConfig.MaxEnergy then
			error(label .. ": bad energy")
		end
	end
end

-- empty board helper
local function emptyState(opts)
	local s = RulesEngine.NewGame(opts or { Seed = 7, TemplateIndex = 1 })
	for id, p in s.Pieces do
		s.Cells[Idx(p.X, p.Y)] = 0
		s.Pieces[id] = nil
	end
	s.Tiles = {}
	return s
end

local function find(actions, pred)
	for _, a in actions do
		if pred(a) then
			return a
		end
	end
	return nil
end


-- 🧪 Unit tests below exercise every rule module with the ORIGINAL "full" ruleset
-- (shields, energy, tiles, collapse...). The shipped game uses the simplified preset;
-- it is restored right after the unit tests and checked separately.
local PieceConfig = require(RS.Shared.Config.PieceConfig)
local AbilityConfig = require(RS.Shared.Config.AbilityConfig)
local function snapshot(t)
	local c = {}
	for k, v in t do
		c[k] = if type(v) == "table" then table.clone(v) else v
	end
	return c
end
local SHIPPED = snapshot(BalanceConfig)
local SHIPPED_SETUP = table.clone(PieceConfig.CheckersSetup)
local SHIPPED_CHESS = table.clone(PieceConfig.ChessSetup)
local SHIPPED_LOADOUT = snapshot(AbilityConfig.DefaultLoadout)
local SHIPPED_SLOTS = AbilityConfig.SlotCount
local SHIPPED_COST = { GrandTactic = AbilityConfig.Abilities.GrandTactic.Cost, KingMe = AbilityConfig.Abilities.KingMe.Cost }
do
	BalanceConfig.MaxHP = 2
	BalanceConfig.StartHP = { King = 2, Queen = 2, Rook = 2, Bishop = 1, Knight = 1, Pawn = 1, Man = 1, Dame = 1 }
	BalanceConfig.TripleCrownCount = 3
	BalanceConfig.UltimateMaxUses = 2
	BalanceConfig.CollapseEnabled = true
	BalanceConfig.MagicTilesEnabled = true
	BalanceConfig.SwarmStrikeEnabled = true
	BalanceConfig.CheckersMovesPerTurn = 1
	BalanceConfig.SwarmSecondMove = "Any"
	BalanceConfig.SpecialOncePerMatch = false
	BalanceConfig.BreakthroughEnabled = false
	BalanceConfig.PowerSpecials = false
	BalanceConfig.FinalRound = 40
	local setup = {}
	for y = 7, 8 do
		for x = 1, 8 do
			table.insert(setup, { Kind = "Man", X = x, Y = y })
		end
	end
	PieceConfig.CheckersSetup = setup
	local chess = {}
	for i, k in { "Rook", "Knight", "Bishop", "Queen", "King", "Bishop", "Knight", "Rook" } do
		table.insert(chess, { Kind = k, X = i, Y = 1 })
	end
	for x = 3, 6 do
		table.insert(chess, { Kind = "Pawn", X = x, Y = 2 })
	end
	PieceConfig.ChessSetup = chess
	AbilityConfig.DefaultLoadout = {
		Chess = { "RoyalGuard", "CastleSwap", "Reinforcements", "GrandTactic" },
		Checkers = { "Dash", "StackUp", "BounceBack", "KingMe" },
	}
	AbilityConfig.SlotCount = 4
	AbilityConfig.Abilities.GrandTactic.Cost = 8
	AbilityConfig.Abilities.KingMe.Cost = 8
end

---------------------------------------------------------------- unit tests
do -- initial setup
	local s = RulesEngine.NewGame({ Seed = 1, TemplateIndex = 1 })
	check(BoardState.CountSide(s, "Chess") == 12, "12 chess pieces")
	check(BoardState.CountSide(s, "Checkers") == 16, "16 checkers")
	check(BoardState.ArmyHP(s, "Chess") == 16, "chess HP 16")
	check(BoardState.ArmyHP(s, "Checkers") == 16, "checkers HP 16")
	check(s.Turn == "Checkers", "checkers first")
	check(s.Energy.Checkers == 3, "first turn energy +1 (2+1)")
	local acts = RulesEngine.GetLegalActions(s)
	check(#acts > 0, "has opening actions")
	invariants(s, "setup")
end

do -- man jump with shield crack, then bonk on second jump attempt not allowed
	local s = emptyState()
	s.Turn = "Checkers"
	local man = BoardState.NewPiece(s, "Checkers", "Man", 4, 5)
	local queen = BoardState.NewPiece(s, "Chess", "Queen", 5, 4) -- HP 2
	BoardState.NewPiece(s, "Chess", "King", 1, 1)
	local acts = RulesEngine.GetLegalActions(s)
	local jump = find(acts, function(a) return a.Type == "Move" and a.Over == Idx(5, 4) end)
	check(jump ~= nil, "man can jump queen")
	local ev = RulesEngine.ApplyAction(s, jump, true)
	check(s.Pieces[queen.Id] and s.Pieces[queen.Id].HP == 1, "queen shield cracked")
	check(man.X == 6 and man.Y == 3, "man landed beyond")
	check(s.Turn == "Chess", "turn passed after single jump")
	invariants(s, "crack")
end

do -- chess capture on tower bounces back
	local s = emptyState()
	s.Turn = "Chess"
	s.Phase = "Main"
	local rook = BoardState.NewPiece(s, "Chess", "Rook", 1, 1)
	BoardState.NewPiece(s, "Chess", "King", 8, 1)
	local tower = BoardState.NewPiece(s, "Checkers", "Man", 1, 5)
	tower.HP, tower.Stack = 2, 2
	BoardState.NewPiece(s, "Checkers", "Man", 8, 8)
	local acts = RulesEngine.GetLegalActions(s)
	local hit = find(acts, function(a) return a.Type == "Move" and a.To == Idx(1, 5) end)
	check(hit ~= nil, "rook can attack tower")
	RulesEngine.ApplyAction(s, hit, true)
	check(rook.X == 1 and rook.Y == 1, "rook bounced back")
	check(tower.HP == 1 and tower.Stack == 1, "tower lost a layer")
	check(#s.Bench.Checkers == 1, "layer on bench")
	invariants(s, "tower")
end

do -- chain jump double hop + combo energy
	local s = emptyState()
	s.Turn = "Checkers"
	s.Energy.Checkers = 0
	local man = BoardState.NewPiece(s, "Checkers", "Man", 2, 7)
	BoardState.NewPiece(s, "Chess", "Pawn", 3, 6)
	BoardState.NewPiece(s, "Chess", "Pawn", 5, 4)
	BoardState.NewPiece(s, "Chess", "King", 8, 1)
	local j1 = find(RulesEngine.GetLegalActions(s), function(a) return a.Over == Idx(3, 6) end)
	RulesEngine.ApplyAction(s, j1, true)
	check(s.Phase == "Chain" and s.Turn == "Checkers", "chain continues")
	local acts = RulesEngine.GetLegalActions(s)
	check(find(acts, function(a) return a.Type == "EndTurn" end) ~= nil, "can end chain")
	local j2 = find(acts, function(a) return a.Over == Idx(5, 4) end)
	check(j2 ~= nil, "second jump available")
	RulesEngine.ApplyAction(s, j2, true)
	check(man.X == 6 and man.Y == 3, "double hop landed")
	check(s.Energy.Checkers >= 3, "bonk+bonk+combo energy (got " .. s.Energy.Checkers .. ")")
	check(s.Turn == "Chess", "turn passed after chain")
	invariants(s, "chain")
end

do -- crowning and triple crown win
	local s = emptyState()
	s.Turn = "Checkers"
	BoardState.NewPiece(s, "Chess", "King", 8, 8)
	BoardState.NewPiece(s, "Checkers", "Dame", 1, 5)
	BoardState.NewPiece(s, "Checkers", "Dame", 1, 7)
	local man = BoardState.NewPiece(s, "Checkers", "Man", 4, 2)
	local step = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" and a.From == Idx(4, 2) and a.To == Idx(3, 1) end)
	RulesEngine.ApplyAction(s, step, true)
	check(man.Kind == "Dame", "man crowned")
	check(s.Winner == "Checkers" and s.WinReason == "TripleCrown", "triple crown win")
end

do -- pawn promotion
	local s = emptyState()
	s.Turn = "Chess"
	local pawn = BoardState.NewPiece(s, "Chess", "Pawn", 2, 7)
	BoardState.NewPiece(s, "Chess", "King", 5, 1)
	BoardState.NewPiece(s, "Checkers", "Man", 7, 7)
	local m = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" and a.To == Idx(2, 8) end)
	local legal = RulesEngine.FindLegal(s, { Type = "Move", From = m.From, To = m.To, Promote = "Knight" })
	RulesEngine.ApplyAction(s, legal, true)
	check(pawn.Kind == "Knight" and pawn.HP == 1, "pawn promoted to chosen piece")
end

do -- topple the king
	local s = emptyState()
	s.Turn = "Checkers"
	local king = BoardState.NewPiece(s, "Chess", "King", 4, 4)
	king.HP = 1
	BoardState.NewPiece(s, "Checkers", "Man", 5, 5)
	local j = find(RulesEngine.GetLegalActions(s), function(a) return a.Over == Idx(4, 4) end)
	RulesEngine.ApplyAction(s, j, true)
	check(s.Winner == "Checkers" and s.WinReason == "ToppleKing", "topple king")
end

do -- clean sweep
	local s = emptyState()
	s.Turn = "Chess"
	BoardState.NewPiece(s, "Chess", "King", 4, 4)
	BoardState.NewPiece(s, "Checkers", "Man", 5, 5)
	local m = find(RulesEngine.GetLegalActions(s), function(a) return a.To == Idx(5, 5) end)
	RulesEngine.ApplyAction(s, m, true)
	check(s.Winner == "Chess" and s.WinReason == "CleanSweep", "clean sweep")
end

do -- abilities: every default + alt ability can be applied without breaking invariants
	local all = {
		Chess = { "RoyalGuard", "CastleSwap", "Reinforcements", "GrandTactic", "BishopBlink", "RoyalFreeze", "QueensStorm" },
		Checkers = { "Dash", "StackUp", "BounceBack", "KingMe", "SwapHop", "StickyGoo", "RainbowRush" },
	}
	for side, ids in all do
		for _, id in ids do
			local s = RulesEngine.NewGame({ Seed = 99, TemplateIndex = 3, Loadouts = { Chess = all.Chess, Checkers = all.Checkers } })
			s.Turn = side
			s.Energy[side] = 10
			if id == "BounceBack" then
				table.insert(s.Bench.Checkers, "Man")
				-- free a back-row square
				local p = BoardState.PieceAt(s, 1, 8)
				BoardState.RemovePiece(s, p, false)
			end
			if id == "SwapHop" then
				BoardState.PieceAt(s, 4, 8).Kind = "Dame"
			end
			if id == "QueensStorm" or id == "BishopBlink" then
				-- open lines
				for _, pos in { { 3, 2 }, { 4, 2 }, { 5, 2 } } do
					local p = BoardState.PieceAt(s, pos[1], pos[2])
					if p then
						BoardState.RemovePiece(s, p, false)
					end
				end
			end
			local targets = RulesEngine.GetAbilityActions(s, side, id)
			check(#targets > 0, id .. " has targets")
			if #targets > 0 then
				local ok, err = pcall(function()
					RulesEngine.ApplyAction(s, targets[1], true)
					invariants(s, id)
				end)
				check(ok, id .. " applies: " .. tostring(err))
			end
		end
	end
end

do -- grand tactic gives a second move
	local s = RulesEngine.NewGame({ Seed = 5, TemplateIndex = 2 })
	s.Turn = "Chess"
	s.Energy.Chess = 10
	local gt = RulesEngine.GetAbilityActions(s, "Chess", "GrandTactic")[1]
	RulesEngine.ApplyAction(s, gt, true)
	local m1 = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" end)
	RulesEngine.ApplyAction(s, m1, true)
	check(s.Turn == "Chess" and s.Phase == "Extra", "extra move phase")
	local m2 = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" end)
	check(m2 ~= nil and m2.PieceId ~= m1.PieceId, "second move uses different piece")
	RulesEngine.ApplyAction(s, m2, true)
	check(s.Turn == "Checkers", "turn passes after 2 moves")
end

do -- collapse floats away edge pieces and king on edge loses (deterministic)
	local s = RulesEngine.NewGame({ Seed = 3, TemplateIndex = 1 })
	s.Round = BalanceConfig.Collapse1Round - 1
	s.Turn = "Chess" -- next turn is Checkers -> new round -> collapse
	RulesEngine.ApplyAction(s, { Type = "EndTurn" }, true)
	check(s.CollapseLevel == 1 and s.Min == 2 and s.Max == 7, "collapse level 1 bounds")
	check(s.Winner == "Checkers", "king left on edge floats away -> checkers win (got " .. tostring(s.Winner) .. ")")

	local s2 = RulesEngine.NewGame({ Seed = 4, TemplateIndex = 1 })
	local king = BoardState.FindKing(s2)
	BoardState.MovePieceTo(s2, king, 5, 4)
	s2.Round = BalanceConfig.Collapse1Round - 1
	s2.Turn = "Chess"
	RulesEngine.ApplyAction(s2, { Type = "EndTurn" }, true)
	check(s2.Winner == nil, "king inside survives collapse")
	check(BoardState.CountSide(s2, "Chess") < 12, "edge chess pieces floated away")
	invariants(s2, "collapse")
end

do -- serialize / deserialize keeps the same legal actions
	local s = RulesEngine.NewGame({ Seed = 11, TemplateIndex = 4 })
	for _ = 1, 12 do
		local a = BotService.ChooseAction(s, "Easy", { Random = math.random })
		RulesEngine.ApplyAction(s, a, true)
	end
	local d = RulesEngine.Deserialize(RulesEngine.Serialize(s))
	local k1, k2 = {}, {}
	for _, a in RulesEngine.GetLegalActions(s) do
		table.insert(k1, RulesEngine.ActionKey(a))
	end
	for _, a in RulesEngine.GetLegalActions(d) do
		table.insert(k2, RulesEngine.ActionKey(a))
	end
	table.sort(k1)
	table.sort(k2)
	check(table.concat(k1, ",") == table.concat(k2, ","), "client legal actions match server")
end


-- ♻️ back to the shipped (simplified) rules
for k in BalanceConfig do
	BalanceConfig[k] = nil
end
for k, v in SHIPPED do
	BalanceConfig[k] = v
end
PieceConfig.CheckersSetup = SHIPPED_SETUP
PieceConfig.ChessSetup = SHIPPED_CHESS
AbilityConfig.DefaultLoadout = SHIPPED_LOADOUT
AbilityConfig.SlotCount = SHIPPED_SLOTS
AbilityConfig.Abilities.GrandTactic.Cost = SHIPPED_COST.GrandTactic
AbilityConfig.Abilities.KingMe.Cost = SHIPPED_COST.KingMe

do -- 🎯 simplified shipped rules
	local s = RulesEngine.NewGame({ Seed = 3 })
	check(BoardState.CountSide(s, "Chess") == 16, "simple: 16 chess pieces")
	check(BoardState.CountSide(s, "Checkers") == 24, "simple: 24 checkers")
	check(BoardState.ArmyHP(s, "Chess") == 16, "simple: no shields (chess HP 16)")
	check(next(s.Tiles) == nil, "simple: no magic tiles")
	check(s.CollapseEnabled == false, "simple: no collapse")
	local kingMe = find(RulesEngine.GetLegalActions(s), function(a)
		return a.Type == "Ability" and a.Id == "KingMe"
	end)
	check(kingMe ~= nil, "simple: King Me! usable from turn 1 (no energy needed)")
	if kingMe then
		RulesEngine.ApplyAction(s, kingMe, false)
		check(BoardState.CountDames(s) >= 1, "simple: King Me! makes a king")
		local again = find(RulesEngine.GetLegalActions(s), function(a)
			return a.Type == "Ability" and a.Id == "KingMe"
		end)
		check(again == nil, "simple: special used only once")
	end
	invariants(s, "simple")
end

do -- 🏰 castling (both sides of the board)
	local s = emptyState({ Seed = 9 })
	s.Turn = "Chess"
	local king = BoardState.NewPiece(s, "Chess", "King", 5, 1)
	local rookH = BoardState.NewPiece(s, "Chess", "Rook", 8, 1)
	local rookA = BoardState.NewPiece(s, "Chess", "Rook", 1, 1)
	BoardState.NewPiece(s, "Checkers", "Man", 1, 8)
	local acts = RulesEngine.GetLegalActions(s)
	local short = find(acts, function(a) return a.Type == "Move" and a.From == Idx(5, 1) and a.To == Idx(7, 1) end)
	local long = find(acts, function(a) return a.Type == "Move" and a.From == Idx(5, 1) and a.To == Idx(3, 1) end)
	check(short ~= nil and short.Castle == rookH.Id, "castling: short castle available")
	check(long ~= nil and long.Castle == rookA.Id, "castling: long castle available")
	if short then
		RulesEngine.ApplyAction(s, short, false)
		check(king.X == 7 and rookH.X == 6 and rookH.Y == 1, "castling: king g1, rook f1")
		invariants(s, "castle")
	end
	-- blocked / moved rook → no castling
	local s2 = emptyState({ Seed = 9 })
	s2.Turn = "Chess"
	BoardState.NewPiece(s2, "Chess", "King", 5, 1)
	local r2 = BoardState.NewPiece(s2, "Chess", "Rook", 8, 1)
	r2.Moved = true
	BoardState.NewPiece(s2, "Checkers", "Man", 1, 8)
	local none = find(RulesEngine.GetLegalActions(s2), function(a) return a.Castle ~= nil end)
	check(none == nil, "castling: not allowed after rook moved")
end

do -- 🎲 special pool: 5 per side, every one works, once per match
	for _, side in { "Chess", "Checkers" } do
		local pool = AbilityConfig.SpecialPool[side]
		check(#pool == 5, "special pool has 5 for " .. side)
		for _, id in pool do
			local def = AbilityConfig.Abilities[id]
			check(def ~= nil and def.Side == side, "special exists: " .. id)
			local s = RulesEngine.NewGame({ Seed = 21, Loadouts = { Chess = { if side == "Chess" then id else "GrandTactic" }, Checkers = { if side == "Checkers" then id else "KingMe" } } })
			local ok = pcall(RulesEngine.GetAbilityActions, s, side, id)
			check(ok, "special has handler: " .. id)
		end
	end
	local s = RulesEngine.NewGame({ Seed = 22, Loadouts = { Chess = { "GrandTactic" }, Checkers = { "Dash" } } })
	local dash = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Ability" and a.Id == "Dash" end)
	check(dash ~= nil, "Dash usable turn 1 for free")
	if dash then
		RulesEngine.ApplyAction(s, dash, false)
		-- play until it's checkers' main phase again
		local guard = 0
		while not s.Winner and not (s.Turn == "Checkers" and s.Phase == "Main") and guard < 20 do
			RulesEngine.ApplyAction(s, BotService.ChooseAction(s, "Easy", { Random = math.random }), false)
			guard += 1
		end
		local again = RulesEngine.CanUseAbility(s, "Checkers", "Dash")
		check(not again, "special only once per match")
		invariants(s, "special")
	end
end

do -- 🤖 bots wait until round 3 for their special; humans can use it at once
	local s = RulesEngine.NewGame({ Seed = 31, Loadouts = { Chess = { "GrandTactic" }, Checkers = { "RainbowRush" } } })
	local early = false
	for _ = 1, 8 do
		if s.Winner or s.Round >= 3 then
			break
		end
		local a = BotService.ChooseAction(s, "Expert", { Random = math.random })
		if a.Type == "Ability" then
			early = true
		end
		RulesEngine.ApplyAction(s, a, false)
	end
	check(not early, "bot does not use special before round 3")
	check((s.Stats.Checkers.Abilities or 0) <= 1, "bot stats restored after search")
	local h = RulesEngine.NewGame({ Seed = 32, Loadouts = { Chess = { "GrandTactic" }, Checkers = { "RainbowRush" } } })
	check(RulesEngine.CanUseAbility(h, "Checkers", "RainbowRush"), "human can use special in round 1")
end

do -- ⭐ client copy knows the special was used (no second use shown as available)
	local s = RulesEngine.NewGame({ Seed = 41, Loadouts = { Chess = { "GrandTactic" }, Checkers = { "Dash" } } })
	local dash = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Ability" and a.Id == "Dash" end)
	if dash then
		RulesEngine.ApplyAction(s, dash, false)
	end
	local d = RulesEngine.Deserialize(RulesEngine.Serialize(s))
	check(d.Stats.Checkers.Abilities == 1, "client state: special marked used")
end

do -- 🚀 breakthrough: a checker reaching row 1 leaves the board and scores
	local savedGoal = BalanceConfig.BreakthroughGoal
	BalanceConfig.BreakthroughGoal = 2 -- ტესტი: 2 გარღვევის ლოგიკა
	local s = emptyState({ Seed = 51 })
	s.StartHP = { Chess = 1, Checkers = 24 }
	s.Turn = "Checkers"
	BoardState.NewPiece(s, "Chess", "King", 8, 8)
	local m = BoardState.NewPiece(s, "Checkers", "Man", 3, 2)
	BoardState.NewPiece(s, "Checkers", "Man", 6, 5)
	local step = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" and a.From == Idx(3, 2) and a.To == Idx(2, 1) end)
	check(step ~= nil, "breakthrough: step to last row available")
	if step then
		RulesEngine.ApplyAction(s, step, false)
		check(s.Pieces[m.Id] == nil, "breakthrough: checker left the board")
		check((s.Breakthroughs or 0) == 1, "breakthrough: counted")
		check(s.Winner == nil, "breakthrough: 1 is not enough to win")
		invariants(s, "breakthrough")
		local d = RulesEngine.Deserialize(RulesEngine.Serialize(s))
		check(d.Breakthroughs == 1, "breakthrough: client sees the count")
	end
	s.Breakthroughs = BalanceConfig.BreakthroughGoal - 1
	s.Turn = "Checkers"
	s.Phase = "Main"
	s.Extra = nil
	s.SwarmExtraUsed = false
	local m2 = BoardState.NewPiece(s, "Checkers", "Man", 5, 2)
	local step2 = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" and a.From == Idx(5, 2) and (a.To == Idx(4, 1) or a.To == Idx(6, 1)) end)
	if step2 then
		RulesEngine.ApplyAction(s, step2, false)
		check(s.Winner == "Checkers" and s.WinReason == "Breakthrough", "breakthrough: goal reached = checkers win")
	else
		check(false, "breakthrough: second step found")
	end
	BalanceConfig.BreakthroughGoal = savedGoal
end

do -- ♔ chess must capture ALL checkers (clean sweep)
	local s = emptyState({ Seed = 52 })
	s.StartHP = { Chess = 2, Checkers = 24 }
	s.Turn = "Chess"
	BoardState.NewPiece(s, "Chess", "King", 1, 1)
	BoardState.NewPiece(s, "Chess", "Rook", 4, 1)
	BoardState.NewPiece(s, "Checkers", "Man", 4, 6)
	local cap = find(RulesEngine.GetLegalActions(s), function(a) return a.Type == "Move" and a.To == Idx(4, 6) end)
	check(cap ~= nil, "clean sweep: rook capture available")
	if cap then
		RulesEngine.ApplyAction(s, cap, false)
		check(s.Winner == "Chess" and s.WinReason == "CleanSweep", "last checker captured = chess wins")
	end
end

do -- 💪 power specials do what they say
	local function game(chessId, checkersId, seed)
		return RulesEngine.NewGame({ Seed = seed, Loadouts = { Chess = { chessId }, Checkers = { checkersId } } })
	end
	local function useFirst(s, side, id)
		local acts = RulesEngine.GetAbilityActions(s, side, id)
		check(#acts > 0, id .. " has targets")
		if #acts > 0 then
			s.Turn = side
			s.Phase = "Main"
			RulesEngine.ApplyAction(s, acts[1], false)
		end
		return acts[1]
	end
	-- Reinforcements: +3 pawns
	local s = game("Reinforcements", "KingMe", 61)
	s.Turn = "Chess"
	-- clear row 2 a little so there is room
	for _, p in s.Pieces do
		if p.Kind == "Pawn" and (p.X == 4 or p.X == 5 or p.X == 3) then
			s.Cells[Idx(p.X, p.Y)] = 0
			s.Pieces[p.Id] = nil
		end
	end
	local before = BoardState.CountSide(s, "Chess")
	useFirst(s, "Chess", "Reinforcements")
	check(BoardState.CountSide(s, "Chess") == before + 3, "Reinforcements spawns 3 pawns")
	invariants(s, "reinforce")
	-- Cannon Shot: captures target + neighbours in its row
	local c = game("CastleSwap", "KingMe", 62)
	c.Turn = "Chess"
	local beforeC = BoardState.CountSide(c, "Checkers")
	local acts = RulesEngine.GetAbilityActions(c, "Chess", "CastleSwap")
	local mid = find(acts, function(a) local x, y = BoardState.XY(a.Target) return x == 4 and y == 7 end)
	check(mid ~= nil, "cannon can target d7")
	if mid then
		RulesEngine.ApplyAction(c, mid, false)
		check(BoardState.CountSide(c, "Checkers") == beforeC - 3, "Cannon Shot captures 3 in a row")
	end
	invariants(c, "cannon")
	-- Double Crown: 2 dames
	local k = game("GrandTactic", "KingMe", 63)
	local km = find(RulesEngine.GetLegalActions(k), function(a) return a.Type == "Ability" and a.Id == "KingMe" end)
	if km then
		RulesEngine.ApplyAction(k, km, false)
	end
	check(BoardState.CountDames(k) == 2, "Double Crown makes 2 kings")
	-- Ice Wall freezes an area
	local f = game("RoyalFreeze", "KingMe", 64)
	f.Turn = "Chess"
	local facts = RulesEngine.GetAbilityActions(f, "Chess", "RoyalFreeze")
	local fmid = find(facts, function(a) local x, y = BoardState.XY(a.Target) return x == 4 and y == 7 end)
	if fmid then
		RulesEngine.ApplyAction(f, fmid, false)
		local frozen = 0
		for _, p in f.Pieces do
			if p.Side == "Checkers" and BoardState.IsFrozen(f, p) then
				frozen += 1
			end
		end
		check(frozen >= 6, "Ice Wall freezes a 3x3 area (" .. frozen .. ")")
	else
		check(false, "Ice Wall target found")
	end
	-- Triple Strike: chess gets 3 moves
	local g = game("GrandTactic", "KingMe", 65)
	g.Turn = "Chess"
	g.Phase = "Main"
	local gt = find(RulesEngine.GetLegalActions(g), function(a) return a.Type == "Ability" and a.Id == "GrandTactic" end)
	check(gt ~= nil, "Triple Strike usable")
	if gt then
		RulesEngine.ApplyAction(g, gt, false)
		local moves = 0
		for _ = 1, 5 do
			if g.Turn ~= "Chess" or g.Winner then
				break
			end
			local mv = find(RulesEngine.GetLegalActions(g), function(a) return a.Type == "Move" end)
			if not mv then
				break
			end
			RulesEngine.ApplyAction(g, mv, false)
			moves += 1
		end
		check(moves == 3, "Triple Strike = 3 moves (" .. moves .. ")")
	end
end

print(string.format("unit tests: %d passed, %d failed", passes, failures))
if ONLY_UNIT then return end

---------------------------------------------------------------- self play
local function playGame(chessLevel, checkersLevel, seed, maxActions)
	math.randomseed(seed)
	local s = RulesEngine.NewGame({ Seed = seed, MysteryBoxes = (seed % 3 == 0) })
	local actions = 0
	local timeBySide = { Chess = 0, Checkers = 0 }
	local callsBySide = { Chess = 0, Checkers = 0 }
	local maxTime = 0
	while not s.Winner and actions < maxActions do
		local side = s.Turn
		local level = if side == "Chess" then chessLevel else checkersLevel
		local t0 = os.clock()
		local a = BotService.ChooseAction(s, level, { Random = math.random })
		local dt = os.clock() - t0
		timeBySide[side] += dt
		callsBySide[side] += 1
		if dt > maxTime then
			maxTime = dt
		end
		if not a then
			error("bot returned nil action at round " .. s.Round)
		end
		local legal = RulesEngine.FindLegal(s, a)
		if not legal then
			error("bot chose illegal action " .. RulesEngine.ActionKey(a))
		end
		RulesEngine.ApplyAction(s, legal, true)
		invariants(s, "selfplay")
		actions += 1
	end
	return s, actions, timeBySide, callsBySide, maxTime
end

local function series(chessLevel, checkersLevel, games, seedBase)
	local wins = { Chess = 0, Checkers = 0, Draw = 0, None = 0 }
	local reasons = {}
	local rounds = 0
	local tTotal, tCalls, tMax = 0, 0, 0
	for g = 1, games do
		local s, n, tb, cb, mx = playGame(chessLevel, checkersLevel, seedBase + g * 7919, 600)
		local w = s.Winner or "None"
		wins[w] += 1
		local r = tostring(s.WinReason)
		reasons[r] = (reasons[r] or 0) + 1
		rounds += s.Round
		tTotal += tb.Chess + tb.Checkers
		tCalls += cb.Chess + cb.Checkers
		if mx > tMax then
			tMax = mx
		end
	end
	local rs = {}
	for k, v in reasons do
		table.insert(rs, k .. "=" .. v)
	end
	table.sort(rs)
	print(string.format("%-6s(Chess) vs %-6s(Checkers) x%d -> Chess %d | Checkers %d | Draw %d | None %d | avgRound %.1f | %s | avg %.3fs max %.2fs per move",
		chessLevel, checkersLevel, games, wins.Chess, wins.Checkers, wins.Draw, wins.None, rounds / games, table.concat(rs, " "),
		tTotal / math.max(1, tCalls), tMax))
end

series("Easy", "Easy", 40, 1)
series("Medium", "Medium", 30, 2)
series("Medium", "Easy", 10, 3)
series("Easy", "Medium", 10, 4)
series("Hard", "Medium", 6, 5)
series("Medium", "Hard", 6, 6)
series("Hard", "Hard", 6, 7)
series("Expert", "Hard", 3, 8)
series("Hard", "Expert", 3, 9)

if failures > 0 then
	error("unit test failures: " .. failures)
end
print("ALL DONE")
