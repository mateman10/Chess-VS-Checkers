--[[
	EconomyService — Chess VS Checkers!
	💰 Coins · 💎 Gems · ⭐ XP / დონეები · 🏆 Trophies · სტატისტიკა · leaderstats
	  • მატჩის ჯილდოები (MatchService.RewardHandler): რეჟიმი, დღის პირველი მოგება, Win Streak,
	    MEGA COMBO, მეგობრის ბონუსი, VIP +20%, Double Coins ×2, ბოტის დღიური ლიმიტი
	  • დონის აწევა: დონე × 25 💰, ყოველ 5 დონეზე +10 💎
	  • 💠 OMEGA-ს გახსნა (BLAZE-ის მოგებისას)
	  • Group ბონუსი, Tutorial ჯილდო
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local BotConfig = require(Shared.Config.BotConfig)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local GamePassService = require(Services.GamePassService)

local EconomyService = {}
EconomyService.MatchRewarded = Signal.new() -- (player, matchInfo)  → QuestService, FactionService
EconomyService.LevelUp = Signal.new() -- (player, newLevel)

---------------------------------------------------------------------------
-- leaderstats
---------------------------------------------------------------------------
local function updateLeaderstats(player: Player, data)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player
		for _, name in { "Trophies", "Wins", "Level" } do
			local v = Instance.new("IntValue")
			v.Name = name
			v.Parent = ls
		end
	end
	ls.Trophies.Value = data.Trophies
	ls.Wins.Value = data.Stats.Wins
	ls.Level.Value = data.Level
end

---------------------------------------------------------------------------
-- ვალუტა
---------------------------------------------------------------------------
function EconomyService.AddCurrency(player: Player, coins: number?, gems: number?, reason: string?)
	local data = DataService.Get(player)
	if not data then
		return false
	end
	data.Coins = math.max(0, data.Coins + math.floor(coins or 0))
	data.Gems = math.max(0, data.Gems + math.floor(gems or 0))
	DataService.Changed(player)
	return true
end

function EconomyService.Spend(player: Player, currency: string, amount: number): boolean
	local data = DataService.Get(player)
	if not data or amount < 0 then
		return false
	end
	local key = if currency == "Gems" then "Gems" else "Coins"
	if data[key] < amount then
		return false
	end
	data[key] -= amount
	DataService.Changed(player)
	return true
end

function EconomyService.AddXP(player: Player, xp: number)
	local data = DataService.Get(player)
	if not data then
		return 0
	end
	data.XP += math.floor(xp)
	local levelsGained = 0
	while data.Level < EconomyConfig.MaxLevel and data.XP >= EconomyConfig.XPForLevel(data.Level) do
		data.XP -= EconomyConfig.XPForLevel(data.Level)
		data.Level += 1
		levelsGained += 1
		local coins = data.Level * EconomyConfig.LevelUpCoinsPerLevel
		local gems = if data.Level % 5 == 0 then EconomyConfig.GemsEvery5Levels else 0
		data.Coins += coins
		data.Gems += gems
		RemoteService.Notify(player, string.format("⭐ LEVEL %d! +%d 💰%s", data.Level, coins, if gems > 0 then (" +" .. gems .. " 💎") else ""), "Reward", 5)
		EconomyService.LevelUp:Fire(player, data.Level)
	end
	updateLeaderstats(player, data)
	DataService.Changed(player)
	return levelsGained
end

local function friendInServer(player: Player): boolean
	for _, other in Players:GetPlayers() do
		if other ~= player then
			local ok, isFriend = pcall(function()
				return player:IsFriendsWith(other.UserId)
			end)
			if ok and isFriend then
				return true
			end
		end
	end
	return false
end

---------------------------------------------------------------------------
-- 🏁 მატჩის ჯილდო
---------------------------------------------------------------------------
function EconomyService.RewardMatch(player: Player, summary, side: string)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	local info = summary.Players[side]
	local result = info.Result
	local mode = summary.Mode
	local stats = summary.Stats[side] or {}
	local today = EconomyConfig.DayId()
	local short = (summary.Rounds or 0) < EconomyConfig.MinRoundsForRewards
	local bonuses = {}

	-- საბაზისო ჯილდო
	local base
	if mode == "Bot" then
		local r = BotConfig.Levels[summary.BotLevel].Rewards
		base = if result == "Win" then { Coins = r.WinCoins, XP = r.WinXP }
			elseif result == "Draw" then { Coins = math.floor((r.WinCoins + r.LossCoins) / 2), XP = math.floor((r.WinXP + r.LossXP) / 2) }
			else { Coins = r.LossCoins, XP = r.LossXP }
	else
		local table_ = EconomyConfig.MatchRewards[mode] or EconomyConfig.MatchRewards.Table
		base = table_[result] or table_.Loss
	end
	local coins, xp = base.Coins, base.XP
	if short then
		coins = math.floor(coins / 2)
		xp = math.floor(xp / 2)
	end

	-- 🤖 ბოტის დღიური ლიმიტი
	if mode == "Bot" and result == "Win" then
		if data.BotDaily.Day ~= today then
			data.BotDaily.Day = today
			data.BotDaily.Wins = 0
		end
		data.BotDaily.Wins += 1
		if data.BotDaily.Wins > EconomyConfig.BotDailyFullRewardWins then
			coins = math.floor(coins / 2)
			table.insert(bonuses, "🤖 Daily bot limit: ½ coins")
		end
	end

	-- 🌅 დღის პირველი მოგება
	if result == "Win" and data.FirstWinDay ~= today and not short then
		data.FirstWinDay = today
		coins += EconomyConfig.FirstWinOfDay.Coins
		xp += EconomyConfig.FirstWinOfDay.XP
		table.insert(bonuses, "🌅 First win of the day +" .. EconomyConfig.FirstWinOfDay.Coins)
	end

	-- 🔥 MEGA COMBO
	if (stats.BestCombo or 0) >= EconomyConfig.MegaComboBonus.MinCombo then
		coins += EconomyConfig.MegaComboBonus.Coins
		xp += EconomyConfig.MegaComboBonus.XP
		table.insert(bonuses, "🔥 MEGA COMBO +" .. EconomyConfig.MegaComboBonus.Coins)
	end

	-- 📈 Win Streak
	local s = data.Stats
	if result == "Win" then
		s.WinStreak += 1
		s.BestWinStreak = math.max(s.BestWinStreak, s.WinStreak)
	elseif result == "Loss" then
		s.WinStreak = 0
	end
	local multiplier = 1
	if result == "Win" and s.WinStreak > 1 then
		local streakBonus = math.min(EconomyConfig.WinStreakMax, (s.WinStreak - 1) * EconomyConfig.WinStreakStep)
		multiplier += streakBonus
		table.insert(bonuses, string.format("📈 Win streak x%d +%d%%", s.WinStreak, math.floor(streakBonus * 100 + 0.5)))
	end
	if friendInServer(player) then
		multiplier += EconomyConfig.FriendBonus
		table.insert(bonuses, "👥 Friend bonus +10%")
	end
	if GamePassService.Owns(player, "VIP") then
		multiplier += EconomyConfig.VIPBonus
		table.insert(bonuses, "👑 VIP +20%")
	end
	coins = math.floor(coins * multiplier + 0.5)
	if GamePassService.Owns(player, "DoubleCoins") then
		coins *= EconomyConfig.DoubleCoinsMultiplier
		table.insert(bonuses, "💰 Double Coins x2")
	end

	-- 🏆 Trophies (მხოლოდ Quick Match)
	local trophyDelta = 0
	if mode == "Bot" and result == "Win" then
		-- 🏆 ძლიერ ბოტებთან მოგებაც იძლევა თასებს (Ranked)
		local ProgressionConfig = require(game:GetService("ReplicatedStorage").Shared.Config.ProgressionConfig)
		trophyDelta = ProgressionConfig.BotTrophies[summary.BotLevel] or 0
		data.Trophies += trophyDelta
	elseif mode == "Quick" then
		trophyDelta = EconomyConfig.Trophies[result] or 0
		if short and trophyDelta > 0 then
			trophyDelta = math.floor(trophyDelta / 2)
		end
		data.Trophies = math.max(0, data.Trophies + trophyDelta)
	end

	-- 📊 სტატისტიკა
	s.MatchesPlayed += 1
	if result == "Win" then
		s.Wins += 1
		if side == "Chess" then
			s.ChessWins += 1
		else
			s.CheckersWins += 1
		end
		if mode == "Bot" then
			s.BotWins[summary.BotLevel] = (s.BotWins[summary.BotLevel] or 0) + 1
			if summary.BotLevel == "Hard" then
				data.ExpertUnlocked = true
				player:SetAttribute("ExpertUnlocked", true)
			end
		end
	elseif result == "Loss" then
		s.Losses += 1
	else
		s.Draws += 1
	end
	s.Bonks += stats.Bonks or 0
	s.ShieldsCracked += stats.Cracks or 0
	s.BestCombo = math.max(s.BestCombo, stats.BestCombo or 0)
	s.Promotions += stats.Promotions or 0
	s.Crowns += stats.Crowns or 0
	s.AbilitiesUsed += stats.Abilities or 0
	s.Breakthroughs = (s.Breakthroughs or 0) + (stats.Breakthroughs or 0)

	data.Coins += coins
	local oldLevel = data.Level
	EconomyService.AddXP(player, xp)

	local matchInfo = {
		Result = result,
		Side = side,
		Mode = mode,
		BotLevel = summary.BotLevel,
		Stats = stats,
		Short = short,
	}
	EconomyService.MatchRewarded:Fire(player, matchInfo)
	updateLeaderstats(player, data)
	DataService.Changed(player)

	return {
		Coins = coins,
		XP = xp,
		Trophies = trophyDelta,
		TotalTrophies = data.Trophies,
		LevelUp = if data.Level > oldLevel then data.Level else nil,
		Bonuses = bonuses,
	}
end

---------------------------------------------------------------------------
-- Init
---------------------------------------------------------------------------
function EconomyService.Init(deps)
	deps.MatchService.RewardHandler = function(player, summary, side)
		return EconomyService.RewardMatch(player, summary, side)
	end

	DataService.Loaded:Connect(function(player, data)
		updateLeaderstats(player, data)
		-- 👥 Group ბონუსი
		if GameConfig.GroupId ~= 0 and not data.GroupRewardClaimed then
			local ok, inGroup = pcall(function()
				return player:IsInGroup(GameConfig.GroupId)
			end)
			if ok and inGroup then
				data.GroupRewardClaimed = true
				data.Coins += EconomyConfig.GroupReward.Coins
				RemoteService.Notify(player, "💖 Thanks for joining our group! +" .. EconomyConfig.GroupReward.Coins .. " 💰 and the Fan title!", "Reward", 6)
				DataService.Changed(player)
			end
		end
	end)

	-- 🎓 Tutorial
	RemoteService.Get("CompleteTutorial").OnServerInvoke = function(player)
		local data = DataService.Get(player)
		if not data or data.TutorialDone then
			return false
		end
		data.TutorialDone = true
		data.Coins += EconomyConfig.TutorialReward.Coins
		DataService.Changed(player)
		RemoteService.Notify(player, "🎓 Tutorial complete! +" .. EconomyConfig.TutorialReward.Coins .. " 💰", "Reward", 4)
		return true
	end
end

return EconomyService
