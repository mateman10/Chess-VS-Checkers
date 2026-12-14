--[[
	MatchService — Chess VS Checkers!
	სერვერი = მსაჯი. მართავს ყველა მატჩს:
	  • მატჩის დაწყება (Quick / Table / Bot / Party), მოთამაშეების დასმა, ბოტის ავატარი
	  • სვლების მიღება კლიენტიდან და შემოწმება (RulesEngine.FindLegal) — თაღლითობა შეუძლებელია
	  • ბოტის სვლები (BotService), ტაიმერი, ტაიმაუტები (ავტომატური სვლა), დანებება, გასვლა
	  • მაყურებლები (Spectate), ემოციები
	  • მატჩის დასრულება → MatchEnded სიგნალი (ეტაპი 4-ში: ჯილდოები, სტატისტიკა)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local BotConfig = require(Shared.Config.BotConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local RulesEngine = require(Shared.Rules.RulesEngine)
local BoardState = require(Shared.Rules.BoardState)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local TableService = require(Services.TableService)
local BotService = require(Services.BotService)
local MatchmakingService = require(Services.MatchmakingService)

local MatchService = {}
MatchService.MatchStarted = Signal.new() -- (match)
MatchService.MatchEnded = Signal.new() -- (summary)

-- ეტაპი 4: EconomyService აყენებს → function(player, summary): rewards table
MatchService.RewardHandler = nil
-- ეტაპი 4: DataService აყენებს → function(player, side): loadout
MatchService.LoadoutProvider = nil
-- ეტაპი 4: DataService აყენებს → function(player): { PieceSkin = { Chess = id, Checkers = id }, Board = id }
MatchService.CosmeticsProvider = nil

local matches = {} -- [id] = match
local playerMatch = {} -- [player] = id
local spectating = {} -- [player] = id
local nextId = 0
local rng = Random.new()

local SIDES = { "Chess", "Checkers" }
local Opponent = BoardState.Opponent

local function now(): number
	return workspace:GetServerTimeNow()
end

local function remote(name: string)
	return RemoteService.Get(name)
end

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function humans(match)
	local list = {}
	for _, side in SIDES do
		local p = match.Players[side]
		if not p.IsBot and p.Player and p.Player.Parent then
			table.insert(list, p.Player)
		end
	end
	return list
end

local function audience(match)
	local list = humans(match)
	for player in match.Spectators do
		if player.Parent then
			table.insert(list, player)
		end
	end
	return list
end

local function fireAll(match, remoteName: string, payload)
	local r = remote(remoteName)
	for _, player in audience(match) do
		r:FireClient(player, payload)
	end
end

local function sideOf(match, player: Player): string?
	for _, side in SIDES do
		if match.Players[side].Player == player then
			return side
		end
	end
	return nil
end

local function participantInfo(p)
	if p.IsBot then
		local level = BotConfig.Levels[p.BotLevel]
		return { Name = level.Name, IsBot = true, BotLevel = p.BotLevel, Emoji = level.Emoji, UserId = 0, Color = level.Color }
	end
	return { Name = p.Player.DisplayName, UserName = p.Player.Name, UserId = p.Player.UserId, IsBot = false }
end

local function turnTimeFor(mode: string, botLevel: string?): number
	-- ⏱️ საჭადრაკო საათი (მთელი მატჩის დრო თითო მხარეზე)
	local clock = BalanceConfig.MatchClock
	if clock then
		if mode == "Bot" and botLevel == "Easy" then
			return clock.BotEasy or clock.Bot or 300
		end
		return clock[mode] or clock.Quick or 300
	end
	local t = BalanceConfig.TurnTime
	if mode == "Bot" then
		if botLevel == "Easy" then
			return t.BotEasy
		end
		return t.Bot
	end
	return t[mode] or t.Quick
end

local function loadoutFor(participant, side: string)
	-- 🎲 შემთხვევითი სპეციალური ტაქტიკა (5-დან 1)
	local pool = AbilityConfig.SpecialPool and AbilityConfig.SpecialPool[side]
	if pool and #pool > 0 then
		return { pool[rng:NextInteger(1, #pool)] }
	end
	if not participant.IsBot and MatchService.LoadoutProvider then
		local ok, loadout = pcall(MatchService.LoadoutProvider, participant.Player, side)
		if ok and AbilityConfig.IsValidLoadout(side, loadout) then
			return loadout
		end
	end
	return table.clone(AbilityConfig.DefaultLoadout[side])
end

local function sanitizeAction(a)
	return {
		Type = a.Type,
		Id = a.Id,
		From = a.From,
		To = a.To,
		Target = a.Target,
		Over = a.Over,
		Promote = a.Promote,
	}
end

local function statePayload(match)
	return {
		MatchId = match.Id,
		State = RulesEngine.Serialize(match.State),
		Deadline = match.Deadline,
		TurnTime = match.TurnTime,
		Timeouts = table.clone(match.Timeouts),
		Clock = if match.Clock then table.clone(match.Clock) else nil,
		ClockSide = match.ClockSide,
		ServerTime = now(),
	}
end

local function cosmeticsOf(player: Player?)
	if player and MatchService.CosmeticsProvider then
		local ok, c = pcall(MatchService.CosmeticsProvider, player)
		if ok and type(c) == "table" then
			return c
		end
	end
	return nil
end

local function cosmeticsPayload(match, viewer: Player?)
	local result = {
		Chess = "Classic",
		Checkers = "Classic",
		YourBoard = nil,
		Bonk = { Chess = "Stars", Checkers = "Stars" },
		Dance = { Chess = "Spin", Checkers = "Spin" },
	}
	for _, side in SIDES do
		local p = match.Players[side]
		local c = cosmeticsOf(p.Player)
		if c then
			if c.PieceSkin and c.PieceSkin[side] then
				result[side] = c.PieceSkin[side]
			end
			result.Bonk[side] = c.BonkEffect or "Stars"
			result.Dance[side] = c.Dance or "Spin"
		end
	end
	local mine = cosmeticsOf(viewer)
	if mine and mine.Board then
		result.YourBoard = mine.Board
	end
	return result
end

local function startedPayload(match, yourSide: string, viewer: Player?)
	return {
		MatchId = match.Id,
		Mode = match.Mode,
		YourSide = yourSide,
		Players = {
			Chess = participantInfo(match.Players.Chess),
			Checkers = participantInfo(match.Players.Checkers),
		},
		BoardCFrame = match.Table.Anchor.CFrame,
		TableId = match.Table.Id,
		TileSize = GameConfig.Board.TileSize,
		TurnTime = match.TurnTime,
		IntroSeconds = if yourSide == "Spectator" then 0 else GameConfig.Match.IntroSeconds,
		State = RulesEngine.Serialize(match.State),
		Deadline = match.Deadline,
		BotLevel = match.BotLevel,
		Cosmetics = cosmeticsPayload(match, viewer),
	}
end

---------------------------------------------------------------------------
-- სვლის ციკლი
---------------------------------------------------------------------------
local beginTurn -- forward
local endMatch -- forward

local function botEmote(match, emote: string)
	for _, side in SIDES do
		local p = match.Players[side]
		if p.IsBot then
			TableService.SetBotFace(match.Table, emote)
			task.delay(2, function()
				if match.Table.BotModel then
					TableService.SetBotFace(match.Table, BotConfig.Levels[p.BotLevel].Emoji)
				end
			end)
			fireAll(match, "PlayEmote", { MatchId = match.Id, Side = side, UserId = 0, Emote = emote })
		end
	end
end

local function performAction(match, side: string, action, source: string): boolean
	if match.Ended or match.State.Turn ~= side then
		return false
	end
	local legal = RulesEngine.FindLegal(match.State, action)
	if not legal then
		return false
	end
	local events = RulesEngine.ApplyAction(match.State, legal, true)
	fireAll(match, "MatchEvent", {
		MatchId = match.Id,
		Side = side,
		Source = source,
		Action = sanitizeAction(legal),
		Events = events,
	})

	-- ბოტის რეაქციები 😮 / 😎
	if match.BotLevel and events then
		for _, e in events do
			if e.Type == "Bonk" and match.Players[e.Side] and match.Players[e.Side].IsBot and rng:NextNumber() < 0.3 then
				botEmote(match, "😮")
				break
			elseif e.Type == "Combo" and match.Players[side].IsBot then
				botEmote(match, "😎")
				break
			end
		end
	end

	if match.State.Winner then
		endMatch(match)
	else
		beginTurn(match, match.State.Turn ~= side)
	end
	return true
end

local function autoComplete(match, side: string, source: string)
	-- მთლიანი სვლის ავტომატური დასრულება (ჯაჭვის / Quick-ის ჩათვლით)
	local guard = 0
	while not match.Ended and match.State.Turn == side and guard < 12 do
		guard += 1
		local action = BotService.AutoAction(BoardState.Clone(match.State), {
			Random = function()
				return rng:NextNumber()
			end,
		})
		if not action or not performAction(match, side, action, source) then
			break
		end
	end
end

beginTurn = function(match, newTurn: boolean)
	if match.Ended then
		return
	end
	match.Version += 1
	local version = match.Version
	local side = match.State.Turn

	if match.TurnTime > 0 then
		-- ⏱️ საჭადრაკო საათი: წინა მხარეს ვაკლებთ დახარჯულ დროს, ახლა ამ მხარის საათი ითვლის
		local t = now()
		local bonus = BalanceConfig.ClockSideBonus or {}
		match.Clock = match.Clock or { Chess = match.TurnTime + (bonus.Chess or 0), Checkers = match.TurnTime + (bonus.Checkers or 0) }
		if match.ClockSide and match.ClockStart then
			match.Clock[match.ClockSide] = math.max(0, match.Clock[match.ClockSide] - (t - match.ClockStart))
			-- ➕ ყოველი სვლის შემდეგ (შაშის მე-2 სვლის ჩათვლით): +2 წამი + ანიმაციის დრო
			local continuing = not newTurn and match.ClockSide == side
			local finished = newTurn and match.ClockSide ~= side
			if continuing or finished then
				match.Clock[match.ClockSide] += (BalanceConfig.ClockIncrement or 0) + (BalanceConfig.ClockAnimationGrace or 0)
			end
		end
		match.ClockSide = side
		match.ClockStart = t
		if match.Players[side].IsBot then
			match.Deadline = nil -- ბოტს დრო არ ეწურება
		else
			match.Deadline = t + match.Clock[side]
		end
	else
		match.Deadline = nil
	end
	-- ↩️ Undo-სთვის: ბოტის მატჩში ვინახავთ მდგომარეობას მოთამაშის ყოველი სვლის დასაწყისში
	if newTurn and match.Mode == "Bot" and not match.Players[side].IsBot then
		table.insert(match.Snapshots, BoardState.Clone(match.State))
		if #match.Snapshots > 6 then
			table.remove(match.Snapshots, 1)
		end
	end

	fireAll(match, "MatchState", statePayload(match))

	local participant = match.Players[side]
	if participant.IsBot then
		task.spawn(function()
			local thinkStart = os.clock()
			local action = BotService.ChooseAction(BoardState.Clone(match.State), participant.BotLevel, {
				Random = function()
					return rng:NextNumber()
				end,
			})
			local wanted = BotService.ThinkDelay(participant.BotLevel, function()
				return rng:NextNumber()
			end)
			local elapsed = os.clock() - thinkStart
			if newTurn and elapsed < wanted then
				task.wait(wanted - elapsed)
			elseif not newTurn then
				task.wait(0.45)
			end
			if match.Ended or match.Version ~= version then
				return
			end
			if not action or not performAction(match, side, action, "Bot") then
				autoComplete(match, side, "Bot")
			end
		end)
	end
end

local function handleTimeout(match)
	local side = match.State.Turn
	local participant = match.Players[side]
	if participant.IsBot then
		return
	end
	-- ⏰ საათი ამოიწურა → მატჩი წაგებულია
	match.Timeouts[side] += 1
	if match.Clock then
		match.Clock[side] = 0
	end
	local player = participant.Player
	if player then
		RemoteService.Notify(player, "⏰ Time's up! You ran out of time.", "Warning", 3)
	end
	RulesEngine.ForceWin(match.State, Opponent(side), "Timeout")
	endMatch(match)
end

---------------------------------------------------------------------------
-- დაწყება
---------------------------------------------------------------------------
-- config = { Mode, Table, Chess = Player | { Bot = levelId }, Checkers = Player | { Bot = levelId } }
function MatchService.Start(config)
	local record = config.Table
	if not record then
		return nil
	end
	nextId += 1
	local id = nextId

	local players = {}
	local botLevel = nil
	for _, side in SIDES do
		local v = config[side]
		if typeof(v) == "Instance" and v:IsA("Player") then
			players[side] = { Player = v, IsBot = false }
		else
			botLevel = v.Bot
			players[side] = { IsBot = true, BotLevel = v.Bot }
		end
	end

	local rules = config.PartyRules
	local state = RulesEngine.NewGame({
		Mode = config.Mode,
		Seed = rng:NextInteger(1, 2147483000),
		MysteryBoxes = if rules then rules.Mystery else (config.Mode == "Party" or (botLevel ~= nil and BotConfig.Levels[botLevel].MysteryBoxes)),
		CollapseEnabled = if rules then rules.Collapse else nil,
		StartEnergy = if rules then { Chess = rules.StartEnergy, Checkers = rules.StartEnergy } else nil,
		Boosters = config.Boosters,
		Loadouts = {
			Chess = loadoutFor(players.Chess, "Chess"),
			Checkers = loadoutFor(players.Checkers, "Checkers"),
		},
	})

	local match = {
		Id = id,
		Mode = config.Mode,
		Table = record,
		State = state,
		Players = players,
		BotLevel = botLevel,
		Spectators = {},
		Released = {},
		TurnTime = if rules then rules.TurnTime else turnTimeFor(config.Mode, botLevel),
		PartyRules = rules,
		Snapshots = {},
		Deadline = nil,
		Timeouts = { Chess = 0, Checkers = 0 },
		Version = 0,
		Started = false,
		Ended = false,
		CreatedAt = os.clock(),
	}
	matches[id] = match
	TableService.MarkInMatch(record, id)

	for _, side in SIDES do
		local p = players[side]
		if p.IsBot then
			TableService.PlaceBot(record, side, p.BotLevel)
		else
			MatchService.ReleaseFromEnded(p.Player)
			playerMatch[p.Player] = id
			if spectating[p.Player] then
				MatchService.StopSpectating(p.Player)
			end
			TableService.SeatPlayer(p.Player, record, side)
		end
	end

	for _, side in SIDES do
		local p = players[side]
		if not p.IsBot then
			remote("MatchStarted"):FireClient(p.Player, startedPayload(match, side, p.Player))
		end
	end
	MatchService.MatchStarted:Fire(match)

	-- ✅ READY: მატჩი იწყება მხოლოდ მაშინ, როცა ორივე მოთამაშე დააჭერს READY-ს (ბოტი ყოველთვის მზადაა).
	-- თუ ვინმე 60 წამში არ დააჭერს — მატჩი მაინც იწყება.
	match.Ready = {}
	for _, side in SIDES do
		match.Ready[side] = players[side].IsBot
	end
	task.spawn(function()
		local t0 = os.clock()
		task.wait(1.5)
		while not match.Ended do
			if (match.Ready.Chess and match.Ready.Checkers) or os.clock() - t0 > (GameConfig.Match.ReadyTimeout or 60) then
				break
			end
			task.wait(0.2)
		end
		if match.Ended then
			return
		end
		match.Started = true
		beginTurn(match, true)
	end)
	return match
end

---------------------------------------------------------------------------
-- დასრულება
---------------------------------------------------------------------------
local function cleanup(match)
	for _, side in SIDES do
		local p = match.Players[side]
		if not p.IsBot and p.Player and not match.Released[p.Player] then
			local player = p.Player
			if playerMatch[player] == match.Id then
				playerMatch[player] = nil
			end
			if player.Parent then
				if match.Mode == "Table" then
					TableService.StandUpAtTable(player, match.Table, side)
				else
					TableService.ReturnToLobby(player)
				end
				MatchmakingService.SetBusy(player, false)
			end
		end
	end
	for player in match.Spectators do
		if spectating[player] == match.Id then
			spectating[player] = nil
		end
	end
	TableService.Release(match.Table)
	matches[match.Id] = nil
end

-- ↩️ მატჩის გაუქმება დაწყებამდე: არავინ იგებს / აგებს, ჯილდო და ქულა არ იცვლება
local function cancelMatch(match, leaver: Player?)
	if match.Ended then
		return
	end
	match.Ended = true
	match.Version += 1
	for _, side in SIDES do
		local p = match.Players[side]
		if not p.IsBot and p.Player and p.Player.Parent then
			remote("MatchEnded"):FireClient(p.Player, { MatchId = match.Id, YourSide = side, YourResult = "Cancelled", ResultsSeconds = 0 })
			if p.Player ~= leaver then
				RemoteService.Notify(p.Player, "Your opponent left before the start — no win or loss.", "Info", 4)
			end
		end
	end
	for player in match.Spectators do
		if player.Parent then
			remote("MatchEnded"):FireClient(player, { MatchId = match.Id, YourSide = "Spectator", YourResult = "Stopped", ResultsSeconds = 0 })
		end
	end
	cleanup(match)
end
MatchService.CancelMatch = cancelMatch

endMatch = function(match)
	if match.Ended then
		return
	end
	match.Ended = true
	match.Version += 1
	local state = match.State
	local winner = state.Winner or "Draw"
	local reason = state.WinReason or "Draw"

	local summary = {
		MatchId = match.Id,
		Mode = match.Mode,
		BotLevel = match.BotLevel,
		Winner = winner,
		Reason = reason,
		Rounds = state.Round,
		Duration = os.clock() - match.CreatedAt,
		Stats = { Chess = table.clone(state.Stats.Chess), Checkers = table.clone(state.Stats.Checkers) },
		ArmyHP = { Chess = BoardState.ArmyHP(state, "Chess"), Checkers = BoardState.ArmyHP(state, "Checkers") },
		Players = {},
	}

	for _, side in SIDES do
		local p = match.Players[side]
		local result = if winner == "Draw" then "Draw" elseif winner == side then "Win" else "Loss"
		summary.Players[side] = { Player = p.Player, IsBot = p.IsBot, BotLevel = p.BotLevel, Result = result }
	end

	if winner ~= "Draw" and match.Players[winner].IsBot then
		botEmote(match, "😎")
	end

	for _, side in SIDES do
		local p = match.Players[side]
		if not p.IsBot and p.Player and p.Player.Parent then
			local player = p.Player
			local result = summary.Players[side].Result
			local rewards = nil
			if MatchService.RewardHandler then
				local ok, r = pcall(MatchService.RewardHandler, player, summary, side)
				if ok then
					rewards = r
				else
					warn("[MatchService] RewardHandler: " .. tostring(r))
				end
			end
			if match.Mode == "Bot" and match.BotLevel == "Hard" and result == "Win" and not player:GetAttribute("ExpertUnlocked") then
				player:SetAttribute("ExpertUnlocked", true)
				RemoteService.Notify(player, "💠 OMEGA (EXPERT AI) unlocked!", "Success", 5)
			end
			remote("MatchEnded"):FireClient(player, {
				MatchId = match.Id,
				Winner = winner,
				Reason = reason,
				ReasonText = (if result == "Loss" and GameConfig.LossReasonText[reason] then GameConfig.LossReasonText[reason] else GameConfig.WinReasonText[reason]) or reason,
				YourSide = side,
				YourResult = result,
				Rounds = state.Round,
				Stats = summary.Stats,
				ArmyHP = summary.ArmyHP,
				Rewards = rewards,
				ResultsSeconds = GameConfig.Match.ResultsSeconds,
			})
		end
	end
	for player in match.Spectators do
		if player.Parent then
			remote("MatchEnded"):FireClient(player, {
				MatchId = match.Id,
				Winner = winner,
				Reason = reason,
				ReasonText = (if reason == "Resign" then "A player resigned." elseif reason == "Left" then "A player left." elseif reason == "Timeout" then "A player ran out of time ⏰" else GameConfig.WinReasonText[reason]) or reason,
				YourSide = "Spectator",
				YourResult = "Spectator",
				Rounds = state.Round,
				Stats = summary.Stats,
				ArmyHP = summary.ArmyHP,
				ResultsSeconds = GameConfig.Match.ResultsSeconds,
			})
		end
	end

	MatchService.MatchEnded:Fire(summary)
	task.delay(GameConfig.Match.ResultsSeconds, function()
		cleanup(match)
	end)
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
-- მიმდინარე (დაუსრულებელ) მატჩშია?
function MatchService.IsInMatch(player: Player): boolean
	local id = playerMatch[player]
	local match = id and matches[id]
	return match ~= nil and not match.Ended
end

-- მატჩიდან გათავისუფლება (შედეგების ეკრანიდან „Lobby“ / ახალი მატჩი)
function MatchService.ReleasePlayer(match, player: Player, teleport: boolean)
	if match.Released[player] then
		return
	end
	match.Released[player] = true
	if playerMatch[player] == match.Id then
		playerMatch[player] = nil
	end
	TableService.ForgetOccupant(match.Table, player)
	MatchmakingService.SetBusy(player, false)
	if teleport and player.Parent then
		local side = sideOf(match, player)
		if match.Mode == "Table" and side then
			TableService.StandUpAtTable(player, match.Table, side)
		else
			TableService.ReturnToLobby(player)
		end
	end
end

function MatchService.ReleaseFromEnded(player: Player)
	local id = playerMatch[player]
	local match = id and matches[id]
	if match and match.Ended then
		MatchService.ReleasePlayer(match, player, false)
		TableService.Unseat(player)
	end
end

function MatchService.GetMatchOf(player: Player)
	local id = playerMatch[player]
	return id and matches[id] or nil
end

function MatchService.StartBotMatch(player: Player, levelId: string, sideChoice: string?, fromQueue: boolean?, boosters)
	local level = BotConfig.Levels[levelId]
	if not level or level.Hidden then
		return false
	end
	if MatchService.IsInMatch(player) then
		RemoteService.Notify(player, "You are already in a match!", "Error")
		return false
	end
	if level.RequiresUnlock and not player:GetAttribute("ExpertUnlocked") then
		RemoteService.Notify(player, "🔒 Beat 🔥 BLAZE (HARD) to unlock OMEGA!", "Error", 4)
		return false
	end
	local side = sideChoice
	if side ~= "Chess" and side ~= "Checkers" then
		side = if rng:NextNumber() < 0.5 then "Chess" else "Checkers"
	end
	local record = TableService.AcquireArena()
	if not record then
		RemoteService.Notify(player, "All arenas are busy — try again in a moment!", "Error")
		return false
	end
	if fromQueue and MatchmakingService.IsQueued(player) then
		MatchmakingService.SetBusy(player, true)
	else
		MatchmakingService.Leave(player, true)
	end
	TableService.Unseat(player)
	local config = { Mode = "Bot", Table = record }
	config[side] = player
	config[Opponent(side)] = { Bot = levelId }
	if type(boosters) == "table" and MatchService.BoosterConsumer then
		local used = MatchService.BoosterConsumer(player, {
			EnergyDrink = boosters.EnergyDrink == true,
			BonusShield = boosters.BonusShield == true,
		})
		if next(used) then
			config.Boosters = { [side] = used }
		end
	end
	MatchService.Start(config)
	return true
end

function MatchService.StartPartyMatch(chessPlayer: Player, checkersPlayer: Player, rules)
	local record = TableService.AcquireArena()
	if not record then
		RemoteService.Notify(chessPlayer, "All arenas are busy — try again in a moment!", "Error")
		RemoteService.Notify(checkersPlayer, "All arenas are busy — try again in a moment!", "Error")
		return
	end
	TableService.Unseat(chessPlayer)
	TableService.Unseat(checkersPlayer)
	MatchService.Start({ Mode = "Party", Table = record, Chess = chessPlayer, Checkers = checkersPlayer, PartyRules = rules })
end

function MatchService.StartQuickMatch(chessPlayer: Player, checkersPlayer: Player)
	if not chessPlayer.Parent or not checkersPlayer.Parent then
		if chessPlayer.Parent then
			MatchmakingService.Join(chessPlayer, "Any")
		end
		if checkersPlayer.Parent then
			MatchmakingService.Join(checkersPlayer, "Any")
		end
		return
	end
	local record = TableService.AcquireArena()
	if not record then
		RemoteService.Notify(chessPlayer, "All arenas are busy — searching again…", "Error")
		RemoteService.Notify(checkersPlayer, "All arenas are busy — searching again…", "Error")
		MatchmakingService.Join(chessPlayer, "Chess")
		MatchmakingService.Join(checkersPlayer, "Checkers")
		return
	end
	TableService.Unseat(chessPlayer)
	TableService.Unseat(checkersPlayer)
	MatchService.Start({ Mode = "Quick", Table = record, Chess = chessPlayer, Checkers = checkersPlayer })
end

function MatchService.StartTableMatch(record, chessPlayer: Player, checkersPlayer: Player)
	MatchmakingService.Leave(chessPlayer, true)
	MatchmakingService.Leave(checkersPlayer, true)
	MatchService.Start({ Mode = "Table", Table = record, Chess = chessPlayer, Checkers = checkersPlayer })
end

function MatchService.AddSpectator(player: Player, record)
	local match = record.MatchId and matches[record.MatchId]
	if not match or match.Ended or MatchService.IsInMatch(player) then
		return
	end
	if spectating[player] then
		MatchService.StopSpectating(player)
	end
	spectating[player] = match.Id
	match.Spectators[player] = true
	remote("MatchStarted"):FireClient(player, startedPayload(match, "Spectator", player))
	remote("MatchState"):FireClient(player, statePayload(match))
end

function MatchService.StopSpectating(player: Player)
	local id = spectating[player]
	spectating[player] = nil
	local match = id and matches[id]
	if match then
		match.Spectators[player] = nil
	end
	remote("MatchEnded"):FireClient(player, { MatchId = id or 0, YourSide = "Spectator", YourResult = "Stopped", ResultsSeconds = 0 })
end

---------------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------------
local function onMatchAction(player: Player, payload)
	if type(payload) ~= "table" then
		return
	end
	local match = MatchService.GetMatchOf(player)
	if not match then
		return
	end
	if match.Ended then
		if payload.Type == "Leave" then
			MatchService.ReleasePlayer(match, player, true)
		end
		return
	end
	if not RemoteService.RateLimit(player, "MatchAction", 0.12) then
		return
	end
	local side = sideOf(match, player)
	if not side then
		return
	end

	if not match.Started then
		if payload.Type == "Ready" and match.Ready then
			if not match.Ready[side] then
				match.Ready[side] = true
				local other = match.Players[Opponent(side)]
				if not other.IsBot and other.Player then
					RemoteService.Notify(other.Player, "✅ Your opponent is ready!", "Info", 2.5)
				end
			end
		elseif payload.Type == "Leave" or payload.Type == "Resign" then
			cancelMatch(match, player) -- დაწყებამდე გასვლა = არაფერი იკარგება
		end
		return
	end
	if payload.Type == "Resign" then
		RulesEngine.Resign(match.State, side)
		endMatch(match)
		return
	end
	if match.State.Turn ~= side then
		RemoteService.Notify(player, "Wait for your turn!", "Error", 1.5)
		return
	end
	if payload.Type == "Auto" then
		if GameConfig.DebugAutoMove then
			match.Timeouts[side] = 0
			autoComplete(match, side, "Auto")
		end
		return
	end
	if payload.Type == "Hint" or payload.Type == "Undo" then
		if match.Mode ~= "Bot" or not MatchService.BoosterConsumer then
			RemoteService.Notify(player, "Boosters work only in Bot matches!", "Error", 2)
			return
		end
		if payload.Type == "Undo" and #match.Snapshots < 2 then
			RemoteService.Notify(player, "Nothing to undo yet!", "Error", 2)
			return
		end
		local used = MatchService.BoosterConsumer(player, { [payload.Type] = true })
		if not used[payload.Type] then
			RemoteService.Notify(player, "No " .. payload.Type .. " boosters left — buy more in 🛒 Shop!", "Error", 2.5)
			return
		end
		if payload.Type == "Hint" then
			-- 💡 საუკეთესო სვლა: ძლიერი ძებნა, შემთხვევითობის გარეშე, მხოლოდ ჩვეულებრივი სვლები
			local best = BotService.ChooseAction(BoardState.Clone(match.State), "Hint", { Random = function() return 0.5 end })
			if best and not match.Ended then
				remote("MatchEvent"):FireClient(player, {
					MatchId = match.Id,
					Side = side,
					Source = "Hint",
					Events = { { Type = "Hint", ActionType = best.Type, Id = best.Id, From = best.From, To = best.To, Target = best.Target } },
				})
			end
		else
			table.remove(match.Snapshots) -- ამ სვლის დასაწყისი
			local previous = table.remove(match.Snapshots)
			match.State = BoardState.Clone(previous)
			fireAll(match, "MatchEvent", { MatchId = match.Id, Side = side, Source = "Undo", Events = { { Type = "Undo", Side = side } } })
			beginTurn(match, true)
		end
		return
	end
	if payload.Type ~= "Move" and payload.Type ~= "Ability" and payload.Type ~= "EndTurn" then
		return
	end
	match.Timeouts[side] = 0
	if not performAction(match, side, payload, "Player") then
		RemoteService.Notify(player, "That move isn't allowed!", "Error", 1.5)
		remote("MatchState"):FireClient(player, statePayload(match))
	end
end

local function onEmote(player: Player, emote)
	if type(emote) ~= "string" or not RemoteService.RateLimit(player, "Emote", 2) then
		return
	end
	local allowed = false
	for _, e in GameConfig.FreeEmotes do
		if e == emote then
			allowed = true
		end
	end
	if MatchService.EmoteValidator then
		local ok, result = pcall(MatchService.EmoteValidator, player, emote)
		allowed = ok and result == true or allowed
	end
	if not allowed then
		return
	end
	local match = MatchService.GetMatchOf(player)
	if not match then
		return
	end
	fireAll(match, "PlayEmote", { MatchId = match.Id, Side = sideOf(match, player), UserId = player.UserId, Emote = emote })
end

local function onPlayerRemoving(player: Player)
	if spectating[player] then
		local id = spectating[player]
		spectating[player] = nil
		if matches[id] then
			matches[id].Spectators[player] = nil
		end
	end
	local match = MatchService.GetMatchOf(player)
	if match and not match.Ended then
		local side = sideOf(match, player)
		if side then
			if not match.Started then
				cancelMatch(match, player)
			else
				RulesEngine.ForceWin(match.State, Opponent(side), "Left")
				endMatch(match)
			end
		end
	end
	playerMatch[player] = nil
end

local function onCharacterAdded(player: Player)
	-- თუ მატჩის დროს პერსონაჟი თავიდან გაჩნდა, ისევ ვსვამთ
	task.delay(1, function()
		local match = MatchService.GetMatchOf(player)
		if match and not match.Ended then
			local side = sideOf(match, player)
			if side then
				TableService.SeatPlayer(player, match.Table, side)
			end
		end
	end)
end

function MatchService.Init()
	remote("MatchAction").OnServerEvent:Connect(onMatchAction)
	remote("PlayEmote").OnServerEvent:Connect(onEmote)
	remote("Spectate").OnServerEvent:Connect(function(player, payload)
		if type(payload) == "table" and payload.Stop then
			MatchService.StopSpectating(player)
		end
	end)
	remote("BotMatchRequest").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "BotMatch", 1.5) then
			return
		end
		MatchService.StartBotMatch(player, tostring(payload.Level), tostring(payload.Side), payload.FromQueue == true, payload.Boosters)
	end)

	TableService.TableReady:Connect(function(record, chess, checkers)
		MatchService.StartTableMatch(record, chess, checkers)
	end)
	TableService.WatchRequested:Connect(function(player, record)
		MatchService.AddSpectator(player, record)
	end)
	TableService.PlayerSat:Connect(function(player)
		if MatchmakingService.IsQueued(player) then
			MatchmakingService.Leave(player, true)
			RemoteService.Notify(player, "Left the queue — you sat at a table.", "Info", 2.5)
		end
	end)

	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			onCharacterAdded(player)
		end)
	end)
	for _, player in Players:GetPlayers() do
		player.CharacterAdded:Connect(function()
			onCharacterAdded(player)
		end)
	end

	-- ⏱️ ტაიმერის ციკლი
	RunService.Heartbeat:Connect(function()
		local t = now()
		for _, match in matches do
			if match.Started and not match.Ended and match.Deadline and t > match.Deadline and not match.TimeoutBusy then
				match.TimeoutBusy = true
				task.spawn(function()
					local ok, err = pcall(handleTimeout, match)
					if not ok then
						warn("[MatchService] timeout: " .. tostring(err))
					end
					match.TimeoutBusy = false
				end)
			end
		end
	end)
end

-- Studio ტესტი: ბოტი ბოტის წინააღმდეგ (Output-ში)
function MatchService.RunSelfTest(levelA: string, levelB: string)
	task.spawn(function()
		local state = RulesEngine.NewGame({ Seed = rng:NextInteger(1, 2147483000) })
		local moves = 0
		local t0 = os.clock()
		while not state.Winner and moves < 800 do
			local level = if state.Turn == "Chess" then levelA else levelB
			local a = BotService.ChooseAction(state, level, nil)
			if not a then
				break
			end
			RulesEngine.ApplyAction(state, a, false)
			moves += 1
		end
		print(string.format("🤖 Self-test %s (Chess) vs %s (Checkers): winner=%s reason=%s rounds=%d actions=%d time=%.1fs",
			levelA, levelB, tostring(state.Winner), tostring(state.WinReason), state.Round, moves, os.clock() - t0))
	end)
end

return MatchService
