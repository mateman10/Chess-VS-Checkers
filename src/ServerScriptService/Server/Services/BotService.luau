--[[
	BotService — Chess VS Checkers!
	AI ბოტი 4 დონით:
	  ⚙️ Easy   (NOVA)         — შემთხვევითი, ხანდახან ართმევს
	  ⚡ Medium (VOLT)         — Greedy: ირჩევს საუკეთესოს 1 სვლით წინ
	  🔥 Hard   (BLAZE)        — Minimax + Alpha-Beta, 2 სვლა წინ
	  💠 Expert (OMEGA)        — Iterative Deepening, 4 სვლამდე წინ, დროის ლიმიტით

	BotService.ChooseAction(state, levelId, opts) → action
	opts = { Random = function(): number, Yield = function(), Clock = function(): number }
	(Roblox-ში ავტომატურად: Random.new(), task.wait(), os.clock())
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local RulesEngine = require(Shared.Rules.RulesEngine)
local BoardState = require(Shared.Rules.BoardState)
local MoveGenerator = require(Shared.Rules.MoveGenerator)
local BotConfig = require(Shared.Config.BotConfig)
local PieceConfig = require(Shared.Config.PieceConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local TileConfig = require(Shared.Config.TileConfig)

local BotService = {}

local W = BotConfig.Eval
local Kinds = PieceConfig.Kinds
local Opponent = BoardState.Opponent
local InBounds = BoardState.InBounds

---------------------------------------------------------------------------
-- 📊 შეფასება (side-ის თვალით: + კარგია side-ისთვის)
---------------------------------------------------------------------------
local function nextCollapseBounds(state)
	if not state.CollapseEnabled then
		return nil
	end
	local level = state.CollapseLevel
	local nextRound = if level == 0 then BalanceConfig.Collapse1Round elseif level == 1 then BalanceConfig.Collapse2Round else nil
	if not nextRound then
		return nil
	end
	local roundsLeft = nextRound - state.Round
	if roundsLeft > 3 then
		return nil
	end
	return level + 2, BalanceConfig.BoardSize - level - 1
end

local function pieceValue(state, p, dangerMin, dangerMax)
	local v = Kinds[p.Kind].Value
	v += (p.HP - 1) * W.Shield
	if p.Kind == "Man" then
		local advance = state.Max - p.Y
		v += advance * W.ManAdvance
		if p.Y == state.Min + 1 then
			v += W.NearCrown
		end
	elseif p.Kind == "Pawn" then
		v += (p.Y - state.Min) * W.PawnAdvance
	end
	if dangerMin and (p.X < dangerMin or p.X > dangerMax or p.Y < dangerMin or p.Y > dangerMax) then
		if p.Kind == "King" then
			v -= W.KingCollapseDanger
		else
			v -= v * W.CollapseDanger
		end
	end
	return v
end

function BotService.Evaluate(state, side: string): number
	if state.Winner then
		if state.Winner == side then
			return W.Win
		elseif state.Winner == "Draw" then
			return 0
		end
		return -W.Win
	end

	local dangerMin, dangerMax = nextCollapseBounds(state)
	local score = 0
	local dames = 0
	local king = nil
	for _, p in state.Pieces do
		local v = pieceValue(state, p, dangerMin, dangerMax)
		if p.Side == side then
			score += v
		else
			score -= v
		end
		if p.Kind == "Dame" then
			dames += 1
		elseif p.Kind == "King" then
			king = p
		end
	end

	local opp = Opponent(side)
	score += (state.Energy[side] - state.Energy[opp]) * W.Energy

	for _, c in TileConfig.CrownTiles do
		if InBounds(state, c.X, c.Y) then
			local p = BoardState.PieceAt(state, c.X, c.Y)
			if p then
				score += if p.Side == side then W.CrownTile else -W.CrownTile
			end
		end
	end

	if king then
		local threats = MoveGenerator.CheckerThreatsOn(state, king)
		if threats > 0 then
			local penalty = threats * (if king.HP <= 1 then W.KingThreatLowHP else W.KingThreat)
			score += if side == "Chess" then -penalty else penalty
		end
	end

	-- 🚀 გარღვევის რეჟიმი
	if BalanceConfig.BreakthroughEnabled then
		local esc = state.Breakthroughs or 0
		local goal = BalanceConfig.BreakthroughGoal
		local escScore = esc * W.Breakthrough + (if esc == goal - 1 then W.Breakthrough else 0)
		score += if side == "Checkers" then escScore else -escScore
		if state.StartHP then
			local captured = state.StartHP.Checkers - BoardState.CountSide(state, "Checkers") - esc
			local capGoal = if (BalanceConfig.ChessCaptureGoal or 0) > 0 then BalanceConfig.ChessCaptureGoal else state.StartHP.Checkers
			local capScore = captured * W.CaptureGoal + (if captured >= capGoal - 2 then 4 else 0)
			score += if side == "Chess" then capScore else -capScore
		end
		-- შაში, რომლის წინ (დიაგონალზე) ცარიელი უჯრაა და ახლოსაა ბოლოსთან
		for _, p in state.Pieces do
			if p.Side == "Checkers" and p.Y <= state.Min + 2 then
				local open = 0
				for _, dx in { -1, 1 } do
					local nx, ny = p.X + dx, p.Y - 1
					if InBounds(state, nx, ny) and state.Cells[BoardState.Idx(nx, ny)] == 0 then
						open += 1
					end
				end
				local v = open * W.OpenLane * (state.Min + 3 - p.Y)
				score += if side == "Checkers" then v else -v
			end
		end
	end

	if dames >= BalanceConfig.TripleCrownCount - 1 then
		local bonus = W.TwoDames * (dames - (BalanceConfig.TripleCrownCount - 2))
		score += if side == "Checkers" then bonus else -bonus
	end

	return score
end

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function defaultOpts(opts)
	opts = opts or {}
	if not opts.Random then
		if Random then
			local rng = Random.new()
			opts.Random = function()
				return rng:NextNumber()
			end
		else
			opts.Random = math.random
		end
	end
	if not opts.Yield then
		opts.Yield = function()
			if task then
				task.wait()
			end
		end
	end
	if not opts.Clock then
		opts.Clock = os.clock
	end
	return opts
end

local function pick(list, rnd)
	if #list == 0 then
		return nil
	end
	return list[math.floor(rnd() * #list) + 1]
end

local function isUltimate(a)
	if a.Type ~= "Ability" then
		return false
	end
	local def = AbilityConfig.Abilities[a.Id]
	return def ~= nil and def.Ultimate
end

local function isCapture(a)
	return a.Type == "Move" and (a.Over ~= nil or a.Capture ~= nil)
		or (a.Type == "Ability" and a.Id == "QueensStorm" and a.Capture ~= nil)
end

local function captureValue(state, a)
	if a.Capture then
		local victim = state.Pieces[a.Capture]
		if victim then
			return Kinds[victim.Kind].Value + (if victim.HP <= 1 then 2 else 0)
		end
	end
	return 0
end

-- სვლების დალაგება: ჯერ თავდასხმები (ძვირფასი მსხვერპლი პირველი), შემდეგ გარდაქმნები, შემდეგ სხვა
local function orderActions(state, actions)
	local scored = {}
	for i, a in actions do
		local s = 0
		if a.Type == "Move" then
			if a.Capture then
				s = 100 + captureValue(state, a) * 10
			end
			if a.Promotion then
				s += 80
			end
		elseif a.Type == "Ability" then
			s = 20
		elseif a.Type == "EndTurn" then
			s = -5
		end
		scored[i] = { a = a, s = s, i = i }
	end
	table.sort(scored, function(x, y)
		if x.s ~= y.s then
			return x.s > y.s
		end
		return x.i < y.i
	end)
	local out = table.create(#scored)
	for i, e in scored do
		out[i] = e.a
	end
	return out
end

-- უნარების სამიზნეების შეკვეცა: თითო უნარზე მხოლოდ საუკეთესო K
local function prunedAbilities(state, side, k, allowUlt)
	local out = {}
	if state.Phase ~= "Main" then
		return out
	end
	for _, id in state.Loadouts[side] do
		local def = AbilityConfig.Abilities[id]
		if def and (allowUlt or not def.Ultimate) and RulesEngine.CanUseAbility(state, side, id) then
			local targets = RulesEngine.GetAbilityActions(state, side, id)
			if #targets <= k then
				for _, a in targets do
					table.insert(out, a)
				end
			else
				local scored = {}
				for _, a in targets do
					local c = BoardState.Clone(state)
					RulesEngine.ApplyAction(c, a, false)
					table.insert(scored, { a = a, s = BotService.Evaluate(c, side) })
				end
				table.sort(scored, function(x, y)
					return x.s > y.s
				end)
				for i = 1, k do
					table.insert(out, scored[i].a)
				end
			end
		end
	end
	return out
end

local function candidates(state, withAbilities, k, allowUlt)
	local moves = MoveGenerator.GetMoves(state, state.Turn)
	if state.Phase == "Chain" or state.Phase == "Extra" then
		table.insert(moves, { Type = "EndTurn" })
	elseif withAbilities then
		for _, a in prunedAbilities(state, state.Turn, k, allowUlt) do
			table.insert(moves, a)
		end
	end
	return orderActions(state, moves)
end

---------------------------------------------------------------------------
-- ⚙️ Easy (NOVA)
---------------------------------------------------------------------------
local function chooseEasy(state, level, opts)
	local rnd = opts.Random
	local actions = RulesEngine.GetLegalActions(state)
	if #actions == 0 then
		return nil
	end

	if state.Phase == "Chain" then
		local jumps = {}
		for _, a in actions do
			if a.Type == "Move" then
				table.insert(jumps, a)
			end
		end
		if #jumps > 0 and rnd() < level.ChainContinueChance then
			return pick(jumps, rnd)
		end
		return { Type = "EndTurn" }
	end

	local moves, captures, abilities = {}, {}, {}
	for _, a in actions do
		if a.Type == "Move" then
			table.insert(moves, a)
			if isCapture(a) then
				table.insert(captures, a)
			end
		elseif a.Type == "Ability" and (level.UseUltimates or not isUltimate(a)) then
			table.insert(abilities, a)
		end
	end

	if #abilities > 0 and rnd() < level.AbilityChance then
		return pick(abilities, rnd)
	end
	if #captures > 0 and rnd() < level.CaptureChance then
		return pick(captures, rnd)
	end
	if #moves > 0 then
		return pick(moves, rnd)
	end
	return pick(actions, rnd)
end

---------------------------------------------------------------------------
-- ⚡ Medium (VOLT, Greedy)
---------------------------------------------------------------------------
local function greedyValue(state, side, depthLeft)
	-- ჩვენი სვლის დასრულებამდე ვაგრძელებთ საუკეთესო არჩევანით (Quick / ჯაჭვი / Extra)
	if state.Winner or state.Turn ~= side or depthLeft <= 0 then
		return BotService.Evaluate(state, side)
	end
	local best = -math.huge
	for _, a in candidates(state, false, 0, false) do
		local c = BoardState.Clone(state)
		RulesEngine.ApplyAction(c, a, false)
		local v = greedyValue(c, side, depthLeft - 1)
		if v > best then
			best = v
		end
	end
	if best == -math.huge then
		return BotService.Evaluate(state, side)
	end
	return best
end

local function chooseGreedy(state, level, opts)
	local side = state.Turn
	local rnd = opts.Random
	local list = candidates(state, true, 2, level.UseUltimates)
	local best, bestScore = nil, -math.huge
	for _, a in list do
		local c = BoardState.Clone(state)
		RulesEngine.ApplyAction(c, a, false)
		local v = greedyValue(c, side, 6) + (rnd() - 0.5) * 2 * (level.Noise or 0)
		if v > bestScore then
			best, bestScore = a, v
		end
	end
	return best
end

---------------------------------------------------------------------------
-- 🔥 Hard (BLAZE) / 💠 Expert (OMEGA) (Minimax + Alpha-Beta)
-- სიღრმე ითვლება „სრული სვლებით“: Quick უნარი, ჯაჭვი და Extra სვლა სიღრმეს არ ხარჯავს.
---------------------------------------------------------------------------
local function search(state, depth, alpha, beta, ctx, ply)
	ctx.Nodes += 1
	if ctx.Nodes % 250 == 0 then
		ctx.Opts.Yield()
		if ctx.Opts.Clock() - ctx.Start > ctx.Budget or ctx.Nodes > ctx.NodeLimit then
			ctx.TimeUp = true
		end
	end

	if state.Winner then
		local v = BotService.Evaluate(state, ctx.Side)
		if v > 0 then
			return v - ply
		elseif v < 0 then
			return v + ply
		end
		return 0
	end
	if depth <= 0 then
		return BotService.Evaluate(state, ctx.Side)
	end

	local withAbilities = (state.TurnNumber - ctx.RootTurn) < ctx.AbilityPlies
	local list = candidates(state, withAbilities, ctx.K, ctx.UseUlt)
	if #list == 0 then
		return BotService.Evaluate(state, ctx.Side)
	end

	local maximizing = state.Turn == ctx.Side
	local best = if maximizing then -math.huge else math.huge
	for _, a in list do
		local c = BoardState.Clone(state)
		RulesEngine.ApplyAction(c, a, false)
		local nd = if (c.Turn ~= state.Turn or c.Winner) then depth - 1 else depth
		local v = search(c, nd, alpha, beta, ctx, ply + 1)
		if maximizing then
			if v > best then
				best = v
			end
			if best > alpha then
				alpha = best
			end
		else
			if v < best then
				best = v
			end
			if best < beta then
				beta = best
			end
		end
		if alpha >= beta or ctx.TimeUp then
			break
		end
	end
	return best
end

local function rootSearch(state, level, opts, depth, ctx, ordered)
	local side = state.Turn
	local results = {}
	local alpha = -math.huge
	for _, a in ordered do
		local c = BoardState.Clone(state)
		RulesEngine.ApplyAction(c, a, false)
		local nd = if (c.Turn ~= side or c.Winner) then depth - 1 else depth
		local v = search(c, nd, alpha, math.huge, ctx, 1)
		v += (opts.Random() - 0.5) * 2 * (level.Noise or 0)
		table.insert(results, { a = a, v = v })
		if v > alpha then
			alpha = v
		end
		if ctx.TimeUp then
			break
		end
	end
	table.sort(results, function(x, y)
		return x.v > y.v
	end)
	return results
end

local function chooseSearch(state, level, opts)
	local ctx = {
		Side = state.Turn,
		RootTurn = state.TurnNumber,
		AbilityPlies = level.AbilityPlies or 1,
		K = level.AbilityTargetsPerAbility or 3,
		UseUlt = level.UseUltimates,
		Nodes = 0,
		NodeLimit = level.NodeLimit or 50000,
		Start = opts.Clock(),
		Budget = level.TimeBudget or 2,
		TimeUp = false,
		Opts = opts,
	}
	local ordered = candidates(state, true, ctx.K, ctx.UseUlt)
	if #ordered == 0 then
		return nil
	end
	if #ordered == 1 then
		return ordered[1]
	end

	if level.Search == "Minimax" then
		local results = rootSearch(state, level, opts, level.Depth or 2, ctx, ordered)
		return results[1] and results[1].a or ordered[1]
	end

	-- Iterative deepening
	local best = ordered[1]
	for depth = 1, level.MaxDepth or 4 do
		local results = rootSearch(state, level, opts, depth, ctx, ordered)
		if ctx.TimeUp and depth > 1 then
			-- დაუსრულებელი იტერაცია: ვენდობით მხოლოდ თუ ძველი საუკეთესო პირველი შემოწმდა
			if results[1] and results[1].a == ordered[1] then
				best = results[1].a
			end
			break
		end
		if results[1] then
			best = results[1].a
			local reordered = {}
			local seen = {}
			for _, r in results do
				table.insert(reordered, r.a)
				seen[r.a] = true
			end
			for _, a in ordered do
				if not seen[a] then
					table.insert(reordered, a)
				end
			end
			ordered = reordered
		end
		if ctx.TimeUp then
			break
		end
	end
	return best
end

---------------------------------------------------------------------------
-- მთავარი
---------------------------------------------------------------------------
function BotService.ChooseAction(state, levelId: string, opts)
	opts = defaultOpts(opts)
	local level = BotConfig.Levels[levelId] or BotConfig.Levels.Medium
	if state.Winner then
		return nil
	end

	-- 🤖 ბოტი ტაქტიკას არ იყენებს პირველ რაუნდებში (დასაწყისი ყოველთვის ერთნაირად გამოიყურება)
	local side = state.Turn
	local blockedSpecial = BalanceConfig.SpecialOncePerMatch and (state.Round or 1) < (BalanceConfig.BotSpecialFromRound or 1)
	local savedUses = state.Stats[side].Abilities
	if blockedSpecial then
		state.Stats[side].Abilities = 99 -- დროებით „გამოყენებულია“ → ძებნა ტაქტიკას ვერ ხედავს
	end

	local choice
	if level.Search == "Random" then
		choice = chooseEasy(state, level, opts)
	elseif level.Search == "Greedy" then
		choice = chooseGreedy(state, level, opts)
	else
		choice = chooseSearch(state, level, opts)
	end

	if not choice then
		local legal = RulesEngine.GetLegalActions(state)
		for _, a in legal do
			if a.Type ~= "Ability" then
				choice = a
				break
			end
		end
		choice = choice or legal[1]
	end
	if blockedSpecial then
		state.Stats[side].Abilities = savedUses
	end
	if choice and choice.Type == "Move" and choice.Promotion then
		choice = table.clone(choice)
		choice.Promote = "Queen"
	end
	return choice
end

-- სწრაფი ავტომატური სვლა (ტაიმაუტისას / Auto Move ღილაკი)
function BotService.AutoAction(state, opts)
	return BotService.ChooseAction(state, "Medium", opts)
end

function BotService.GetLevel(levelId: string)
	return BotConfig.Levels[levelId]
end

function BotService.ThinkDelay(levelId: string, rnd): number
	local level = BotConfig.Levels[levelId] or BotConfig.Levels.Medium
	local t = level.ThinkTime or { 0.6, 1.2 }
	local r = if rnd then rnd() else math.random()
	return t[1] + (t[2] - t[1]) * r
end

return BotService
