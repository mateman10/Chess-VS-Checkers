--[[
	BotConfig — Chess VS Checkers!
	ბოტის 4 დონე. ფერები hex ფორმატშია (Color3.fromHex-ით გარდაიქმნება კლიენტზე).
]]

local BotConfig = {}

BotConfig.Order = { "Easy", "Medium", "Hard", "Expert" }

BotConfig.Levels = {
	Easy = {
		Id = "Easy",
		Name = "NOVA",
		Emoji = "🤖",
		Label = "EASY",
		Color = "#3f8f88",
		Description = "Friendly training droid. Perfect for learning.",
		Search = "Random",
		CaptureChance = 0.4,
		AbilityChance = 0.12,
		ChainContinueChance = 0.6,
		UseUltimates = false,
		ThinkTime = { 0.6, 1.2 },
		MysteryBoxes = true,
		Rewards = { WinCoins = 10, LossCoins = 2, WinXP = 15, LossXP = 5 },
	},
	Medium = {
		Id = "Medium",
		Name = "VOLT",
		Emoji = "⚙️",
		Label = "MEDIUM",
		Color = "#b87333",
		Description = "Clockwork duelist. Fast and aggressive.",
		Search = "Greedy",
		Noise = 0.6,
		UseUltimates = true,
		ThinkTime = { 0.7, 1.3 },
		MysteryBoxes = false,
		Rewards = { WinCoins = 20, LossCoins = 5, WinXP = 25, LossXP = 8 },
	},
	Hard = {
		Id = "Hard",
		Name = "BLAZE",
		Emoji = "🔥",
		Label = "HARD",
		Color = "#a3303d",
		Description = "The Dark Knight. Thinks ahead, punishes every mistake.",
		Search = "Minimax",
		Depth = 2,
		AbilityPlies = 1,
		AbilityTargetsPerAbility = 3,
		Noise = 0.15,
		UseUltimates = true,
		TimeBudget = 2.5,
		NodeLimit = 40000,
		ThinkTime = { 0.5, 0.9 },
		MysteryBoxes = false,
		Rewards = { WinCoins = 35, LossCoins = 8, WinXP = 40, LossXP = 12 },
	},
	Expert = {
		Id = "Expert",
		Name = "OMEGA",
		Emoji = "👑",
		Label = "EXPERT",
		Color = "#ece4d0",
		Description = "The Grandmaster. The final boss — beat BLAZE to unlock.",
		Search = "Deepening",
		MaxDepth = 4,
		AbilityPlies = 2,
		AbilityTargetsPerAbility = 4,
		Noise = 0.02,
		UseUltimates = true,
		TimeBudget = 1.6,
		NodeLimit = 90000,
		ThinkTime = { 0.3, 0.6 },
		RequiresUnlock = true,
		MysteryBoxes = false,
		Rewards = { WinCoins = 60, LossCoins = 10, WinXP = 60, LossXP = 15 },
	},
	-- 💡 მინიშნებისთვის (დამალული დონე, მენიუში არ ჩანს): ყველაზე ძლიერი ძებნა, შემთხვევითობის გარეშე
	Hint = {
		Id = "Hint",
		Name = "HINT",
		Emoji = "💡",
		Label = "HINT",
		Color = "#ece4d0",
		Description = "",
		Search = "Deepening",
		MaxDepth = 4,
		AbilityPlies = 0,
		AbilityTargetsPerAbility = 1,
		Noise = 0,
		UseUltimates = false,
		TimeBudget = 1.5,
		NodeLimit = 80000,
		ThinkTime = { 0, 0 },
		Hidden = true,
		Rewards = { WinCoins = 0, LossCoins = 0, WinXP = 0, LossXP = 0 },
	},
}

-- შეფასების ფუნქციის წონები (AI)
BotConfig.Eval = {
	Shield = 1.6,
	Energy = 0.22,
	CrownTile = 0.45,
	ManAdvance = 0.14,
	NearCrown = 0.9,
	PawnAdvance = 0.12,
	KingThreat = 2.2,
	KingThreatLowHP = 7,
	TwoDames = 2.5,
	CollapseDanger = 0.6,
	KingCollapseDanger = 60,
	Breakthrough = 9, -- გარღვეული შაში (შაშისთვის)
	CaptureGoal = 1.2, -- აყვანილი შაში მიზნისკენ (ჭადრაკისთვის)
	OpenLane = 0.35, -- შაში, რომლის წინ გზა თავისუფალია
	Win = 100000,
}

-- დღიური ფერმინგის დაცვა (ეტაპი 4 იყენებს)
BotConfig.DailyFullRewardWins = 25

return BotConfig
