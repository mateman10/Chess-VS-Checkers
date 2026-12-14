--[[
	EconomyConfig — Chess VS Checkers!
	ჯილდოები, დონეები, თასები (Trophies), ყოველდღიური ჯილდო, ბონუსები.
	ყველა რიცხვი აქ იცვლება — კოდის შეცვლა არ გჭირდება.
]]

local EconomyConfig = {}

-- 💰 Coins / ⭐ XP მატჩის ბოლოს (რეჟიმის მიხედვით)
EconomyConfig.MatchRewards = {
	Quick = { Win = { Coins = 50, XP = 40 }, Loss = { Coins = 15, XP = 15 }, Draw = { Coins = 25, XP = 25 } },
	Table = { Win = { Coins = 35, XP = 30 }, Loss = { Coins = 12, XP = 12 }, Draw = { Coins = 20, XP = 20 } },
	Party = { Win = { Coins = 35, XP = 30 }, Loss = { Coins = 12, XP = 12 }, Draw = { Coins = 20, XP = 20 } },
	-- Bot: იხ. BotConfig.Levels[*].Rewards
}

EconomyConfig.FirstWinOfDay = { Coins = 100, XP = 50 }
EconomyConfig.MegaComboBonus = { MinCombo = 4, Coins = 10, XP = 10 }
EconomyConfig.WinStreakStep = 0.10 -- +10% ყოველ მოგებაზე ზედიზედ
EconomyConfig.WinStreakMax = 0.50
EconomyConfig.FriendBonus = 0.10 -- მეგობარი სერვერზე
EconomyConfig.VIPBonus = 0.20
EconomyConfig.DoubleCoinsMultiplier = 2
EconomyConfig.BotDailyFullRewardWins = 25 -- ამის შემდეგ ბოტის Coins ნახევრდება
EconomyConfig.MinRoundsForRewards = 3 -- ძალიან მოკლე მატჩებზე (დანებება/გასვლა) ჯილდო ნაკლებია

-- 🏆 Trophies (მხოლოდ Quick Match)
EconomyConfig.Trophies = { Win = 20, Loss = -10, Draw = 5 }
EconomyConfig.Ranks = {
	{ Name = "Bronze", Emoji = "🥉", Min = 0 },
	{ Name = "Silver", Emoji = "🥈", Min = 200 },
	{ Name = "Gold", Emoji = "🥇", Min = 500 },
	{ Name = "Diamond", Emoji = "💎", Min = 1000 },
	{ Name = "Grandmaster", Emoji = "👑", Min = 2000 },
}

-- ⭐ დონეები
function EconomyConfig.XPForLevel(level: number): number
	return 100 + 50 * (level - 1)
end
EconomyConfig.LevelUpCoinsPerLevel = 25 -- დონე × 25
EconomyConfig.GemsEvery5Levels = 10
EconomyConfig.MaxLevel = 200

-- 🎁 ყოველდღიური ჯილდო (7 დღე, გამოტოვება = თავიდან)
EconomyConfig.DailyRewards = {
	{ Coins = 50 },
	{ Coins = 75 },
	{ Coins = 100 },
	{ Coins = 150 },
	{ Coins = 200 },
	{ Coins = 250 },
	{ Gems = 10 },
}
EconomyConfig.VIPDailyBonus = { Coins = 50, Gems = 1 }

EconomyConfig.TutorialReward = { Coins = 100 }

-- 👥 Roblox Group ბონუსი (GameConfig.GroupId)
EconomyConfig.GroupReward = { Coins = 300, Title = "Fan" }

-- ⚔️ Faction War: გამარჯვებული ფრაქციის წევრებს
EconomyConfig.FactionWinReward = { Gems = 5, Title = "FactionChampion" }

function EconomyConfig.RankFor(trophies: number)
	local current = EconomyConfig.Ranks[1]
	local nextRank = nil
	for i, r in EconomyConfig.Ranks do
		if trophies >= r.Min then
			current = r
			nextRank = EconomyConfig.Ranks[i + 1]
		end
	end
	return current, nextRank
end

-- დღის და კვირის ნომერი (UTC). კვირა იწყება ორშაბათს.
function EconomyConfig.DayId(t: number?): number
	return math.floor((t or os.time()) / 86400)
end

function EconomyConfig.WeekId(t: number?): number
	return math.floor(((t or os.time()) - 4 * 86400) / (7 * 86400))
end

function EconomyConfig.SecondsUntilNextDay(t: number?): number
	t = t or os.time()
	return 86400 - (t % 86400)
end

function EconomyConfig.SecondsUntilNextWeek(t: number?): number
	t = t or os.time()
	local w = EconomyConfig.WeekId(t)
	return (w + 1) * 7 * 86400 + 4 * 86400 - t
end

return EconomyConfig
