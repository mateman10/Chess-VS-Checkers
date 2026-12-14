--[[
	Chess VS Checkers! — ავტომატური ინსტალაცია (ALL)
	როგორ გამოვიყენო:
	  1. Roblox Studio → გახსენი შენი თამაში
	  2. View → ჩართე "Command Bar" და "Output"
	  3. ეს მთლიანი ფაილი: Ctrl+A → Ctrl+C → Command Bar-ში Ctrl+V → Enter
	  4. Output-ში დაიწერება "✅ ... installed" → File → Publish to Roblox
	არსებულ სკრიპტებს ანახლებს, ახლებს ქმნის. შენს სხვა ნივთებს არ ეხება.
]]
if game:GetService("RunService"):IsRunning() then
	error("❌ The game is running! Press STOP (■) first, then paste this again. Changes made during Play are lost.")
end
local CHS = game:GetService("ChangeHistoryService")
CHS:SetWaypoint("CvC install start")
local count = 0
local function node(root, path)
	local current = root
	for _, name in ipairs(path) do
		local child = current:FindFirstChild(name)
		if not child then
			child = Instance.new("Folder")
			child.Name = name
			child.Parent = current
		end
		current = child
	end
	return current
end
local function put(root, path, name, className, source)
	local parent = node(root, path)
	local s = parent:FindFirstChild(name)
	if s and s.ClassName ~= className then
		s:Destroy()
		s = nil
	end
	if not s then
		s = Instance.new(className)
		s.Name = name
		s.Parent = parent
	end
	s.Source = source
	count += 1
end
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "AbilityConfig", "ModuleScript", [=[
--[[
	AbilityConfig — Chess VS Checkers!
	Type: "Quick" = სვლამდე, სვლას არ ცვლის | "Action" = სვლის ნაცვლად
	Ultimate = true → 8 ⚡, მატჩში მაქს. BalanceConfig.UltimateMaxUses-ჯერ, სვლაში 1-ჯერ
]]

local AbilityConfig = {}

AbilityConfig.Abilities = {
	-------------------------------------------------- 👑 ROYAL COURT
	RoyalGuard = {
		Side = "Chess", Cost = 4, Type = "Quick", Ultimate = false, Icon = "🛡️",
		Name = "Royal Guard",
		Description = "Give one of your pieces a shield (max 2 HP). 3 uses per match.",
		MaxUses = 3,
		Unlock = nil,
	},
	CastleSwap = {
		Side = "Chess", Cost = 3, Type = "Action", Ultimate = false, Icon = "💣",
		Name = "Cannon Shot",
		Description = "Capture any checker — and the checkers right beside it.",
		Range = 2,
		Unlock = nil,
	},
	Reinforcements = {
		Side = "Chess", Cost = 4, Type = "Action", Ultimate = false, Icon = "♟️",
		Name = "Reinforcements",
		Description = "3 new Pawns join your army.",
		MaxUses = 3,
		Unlock = nil,
	},
	GrandTactic = {
		Side = "Chess", Cost = 0, Type = "Quick", Ultimate = true, Icon = "⭐",
		Name = "Triple Strike",
		Description = "Make 3 moves this turn with different pieces.",
		Unlock = nil,
	},
	BishopBlink = {
		Side = "Chess", Cost = 3, Type = "Action", Ultimate = false, Icon = "🔮",
		Name = "Bishop Blink",
		Description = "A Bishop teleports to an empty square of the same color within 3 squares.",
		Range = 3,
		Unlock = { Level = 5, Coins = 500 },
	},
	RoyalFreeze = {
		Side = "Chess", Cost = 4, Type = "Quick", Ultimate = false, Icon = "❄️",
		Name = "Ice Wall",
		Description = "Freeze a checker and all checkers around it for 2 turns.",
		Unlock = { Level = 10, Coins = 750 },
	},
	QueensStorm = {
		Side = "Chess", Cost = 8, Type = "Action", Ultimate = true, Icon = "🌪️",
		Name = "Queen's Storm",
		Description = "Move your Queen. Every capture lets her move again (up to 3).",
		Unlock = { Level = 15, Coins = 1500 },
	},

	-------------------------------------------------- 🔴 CHECKER SWARM
	Dash = {
		Side = "Checkers", Cost = 2, Type = "Action", Ultimate = false, Icon = "⚡",
		Name = "Charge",
		Description = "A checker charges up to 3 squares diagonally forward.",
		Unlock = nil,
	},
	StackUp = {
		Side = "Checkers", Cost = 3, Type = "Action", Ultimate = false, Icon = "🏰",
		Name = "Stack Up",
		Description = "Stack a checker on a neighbouring checker to build a Tower (2 HP).",
		Unlock = nil,
	},
	BounceBack = {
		Side = "Checkers", Cost = 4, Type = "Action", Ultimate = false, Icon = "♻️",
		Name = "Respawn x3",
		Description = "Up to 3 captured checkers return on your back row.",
		MaxUses = 3,
		Unlock = nil,
	},
	KingMe = {
		Side = "Checkers", Cost = 0, Type = "Quick", Ultimate = true, Icon = "👑",
		Name = "Double Crown",
		Description = "Crown a checker — and your most advanced checker too.",
		Unlock = nil,
	},
	SwapHop = {
		Side = "Checkers", Cost = 3, Type = "Action", Ultimate = false, Icon = "💣",
		Name = "Swarm Bomb",
		Description = "A checker explodes and captures every chess piece next to it (not the King).",
		Range = 3,
		Unlock = { Level = 5, Coins = 500 },
	},
	StickyGoo = {
		Side = "Checkers", Cost = 4, Type = "Quick", Ultimate = false, Icon = "🕸️",
		Name = "Tar Trap",
		Description = "Trap an empty square for 3 rounds. Chess pieces that enter get stuck.",
		Unlock = { Level = 10, Coins = 750 },
	},
	RainbowRush = {
		Side = "Checkers", Cost = 8, Type = "Action", Ultimate = true, Icon = "⏩",
		Name = "Swarm Surge",
		Description = "All your checkers step 1 square forward at once.",
		Unlock = { Level = 15, Coins = 1500 },
	},
}

-- 🎲 სპეციალური ტაქტიკები: თითო მხარეს 5 — მატჩის დასაწყისში შემთხვევით 1 ამოგივა (მატჩში 1-ჯერ)
AbilityConfig.SpecialPool = {
	Chess = { "GrandTactic", "CastleSwap", "Reinforcements", "RoyalFreeze", "QueensStorm" },
	Checkers = { "KingMe", "Dash", "BounceBack", "SwapHop", "RainbowRush" },
}

AbilityConfig.DefaultLoadout = {
	Chess = { "GrandTactic" },
	Checkers = { "KingMe" },
}

-- სლოტები: 1-3 ჩვეულებრივი, 4 = Ultimate
AbilityConfig.SlotCount = 1 -- 🎯 მარტივი წესები: თითო გუნდს 1 სპეციალური სვლა

-- ამოწმებს არის თუ არა Loadout სწორი (სერვერი იყენებს)
function AbilityConfig.IsValidLoadout(side, loadout)
	if type(loadout) ~= "table" or #loadout ~= AbilityConfig.SlotCount then
		return false
	end
	local seen = {}
	for slot, id in ipairs(loadout) do
		local def = AbilityConfig.Abilities[id]
		if not def or def.Side ~= side or seen[id] then
			return false
		end
		if (slot == AbilityConfig.SlotCount) ~= def.Ultimate then
			return false
		end
		seen[id] = true
	end
	return true
end

return AbilityConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "BalanceConfig", "ModuleScript", [=[
--[[
	BalanceConfig — Chess VS Checkers!
	ბალანსის ყველა რიცხვი ერთ ადგილას. შეცვალე რიცხვი → თამაში შეიცვლება (კოდის შეცვლა არ გჭირდება).
]]

local BalanceConfig = {
	BoardSize = 8,

	-- ვინ იწყებს ("Checkers" ან "Chess")
	FirstTurnSide = "Checkers",

	-- ⚡ ენერგია
	StartEnergy = { Chess = 2, Checkers = 2 },
	EnergyPerTurn = 1,
	MaxEnergy = 10,
	EnergyPerBonk = 1,
	EnergyPerExtraHop = 1, -- ჯაჭვში ყოველი მე-2, მე-3... გადახტომისთვის
	CrownTileEnergy = 1,
	CrystalEnergy = 2,
	CrystalRespawnRounds = 6,
	MysteryRespawnRounds = 5,
	MysteryEnergy = 3,

	-- ❤️ HP / ფარები
	MaxHP = 1, -- 🎯 მარტივი წესები: ფარები აღარ არის, ყველა ფიგურა 1 დარტყმით ვარდება
	StartHP = {
		King = 1,
		Queen = 1,
		Rook = 1,
		Bishop = 1,
		Knight = 1,
		Pawn = 1,
		Man = 1,
		Dame = 1,
	},
	PromotedHP = 1,
	PromotionChoices = { "Queen", "Rook", "Bishop", "Knight" },

	-- 🏆 მოგება — „გარღვევა“ (Breakthrough)
	-- ⚫ შაში იგებს: BreakthroughGoal ქვა მიაღწევს ჭადრაკის ბოლო რიგს (ქვა „გადის“ დაფიდან) ან მეფის აყვანით
	-- ♔ ჭადრაკი იგებს: ყველა შაშის აყვანით (ან შაშს სვლა აღარ აქვს)
	BreakthroughEnabled = true,
	BreakthroughGoal = 1, -- v3.2: ალყის გარეშე — პირველი გარღვევა იგებს (ბოტები: Medium 6:6, Hard 7:5)
	ChessCaptureGoal = 0, -- 0 = ჭადრაკმა ყველა შაში უნდა აიყვანოს
	TripleCrownCount = 99, -- გამორთულია (მარტივი წესები)
	TripleCrownMode = "OnBoard", -- "OnBoard" = ერთდროულად დაფაზე | "Total" = მატჩში სულ

	-- 🔴 შაშის ქვას შეუძლია უკან დახევა (1 უჯრა დიაგონალზე)
	ManCanRetreat = true, -- შაშს უკანაც შეუძლია 1 უჯრით (ჩაკეტვის წინააღმდეგ)

	-- 🏰 ჭადრაკის როქი (მეფე + ეტლი, ორივე ჯერ განძრეველი)
	CastlingEnabled = true,

	-- 🥪 SQUISH: ჭადრაკის ფიგურა ორ შაშს შორის → იღებს 1 დარტყმას
	SqueezeEnabled = false, -- ალყა (ორ შაშს შორის) გამორთულია
	SqueezeDirections = "All8", -- "All8" | "Ortho" | "Diag"

	-- 🐝 Swarm Strike: ჭადრაკი ართმევს შაშის ქვას, რომელსაც მეზობლად მეგობარი ჰყავს → თავდამსხმელი იღებს 1 დარტყმას
	SwarmStrikeEnabled = false, -- გამორთულია: ჭადრაკს პასიურს ხდიდა (ტესტებით)

	-- 🔴 Swarm Rush: რამდენ ქვას ამოძრავებს შაში ერთ სვლაში (1 ან 2)
	CheckersMovesPerTurn = 2, -- 🐝 შაში ყოველ სვლაზე 2 ქვას ამოძრავებს (მე-2 მხოლოდ ნაბიჯი)
	SwarmSecondMove = "Any", -- ორივე სვლით შეიძლება აყვანაც -- "Any" = ნებისმიერი სვლა | "StepOnly" = მხოლოდ ჩვეულებრივი ნაბიჯი (BONK-ის გარეშე)

	-- ⭐ Ultimate
	UltimateMaxUses = 1,
	-- 🎲 სპეციალური ტაქტიკა: უფასოა (ენერგიის გარეშე) და მატჩში მხოლოდ 1-ჯერ
	SpecialOncePerMatch = true,
	-- 💪 ძლიერი სპეციალური ტაქტიკები (v3.1)
	PowerSpecials = true,
	-- ❄️ გაყინული ფიგურების გამო „ჩაკეტვა“ = სვლის გამოტოვება (არა წაგება)
	FrozenLockdownPass = true,
	IceWallTurns = 1,
	-- 🤖 ბოტი სპეციალურ ტაქტიკას იყენებს მხოლოდ ამ რაუნდიდან (ადამიანი — როცა უნდა)
	BotSpecialFromRound = 3, -- ⭐ თითო გუნდს 1 სპეციალური სვლა მთელ მატჩში

	-- 💥 Board Collapse
	CollapseEnabled = false,

	-- ✨ მაგიური უჯრები (პორტალი, ყინული, კრისტალი...) — გამორთულია
	MagicTilesEnabled = false,
	CollapseWarningRounds = 2,
	Collapse1Round = 26,
	Collapse2Round = 34,
	FinalRound = 9999, -- 🚫 რაუნდების ლიმიტი აღარ არის (მატჩს საათი ასრულებს)
	FinalWhistleMode = "Count", -- "Count" = მეტი ფიგურა იგებს | "Percent" = ვინც ნაკლები % დაკარგა

	-- 🕸️ Tar Trap (Sticky Goo)
	GooRounds = 3,

	-- ⏱️ ტაიმერი (წამი). 0 = ტაიმერის გარეშე
	TurnTime = {
		Quick = 30,
		Table = 30,
		Party = 30,
		Bot = 45,
		BotEasy = 0,
	},
	MaxConsecutiveTimeouts = 3,

	-- ⏱️ საჭადრაკო საათი: თითოეულ მხარეს მთელ მატჩზე აქვს ეს დრო (წამი). დრო ამოიწურა → წააგე!
	MatchClock = {
		Quick = 180,
		Table = 180,
		Party = 180,
		Bot = 180,
		BotEasy = 180,
	},
	-- ➕ ყოველი სვლის შემდეგ საათს ემატება (წამი). შაში 2 ქვას ამოძრავებს → +2 ორივე სვლაზე
	ClockIncrement = 2,
	-- 🎬 ანიმაციის დრო არ უნდა „იჭამოს“ საათმა: ყოველ სვლაზე ეს წამები ბრუნდება
	ClockAnimationGrace = 1,
	-- ⚫ შაშს მეტი დრო აქვს (2 სვლა ყოველ ჯერზე): დამატებითი წამები მატჩის დასაწყისში
	ClockSideBonus = { Chess = 0, Checkers = 60 },

	-- ⚗️ Boosters (მხოლოდ Bot და Party)
	EnergyDrinkAmount = 2,
}

return BalanceConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "BotConfig", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "CodesConfig", "ModuleScript", [=[
--[[
	CodesConfig — Chess VS Checkers!
	🎟️ პრომო კოდები. ახალი კოდის დამატება: ჩაწერე ახალი ხაზი ამავე ფორმატით.
	  Coins / Gems — ჯილდო
	  Expires      — (არასავალდებულო) ბოლო თარიღი "YYYY-MM-DD" ფორმატით
	დიდი / პატარა ასოები არ აქვს მნიშვნელობა. თითოეული მოთამაშე კოდს მხოლოდ ერთხელ იყენებს.

	💡 რჩევა: ახალი კოდი ყოველ განახლებაზე ან ყოველ 1,000 Like-ზე — ეს ძალიან ზრდის თამაშის პოპულარობას!
]]

local CodesConfig = {
	RELEASE = { Coins = 250 },
	CHECKMATE = { Coins = 150 },
	KINGME = { Gems = 5 },
	CRUSH = { Coins = 100 },
}

return CodesConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "EconomyConfig", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "GameConfig", "ModuleScript", [=[
--[[
	GameConfig — Chess VS Checkers!
	ზოგადი პარამეტრები.
]]

local GameConfig = {
	GameName = "Chess VS Checkers!",
	Version = "3.2.0", -- ✅ ეკრანის კუთხეში ჩანს: ასე შეამოწმებ, რომ ახალი ვერსია ჩაიწერა
	Stage = 4,

	-- ⚗️ ტესტირებისთვის: true → მატჩში ჩანს ღილაკი "🤖 Auto Move" (სერვერი შენს ნაცვლად აკეთებს სვლას).
	-- ნამდვილ თამაშში დატოვე false (სხვა მოთამაშეებთან სამართლიანობისთვის).
	DebugAutoMove = false,

	-- Studio-ში გაშვებისას: ბოტი ბოტის წინააღმდეგ ერთ თამაშს თამაშობს და შედეგს Output-ში წერს
	DebugSelfTestInStudio = false,

	-- ⚗️ Studio-ში ტესტისთვის: true → ყველა Game Pass „გაქვს“ (მხოლოდ Studio-ში! ნამდვილ სერვერზე არ მოქმედებს)
	StudioGrantAllPasses = false,

	-- 👥 შენი Roblox Group-ის ID (0 = გამორთულია). Group-ში გაწევრიანებისთვის: 300 💰 + ტიტული „Fan“
	GroupId = 0,

	-- 🛠️ ადმინები: თამაშის შემქმნელი (ან ჯგუფის მფლობელი) ავტომატურად ადმინია და ყველა Game Pass აქვს.
	-- სხვა ადმინების დამატება: მათი UserId-ები, მაგ. { 12345678, 87654321 }
	AdminUserIds = {},

	-- 💾 DataStore-ის სახელი (არ შეცვალო თამაშის გაშვების შემდეგ — მონაცემები დაიკარგება!)
	DataStoreName = "CvC_PlayerData_v1",

	-- 🎉 Party Mode: ჰოსტს შეუძლია აირჩიოს
	Party = {
		TurnTimes = { 15, 30, 60 },
		StartEnergies = { 2, 3, 4, 5 },
		MaxOpenParties = 12,
	},

	Lobby = {
		Radius = 118, -- კუნძულის რადიუსი
		FloorTile = 10, -- იატაკის უჯრის ზომა
		TableCount = 8,
		TableRadius = 60,
		SpawnPosition = Vector3.new(0, 1, 38),
		PortalPosition = Vector3.new(0, 0, -96),
		BotArenaZ = 94,
		ShopPosition = Vector3.new(96, 0, 0),
		LeaderboardPosition = Vector3.new(-96, 0, 0),
		VIPPadPosition = Vector3.new(30, 0, -84),
		VIPLoungePosition = Vector3.new(0, 26, -210),
		KillY = -60,
	},

	Arena = {
		Origin = Vector3.new(-1600, 0, 1500),
		Spacing = 200,
		PerRow = 8,
		Max = 24,
	},

	Board = {
		TileSize = 2, -- სტადი
		TopY = 3.2, -- მაგიდის ზედაპირის სიმაღლე
	},

	Queue = {
		OfferBotAfter = 20, -- წამი
		TickRate = 1,
		OfferBotLevel = "Medium",
	},

	Match = {
		IntroSeconds = 8, -- VS ეკრანი + მთავარი წესები (საკმარისი დრო წასაკითხად)
		ResultsSeconds = 10,
		TableCountdown = 3,
		MinTimeAfterContinue = 10, -- ჯაჭვის / Quick უნარის შემდეგ მინიმალური დრო
	},

	-- უფასო ემოციები (ეტაპი 4-ში მაღაზიიდან დაემატება სხვებიც)
	FreeEmotes = { "GG", "ThumbsUp" },

	Sides = {
		Chess = { Name = "Royal Court", Short = "Chess", Emoji = "", Color = "#e6e6e2" },
		Checkers = { Name = "Checker Swarm", Short = "Checkers", Emoji = "", Color = "#3a3a3e" },
	},

	WinReasonText = {
		CleanSweep = "All checkers were captured!",
		Breakthrough = "A checker broke through!",
		CaptureGoal = "18 checkers captured!",
		ToppleKing = "The King was captured!",
		TripleCrown = "Three Kings on the board!",
		Lockdown = "No moves left!",
		FinalWhistle = "Round 40 — more pieces left wins!",
		DoubleKnockout = "Double knockout!",
		Resign = "Opponent resigned.",
		Left = "Opponent left the game.",
		Timeout = "Opponent ran out of time ⏰",
	},
	-- 😔 იგივე მიზეზი წაგებულის თვალით
	LossReasonText = {
		Resign = "You resigned.",
		Left = "You left the game.",
		Timeout = "You ran out of time ⏰",
	},
}

return GameConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "GamePassConfig", "ModuleScript", [=[
--[[
	GamePassConfig — Chess VS Checkers!
	⚠️ აქ ჩასვი შენი Game Pass-ების ID-ები (0-ის ნაცვლად).
	ID-ს იპოვი: create.roblox.com → Creations → თამაში → Monetization → Passes → ⋯ → Copy Asset ID
]]

local GamePassConfig = {
	VIP         = { Id = 2093401064, Name = "VIP Club",         Price = 49 },
	DoubleCoins = { Id = 2096235109, Name = "Double Coins",     Price = 39 },
	EmoteParty  = { Id = 2093551117, Name = "Emote Party",      Price = 19 },
	RoyalSkins  = { Id = 2092591146, Name = "Royal Skins Pack", Price = 29 },
	PartyHost   = { Id = 2092987101, Name = "Party Host",       Price = 25 },
}

return GamePassConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "PieceConfig", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "ProgressionConfig", "ModuleScript", [=[
--[[
	ProgressionConfig — Chess VS Checkers!
	🎯 რა მიზანი აქვს მოთამაშეს:
	  🎟️ Season Pass — 30 დონე, ყოველ მატჩზე Season XP, ყოველ დონეზე ჯილდო (უფასო)
	  🏅 Achievements — მიღწევები სტატისტიკის მიხედვით, ჯილდოთი
	  🏆 Ranked — თასები (Quick Match + ძლიერ ბოტებთან მოგება) → რანგები
]]

local ProgressionConfig = {}

---------------------------------------------------------------------------
-- 🎟️ SEASON PASS
---------------------------------------------------------------------------
ProgressionConfig.Season = {
	Id = 1,
	Name = "Season 1 — Opening Move",
	Tiers = 30,
	XPPerTier = 250,
	-- Season XP მატჩის შედეგის მიხედვით
	XP = { Win = 100, Loss = 40, Draw = 60 },
	BotXPMultiplier = { Easy = 0.6, Medium = 0.8, Hard = 1, Expert = 1.2 },
}

-- ჯილდო თითოეულ დონეზე: { Coins?, Gems?, Hint?, Undo?, Item = { Category, Id, Name }? }
local R = {}
for tier = 1, 30 do
	if tier % 10 == 0 then
		R[tier] = { Gems = 25 }
	elseif tier % 5 == 0 then
		R[tier] = { Gems = 10 }
	elseif tier % 3 == 0 then
		R[tier] = { Hint = 2, Undo = 1 }
	else
		R[tier] = { Coins = 100 + tier * 10 }
	end
end
R[4] = { Item = { Category = "Emotes", Id = "Wow", Name = "Wow! emote" } }
R[8] = { Item = { Category = "Emotes", Id = "Cool", Name = "Cool emote" } }
R[10] = { Gems = 25, Item = { Category = "Titles", Id = "Breaker", Name = "Breaker title" } }
R[12] = { Item = { Category = "CheckerSkins", Id = "DonutSquad", Name = "Bronze Legion checkers" } }
R[15] = { Gems = 15, Item = { Category = "Boards", Id = "CandyLand", Name = "Midnight Slate board" } }
R[18] = { Item = { Category = "ChessSkins", Id = "CandyPop", Name = "Obsidian chess set" } }
R[20] = { Gems = 25, Item = { Category = "Titles", Id = "Strategist", Name = "Strategist title" } }
R[24] = { Item = { Category = "Dances", Id = "Bounce", Name = "Salute victory dance" } }
R[27] = { Item = { Category = "ChessSkins", Id = "RoboRoyals", Name = "Iron Guard chess set" } }
R[30] = { Gems = 50, Item = { Category = "Titles", Id = "Season1", Name = "Season 1 Champion title" } }
ProgressionConfig.SeasonRewards = R

function ProgressionConfig.RewardText(r): string
	local parts = {}
	if r.Item then
		table.insert(parts, "🎁 " .. r.Item.Name)
	end
	if r.Coins then
		table.insert(parts, "💰 " .. r.Coins)
	end
	if r.Gems then
		table.insert(parts, "💎 " .. r.Gems)
	end
	if r.Hint then
		table.insert(parts, "💡 x" .. r.Hint)
	end
	if r.Undo then
		table.insert(parts, "↩️ x" .. r.Undo)
	end
	return table.concat(parts, "  ")
end

---------------------------------------------------------------------------
-- 🏅 ACHIEVEMENTS (Stat = მონაცემი სტატისტიკიდან, Goal = რამდენი)
---------------------------------------------------------------------------
ProgressionConfig.Achievements = {
	{ Id = "FirstMatch", Icon = "♟️", Name = "First Move", Text = "Play your first match", Stat = "MatchesPlayed", Goal = 1, Coins = 50 },
	{ Id = "Play10", Icon = "🎲", Name = "Regular", Text = "Play 10 matches", Stat = "MatchesPlayed", Goal = 10, Coins = 150 },
	{ Id = "Play50", Icon = "🎯", Name = "Dedicated", Text = "Play 50 matches", Stat = "MatchesPlayed", Goal = 50, Gems = 15 },
	{ Id = "Play200", Icon = "🏛️", Name = "Veteran", Text = "Play 200 matches", Stat = "MatchesPlayed", Goal = 200, Gems = 40 },
	{ Id = "Win1", Icon = "🏆", Name = "First Victory", Text = "Win a match", Stat = "Wins", Goal = 1, Coins = 100 },
	{ Id = "Win10", Icon = "🥇", Name = "Winner", Text = "Win 10 matches", Stat = "Wins", Goal = 10, Coins = 300 },
	{ Id = "Win50", Icon = "👑", Name = "Champion", Text = "Win 50 matches", Stat = "Wins", Goal = 50, Gems = 30 },
	{ Id = "Win100", Icon = "💎", Name = "Legend", Text = "Win 100 matches", Stat = "Wins", Goal = 100, Gems = 60 },
	{ Id = "ChessWin5", Icon = "♟️", Name = "Royal Court", Text = "Win 5 times as Chess", Stat = "ChessWins", Goal = 5, Coins = 200 },
	{ Id = "ChessWin25", Icon = "🏰", Name = "Royal Strategist", Text = "Win 25 times as Chess", Stat = "ChessWins", Goal = 25, Gems = 20 },
	{ Id = "CheckersWin5", Icon = "🔘", Name = "The Swarm", Text = "Win 5 times as Checkers", Stat = "CheckersWins", Goal = 5, Coins = 200 },
	{ Id = "CheckersWin25", Icon = "🐝", Name = "Swarm Queen", Text = "Win 25 times as Checkers", Stat = "CheckersWins", Goal = 25, Gems = 20 },
	{ Id = "Break1", Icon = "🚀", Name = "Breakthrough!", Text = "Get a checker to the last row", Stat = "Breakthroughs", Goal = 1, Coins = 100 },
	{ Id = "Break25", Icon = "🛫", Name = "Escape Artist", Text = "Break through 25 times", Stat = "Breakthroughs", Goal = 25, Gems = 20 },
	{ Id = "Capture50", Icon = "⚔️", Name = "Hunter", Text = "Capture 50 pieces", Stat = "Bonks", Goal = 50, Coins = 250 },
	{ Id = "Capture500", Icon = "🗡️", Name = "Conqueror", Text = "Capture 500 pieces", Stat = "Bonks", Goal = 500, Gems = 40 },
	{ Id = "Combo3", Icon = "🔥", Name = "Hat Trick", Text = "Make a 3-jump combo", Stat = "BestCombo", Goal = 3, Coins = 150 },
	{ Id = "Combo4", Icon = "💥", Name = "Mega Combo", Text = "Make a 4-jump combo", Stat = "BestCombo", Goal = 4, Gems = 15 },
	{ Id = "Streak3", Icon = "📈", Name = "On Fire", Text = "Win 3 matches in a row", Stat = "BestWinStreak", Goal = 3, Coins = 200 },
	{ Id = "Streak7", Icon = "⚡", Name = "Unstoppable", Text = "Win 7 matches in a row", Stat = "BestWinStreak", Goal = 7, Gems = 25 },
	{ Id = "Special10", Icon = "⭐", Name = "Tactician", Text = "Use 10 special tactics", Stat = "AbilitiesUsed", Goal = 10, Coins = 150 },
	{ Id = "Promote5", Icon = "🌟", Name = "Promotion", Text = "Promote 5 pawns", Stat = "Promotions", Goal = 5, Coins = 150 },
	{ Id = "BeatNova", Icon = "🤖", Name = "Warm-Up", Text = "Beat NOVA", Stat = "Bot:Easy", Goal = 1, Coins = 50 },
	{ Id = "BeatVolt", Icon = "⚙️", Name = "Gear Breaker", Text = "Beat VOLT", Stat = "Bot:Medium", Goal = 1, Coins = 150 },
	{ Id = "BeatBlaze", Icon = "🔥", Name = "Knight Slayer", Text = "Beat BLAZE", Stat = "Bot:Hard", Goal = 1, Gems = 10 },
	{ Id = "BeatOmega", Icon = "👑", Name = "Grandmaster Down", Text = "Beat OMEGA", Stat = "Bot:Expert", Goal = 1, Gems = 30 },
	{ Id = "OmegaX10", Icon = "🧠", Name = "Machine Master", Text = "Beat OMEGA 10 times", Stat = "Bot:Expert", Goal = 10, Gems = 60 },
	{ Id = "Level10", Icon = "📗", Name = "Rising Star", Text = "Reach level 10", Stat = "Level", Goal = 10, Coins = 300 },
	{ Id = "Level25", Icon = "📘", Name = "Seasoned", Text = "Reach level 25", Stat = "Level", Goal = 25, Gems = 30 },
	{ Id = "Silver", Icon = "🥈", Name = "Silver League", Text = "Reach Silver rank", Stat = "Trophies", Goal = 200, Coins = 300 },
	{ Id = "Gold", Icon = "🥇", Name = "Gold League", Text = "Reach Gold rank", Stat = "Trophies", Goal = 500, Gems = 25 },
	{ Id = "Pass10", Icon = "🎟️", Name = "Season Climber", Text = "Reach Season Pass tier 10", Stat = "SeasonTier", Goal = 10, Gems = 15 },
	{ Id = "Pass30", Icon = "🏁", Name = "Season Complete", Text = "Finish the Season Pass", Stat = "SeasonTier", Goal = 30, Gems = 50 },
}

---------------------------------------------------------------------------
-- 🏆 RANKED: თასები ბოტებთან მოგებისთვისაც (Quick Match-ის თასები — EconomyConfig.Trophies)
---------------------------------------------------------------------------
ProgressionConfig.BotTrophies = { Easy = 0, Medium = 5, Hard = 10, Expert = 15 }

return ProgressionConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "QuestConfig", "ModuleScript", [=[
--[[
	QuestConfig — Chess VS Checkers!
	ყოველდღიური (3 შემთხვევითი) და ყოველკვირეული დავალებები.
	Type:
	  Play        — ითამაშე N მატჩი
	  Win         — მოიგე N მატჩი
	  WinSide     — მოიგე N მატჩი კონკრეტული მხარით (Side)
	  BeatBot     — მოიგე ბოტი (Level)
	  Combo       — გააკეთე Value+ გადახტომიანი ჯაჭვი (N-ჯერ)
	  Bonks / Cracks / Promotions / Crowns / Abilities — ჯამური რაოდენობა
]]

local QuestConfig = {}

QuestConfig.DailyCount = 3

QuestConfig.Daily = {
	{ Id = "Win2", Text = "Win 2 matches", Type = "Win", Goal = 2, Coins = 60 },
	{ Id = "Play3", Text = "Play 3 matches", Type = "Play", Goal = 3, Coins = 40 },
	{ Id = "WinChess", Text = "Win a match as 👑 Chess", Type = "WinSide", Side = "Chess", Goal = 1, Coins = 50 },
	{ Id = "WinCheckers", Text = "Win a match as Checkers", Type = "WinSide", Side = "Checkers", Goal = 1, Coins = 50 },
	{ Id = "TripleHop", Text = "Make a x3 COMBO (3 jumps in a row)", Type = "Combo", Value = 3, Goal = 1, Coins = 50 },
	{ Id = "Bonk10", Text = "BONK 10 pieces", Type = "Bonks", Goal = 10, Coins = 50 },
	{ Id = "Crack5", Text = "Crack 5 shields", Type = "Cracks", Goal = 5, Coins = 50 },
	{ Id = "Promote1", Text = "Promote a pawn", Type = "Promotions", Goal = 1, Coins = 40 },
	{ Id = "Crown3", Text = "Crown 3 Dames", Type = "Crowns", Goal = 3, Coins = 50 },
	{ Id = "Abilities5", Text = "Use 5 abilities", Type = "Abilities", Goal = 5, Coins = 40 },
	{ Id = "BeatFoxy", Text = "Beat ⚡ VOLT (Medium AI)", Type = "BeatBot", Level = "Medium", Goal = 1, Coins = 40 },
	{ Id = "BeatOwl", Text = "Beat 🔥 BLAZE (Hard AI)", Type = "BeatBot", Level = "Hard", Goal = 1, Coins = 80 },
}

QuestConfig.Weekly = { Id = "Weekly15", Text = "Win 15 matches this week", Type = "Win", Goal = 15, Gems = 15 }

function QuestConfig.Get(id: string)
	if QuestConfig.Weekly.Id == id then
		return QuestConfig.Weekly
	end
	for _, q in QuestConfig.Daily do
		if q.Id == id then
			return q
		end
	end
	return nil
end

-- რამდენით იზრდება დავალება ამ მატჩის შემდეგ
-- m = { Result = "Win"|"Loss"|"Draw", Side, Mode, BotLevel, Stats = {...} }
function QuestConfig.Progress(q, m): number
	local s = m.Stats or {}
	local t = q.Type
	if t == "Play" then
		return 1
	elseif t == "Win" then
		return if m.Result == "Win" then 1 else 0
	elseif t == "WinSide" then
		return if m.Result == "Win" and m.Side == q.Side then 1 else 0
	elseif t == "BeatBot" then
		return if m.Result == "Win" and m.Mode == "Bot" and m.BotLevel == q.Level then 1 else 0
	elseif t == "Combo" then
		return if (s.BestCombo or 0) >= (q.Value or 3) then 1 else 0
	elseif t == "Bonks" then
		return s.Bonks or 0
	elseif t == "Cracks" then
		return s.Cracks or 0
	elseif t == "Promotions" then
		return s.Promotions or 0
	elseif t == "Crowns" then
		return s.Crowns or 0
	elseif t == "Abilities" then
		return s.Abilities or 0
	end
	return 0
end

return QuestConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "ShopCatalog", "ModuleScript", [=[
--[[
	ShopCatalog — Chess VS Checkers!
	მაღაზიის ყველა ნივთი: ფასი (💰 Coins ან 💎 Gems), იშვიათობა, რომელი Game Pass აძლევს.
	Pass = "RoyalSkins" → ნივთი მხოლოდ Game Pass-ით მიიღება.
	Unlock = { Type = "...", Value = n } → მიიღწევა თამაშით (მიღწევა / თასები / ჯგუფი).
	ShopCatalog.OwnedFor(...) ითვლის რა აქვს მოთამაშეს (სერვერი და კლიენტი ერთნაირად).
]]

local Shared = script.Parent.Parent
local AbilityConfig = require(Shared.Config.AbilityConfig)

local ShopCatalog = {}

ShopCatalog.Rarities = {
	Common = { Color = "#8e8e92", Order = 1 },
	Rare = { Color = "#b4b4b8", Order = 2 },
	Epic = { Color = "#d6d6da", Order = 3 },
	Legendary = { Color = "#ffffff", Order = 4 },
}

ShopCatalog.Categories = {
	{ Id = "ChessSkins", Name = "Chess Skins", Icon = "👑", Equip = "ChessSkin" },
	{ Id = "CheckerSkins", Name = "Checker Skins", Icon = "", Equip = "CheckerSkin" },
	{ Id = "Boards", Name = "Boards", Icon = "🟫", Equip = "Board" },
	{ Id = "BonkEffects", Name = "Bonk Effects", Icon = "💥", Equip = "BonkEffect" },
	{ Id = "Dances", Name = "Victory Dances", Icon = "💃", Equip = "Dance" },
	{ Id = "Emotes", Name = "Emotes", Icon = "😀", Equip = nil },
	{ Id = "Titles", Name = "Titles", Icon = "🏷️", Equip = "Title" },
	{ Id = "Boosters", Name = "Boosters", Icon = "⚗️", Equip = nil, Consumable = true },
}

ShopCatalog.Items = {
	ChessSkins = {
		{ Id = "Classic", Name = "Ivory", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "NeonCyber", Name = "Gunmetal", Rarity = "Rare", Price = 750, Currency = "Coins" },
		{ Id = "CandyPop", Name = "Obsidian", Rarity = "Rare", Price = 1000, Currency = "Coins" },
		{ Id = "RoboRoyals", Name = "Iron Guard", Rarity = "Epic", Price = 1500, Currency = "Coins" },
		{ Id = "GalaxyRoyals", Name = "Granite", Rarity = "Legendary", Price = 120, Currency = "Gems" },
		{ Id = "GoldenRoyals", Name = "Royal Bronze", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	CheckerSkins = {
		{ Id = "Classic", Name = "Ebony", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "JellyDrops", Name = "Slate", Rarity = "Rare", Price = 750, Currency = "Coins" },
		{ Id = "DonutSquad", Name = "Bronze Legion", Rarity = "Rare", Price = 1000, Currency = "Coins" },
		{ Id = "LavaLamp", Name = "Mahogany", Rarity = "Epic", Price = 1500, Currency = "Coins" },
		{ Id = "CosmicDiscs", Name = "Carbon", Rarity = "Legendary", Price = 120, Currency = "Gems" },
		{ Id = "CrystalSwarm", Name = "Iron Shield", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	Boards = {
		{ Id = "ClassicWood", Name = "Classic Wood", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "NeonGrid", Name = "Tournament", Rarity = "Rare", Price = 600, Currency = "Coins" },
		{ Id = "CandyLand", Name = "Midnight Slate", Rarity = "Rare", Price = 900, Currency = "Coins" },
		{ Id = "IceKingdom", Name = "Marble", Rarity = "Epic", Price = 1200, Currency = "Coins" },
		{ Id = "Galaxy", Name = "Granite", Rarity = "Legendary", Price = 100, Currency = "Gems" },
		{ Id = "RoyalGold", Name = "Royal Walnut", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	BonkEffects = {
		{ Id = "Stars", Name = "Stars", Emoji = "⭐", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Confetti", Name = "Sparks", Emoji = "💥", Rarity = "Rare", Price = 400, Currency = "Coins" },
		{ Id = "Bubbles", Name = "Smoke", Emoji = "💨", Rarity = "Rare", Price = 500, Currency = "Coins" },
		{ Id = "Rainbow", Name = "Shockwave", Emoji = "💫", Rarity = "Epic", Price = 800, Currency = "Coins" },
		{ Id = "Fireworks", Name = "Thunder", Emoji = "⚡", Rarity = "Legendary", Price = 60, Currency = "Gems" },
		{ Id = "GoldenBonk", Name = "Royal Strike", Emoji = "👑", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	Dances = {
		{ Id = "Spin", Name = "Spin", Emoji = "🌀", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Bounce", Name = "Salute", Emoji = "🎖️", Rarity = "Rare", Price = 500, Currency = "Coins" },
		{ Id = "Moonwalk", Name = "Victory Lap", Emoji = "🏃", Rarity = "Epic", Price = 900, Currency = "Coins" },
		{ Id = "Conga", Name = "War March", Emoji = "🥁", Rarity = "Legendary", Price = 60, Currency = "Gems" },
	},
	Emotes = {
		{ Id = "GG", Name = "GG", Emoji = "🤝", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "ThumbsUp", Name = "Thumbs Up", Emoji = "👍", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Wow", Name = "Wow!", Emoji = "😮", Rarity = "Common", Price = 150, Currency = "Coins" },
		{ Id = "Oops", Name = "Oops!", Emoji = "😬", Rarity = "Common", Price = 150, Currency = "Coins" },
		{ Id = "Hmm", Name = "Hmm…", Emoji = "🤔", Rarity = "Rare", Price = 200, Currency = "Coins" },
		{ Id = "Cool", Name = "Cool", Emoji = "😎", Rarity = "Rare", Price = 250, Currency = "Coins" },
		{ Id = "PartyHorn", Name = "Party Horn", Emoji = "🎺", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Disco", Name = "Disco", Emoji = "🕺", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "LOL", Name = "LOL", Emoji = "😂", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "MindBlown", Name = "Mind Blown", Emoji = "🤯", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Flex", Name = "Flex", Emoji = "💪", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "TooEasy", Name = "Too Easy", Emoji = "😏", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Clutch", Name = "Clutch", Emoji = "🎯", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Hype", Name = "Hype", Emoji = "🎉", Rarity = "Epic", Pass = "EmoteParty" },
	},
	Titles = {
		{ Id = "Rookie", Name = "Rookie", Emoji = "🌱", Rarity = "Common", Default = true },
		{ Id = "HopMaster", Name = "Tactician", Emoji = "💡", Rarity = "Rare", Unlock = { Type = "Level", Value = 10, Text = "Reach level 10" } },
		{ Id = "ComboKing", Name = "Combo King", Emoji = "🔥", Rarity = "Epic", Unlock = { Type = "BestCombo", Value = 4, Text = "Make a MEGA COMBO (4 hops)" } },
		{ Id = "BotSlayer", Name = "AI Breaker", Emoji = "💠", Rarity = "Epic", Unlock = { Type = "BeatExpert", Value = 1, Text = "Beat OMEGA (Expert AI)" } },
		{ Id = "Grandmaster", Name = "Grandmaster", Emoji = "👑", Rarity = "Legendary", Unlock = { Type = "Trophies", Value = 2000, Text = "Reach 2000 trophies" } },
		{ Id = "Fan", Name = "Fan", Emoji = "💖", Rarity = "Rare", Unlock = { Type = "Group", Value = 1, Text = "Join our Roblox group" } },
		{ Id = "FactionChampion", Name = "Faction Champion", Emoji = "⚔️", Rarity = "Legendary", Unlock = { Type = "Earned", Value = 1, Text = "Win a weekly Faction War" } },
		{ Id = "Breaker", Name = "Breaker", Emoji = "🚀", Rarity = "Rare", Unlock = { Type = "Earned", Value = 1, Text = "Season Pass tier 10" } },
		{ Id = "Strategist", Name = "Strategist", Emoji = "🧠", Rarity = "Epic", Unlock = { Type = "Earned", Value = 1, Text = "Season Pass tier 20" } },
		{ Id = "Season1", Name = "Season 1 Champion", Emoji = "🏁", Rarity = "Legendary", Unlock = { Type = "Earned", Value = 1, Text = "Finish Season 1 Pass" } },
		{ Id = "VIP", Name = "VIP", Emoji = "✨", Rarity = "Legendary", Pass = "VIP" },
		{ Id = "PartyHost", Name = "Party Host", Emoji = "🎊", Rarity = "Epic", Pass = "PartyHost" },
	},
	Boosters = {
		{ Id = "Undo", Name = "Undo", Emoji = "↩️", Rarity = "Rare", Price = 40, Currency = "Coins", Description = "Take back your last move (Bot matches)" },
		{ Id = "Hint", Name = "Hint", Emoji = "💡", Rarity = "Rare", Price = 30, Currency = "Coins", Description = "Shows the best move (Bot matches)" },
	},
}

-- სწრაფი ძებნა
local index = {}
for category, list in ShopCatalog.Items do
	index[category] = {}
	for _, item in list do
		index[category][item.Id] = item
	end
end

function ShopCatalog.Get(category: string, id: string)
	return index[category] and index[category][id] or nil
end

function ShopCatalog.GetCategory(categoryId: string)
	for _, c in ShopCatalog.Categories do
		if c.Id == categoryId then
			return c
		end
	end
	return nil
end

function ShopCatalog.EmoteEmoji(id: string): string
	local item = ShopCatalog.Get("Emotes", id)
	return item and item.Emoji or id
end

-- ინდივიდუალური ნივთის ფლობა
-- ctx = { Owned = profile.Owned, Passes = { VIP = true, ... }, Level, Trophies, Stats, Group = bool }
function ShopCatalog.IsOwned(ctx, category: string, id: string): boolean
	local item = ShopCatalog.Get(category, id)
	if not item then
		return false
	end
	if item.Default then
		return true
	end
	if item.Pass then
		return ctx.Passes and ctx.Passes[item.Pass] == true
	end
	local owned = ctx.Owned and ctx.Owned[category]
	if owned and owned[id] then
		return true
	end
	local u = item.Unlock
	if u then
		if u.Type == "Level" then
			return (ctx.Level or 1) >= u.Value
		elseif u.Type == "Trophies" then
			return (ctx.Trophies or 0) >= u.Value
		elseif u.Type == "BestCombo" then
			return ctx.Stats and (ctx.Stats.BestCombo or 0) >= u.Value or false
		elseif u.Type == "BeatExpert" then
			return ctx.Stats and ctx.Stats.BotWins and (ctx.Stats.BotWins.Expert or 0) >= u.Value or false
		elseif u.Type == "Group" then
			return ctx.Group == true
		end
	end
	return false
end

-- ყველაფერი, რაც მოთამაშეს აქვს: { [category] = { [id] = true } }
function ShopCatalog.OwnedFor(ctx)
	local result = {}
	for category, list in ShopCatalog.Items do
		if category ~= "Boosters" then
			result[category] = {}
			for _, item in list do
				if ShopCatalog.IsOwned(ctx, category, item.Id) then
					result[category][item.Id] = true
				end
			end
		end
	end
	-- ⚡ უნარები
	result.Abilities = {}
	for id, def in AbilityConfig.Abilities do
		local u = def.Unlock
		if not u or (ctx.Level or 1) >= u.Level or (ctx.Owned and ctx.Owned.Abilities and ctx.Owned.Abilities[id]) then
			result.Abilities[id] = true
		end
	end
	return result
end

return ShopCatalog
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "SoundConfig", "ModuleScript", [=[
--[[
	SoundConfig — Chess VS Checkers!

	🎵 თამაშის ყველა ხმა ორიგინალურია (შექმნილია Tools/Audio/make_sounds.py-ით) და ორ ფაილშია:
	   Assets/Audio/CvC_SFX.wav    — ყველა ეფექტი ერთ ფაილში
	   Assets/Audio/CvC_Music.wav  — ლობის მუსიკა (უწყვეტი ციკლი)

	✅ უმარტივესი: Studio → Asset Manager → Import → ორივე ფაილი → გადაათრიე SoundService-ში.
	   თამაში თავად იპოვის Sound-ებს სახელით „CvC_SFX“ და „CvC_Music“ (ID-ის ჩაწერა არ გჭირდება).
	   (ან ჩაწერე ID ხელით: SpriteId = "rbxassetid://ციფრები", MusicId = "rbxassetid://ციფრები")
	სანამ ხმები არ არის შემოტანილი, თამაში ჩუმადაა. იხ. Docs/08_Sounds_Upload.md
]]

local SoundConfig = {}

SoundConfig.SpriteId = "" -- (არასავალდებულო) CvC_SFX.wav-ის ID
SoundConfig.MusicId = "" -- (არასავალდებულო) CvC_Music.wav-ის ID
SoundConfig.MusicVolume = 0.3

-- თითოეული ეფექტის ხმამაღლობა (0–1)
SoundConfig.Volumes = {
	UIClick = 0.45, UIHover = 0.2, Notify = 0.45, MatchFound = 0.6, JumpPad = 0.55,
	Select = 0.5, Move = 0.75, Hop = 0.55, Land = 0.6, Bonk = 0.8, Crack = 0.6, Squish = 0.7,
	Boing = 0.65, Teleport = 0.55, Slide = 0.45, Goo = 0.6, Freeze = 0.55, Collapse = 0.85,
	Tick = 0.4, Error = 0.45,
	J_YourTurn = 0.5, J_Ability = 0.55, J_Ultimate = 0.7, J_Crown = 0.65, J_Crystal = 0.5,
	J_Combo = 0.6, J_Victory = 0.75, J_Defeat = 0.6, J_Draw = 0.55,
}

-- ხმის ადგილები ფაილში (ავტომატური)
SoundConfig.Sprite = require(script.Parent.SoundSprite)

return SoundConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "SoundSprite", "ModuleScript", [=[
--[[
	SoundSprite — Chess VS Checkers! (ავტომატურად შექმნილია Tools/Audio/make_sounds_v2.py-ით — ხელით არ შეცვალო)
	სად არის თითოეული ხმა ფაილში CvC_SFX.wav (წამებში).
]]

return {
	UIClick = { Start = 0.0000, Length = 0.0800 },
	UIHover = { Start = 0.3300, Length = 0.0500 },
	Notify = { Start = 0.6300, Length = 2.0900 },
	MatchFound = { Start = 2.9700, Length = 2.3400 },
	JumpPad = { Start = 5.5600, Length = 0.4000 },
	Select = { Start = 6.2100, Length = 0.1200 },
	Move = { Start = 6.5800, Length = 1.0200 },
	Hop = { Start = 7.8500, Length = 0.1400 },
	Land = { Start = 8.2400, Length = 0.8000 },
	Bonk = { Start = 9.2900, Length = 1.4220 },
	Crack = { Start = 10.9620, Length = 0.2000 },
	Squish = { Start = 11.4120, Length = 1.0200 },
	Boing = { Start = 12.6820, Length = 0.2600 },
	Teleport = { Start = 13.1920, Length = 2.1600 },
	Slide = { Start = 15.6020, Length = 0.3500 },
	Goo = { Start = 16.2020, Length = 0.3000 },
	Freeze = { Start = 16.7520, Length = 2.4600 },
	Collapse = { Start = 19.4620, Length = 1.2000 },
	Tick = { Start = 20.9120, Length = 0.0420 },
	Error = { Start = 21.2040, Length = 0.2800 },
	J_YourTurn = { Start = 21.7340, Length = 2.2100 },
	J_Ability = { Start = 24.1940, Length = 2.8100 },
	J_Ultimate = { Start = 27.2539, Length = 3.7360 },
	J_Crown = { Start = 31.2399, Length = 2.8600 },
	J_Crystal = { Start = 34.3499, Length = 2.2500 },
	J_Combo = { Start = 36.8499, Length = 2.0800 },
	J_Victory = { Start = 39.1799, Length = 4.9080 },
	J_Defeat = { Start = 44.3379, Length = 4.4240 },
	J_Draw = { Start = 49.0119, Length = 3.5240 },
}
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "TileConfig", "ModuleScript", [=[
--[[
	TileConfig — Chess VS Checkers!
	მაგიური უჯრები. ყველა შაბლონი ავტომატურად სარკისებურია: (X, Y) → (9-X, 9-Y),
	ამიტომ თითოეულ გუნდს თანაბარ მანძილზე აქვს ყველა უჯრა.
]]

local TileConfig = {}

TileConfig.Types = {
	Crown = { Name = "Crown Tile", Icon = "👑", Color = "#969696" },
	Crystal = { Name = "Energy Crystal", Icon = "⚡", Color = "#c8c8c8" },
	Portal = { Name = "Portal", Icon = "🌀", Color = "#6e6e6e" },
	Ice = { Name = "Ice Slide", Icon = "❄️", Color = "#d7d7d7" },
	Mystery = { Name = "Mystery Box", Icon = "❓", Color = "#828282" },
}

-- ცენტრალური 4 უჯრა (მუდმივი)
TileConfig.CrownTiles = {
	{ X = 4, Y = 4 },
	{ X = 5, Y = 4 },
	{ X = 4, Y = 5 },
	{ X = 5, Y = 5 },
}

-- 12 შაბლონი. თითოეული ჩანაწერი ჭადრაკის ნახევარზეა (Y = 3..4) და სარკისებურად ემატება შაშის ნახევარზე.
-- Portal-ის წყვილი: (X, Y) ↔ (9-X, 9-Y)
TileConfig.Templates = {
	{ { Type = "Crystal", X = 2, Y = 4 }, { Type = "Portal", X = 7, Y = 3 } },
	{ { Type = "Crystal", X = 7, Y = 4 }, { Type = "Portal", X = 2, Y = 3 } },
	{ { Type = "Crystal", X = 3, Y = 3 }, { Type = "Ice", X = 6, Y = 4 } },
	{ { Type = "Crystal", X = 6, Y = 3 }, { Type = "Ice", X = 3, Y = 4 } },
	{ { Type = "Crystal", X = 1, Y = 4 }, { Type = "Portal", X = 6, Y = 3 } },
	{ { Type = "Crystal", X = 8, Y = 4 }, { Type = "Portal", X = 3, Y = 3 } },
	{ { Type = "Crystal", X = 2, Y = 3 }, { Type = "Ice", X = 7, Y = 4 } },
	{ { Type = "Crystal", X = 7, Y = 3 }, { Type = "Ice", X = 2, Y = 4 } },
	{ { Type = "Crystal", X = 3, Y = 4 }, { Type = "Portal", X = 8, Y = 3 } },
	{ { Type = "Crystal", X = 6, Y = 4 }, { Type = "Portal", X = 1, Y = 3 } },
	{ { Type = "Crystal", X = 4, Y = 3 }, { Type = "Ice", X = 1, Y = 4 } },
	{ { Type = "Crystal", X = 5, Y = 3 }, { Type = "Ice", X = 8, Y = 4 } },
}

-- Mystery Box-ების რაოდენობა (წყვილებში), როცა ჩართულია (Party / Bot Easy)
TileConfig.MysteryPairs = 2

-- Mystery Box-ის ეფექტების ალბათობები (ჯამი = 1)
TileConfig.MysteryWeights = {
	{ Effect = "Energy", Weight = 0.3 },
	{ Effect = "Shield", Weight = 0.25 },
	{ Effect = "Teleport", Weight = 0.25 },
	{ Effect = "Confetti", Weight = 0.2 },
}

return TileConfig
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Config"}, "UITheme", "ModuleScript", [=[
--[[
	UITheme — Chess VS Checkers!
	UI ფერები, შრიფტები და ზომები (მხოლოდ კლიენტზე გამოიყენება).
]]

local UITheme = {}

UITheme.Colors = {
	Background = Color3.fromRGB(14, 13, 12),
	Panel = Color3.fromRGB(26, 24, 23),
	PanelLight = Color3.fromRGB(44, 41, 38),
	Stroke = Color3.fromRGB(96, 88, 80),
	Text = Color3.fromRGB(255, 255, 255),
	TextDim = Color3.fromRGB(184, 176, 164),
	Outline = Color3.fromRGB(0, 0, 0),

	-- ჭადრაკი = სპილოს ძვალი + მუქი ზღვისფერი · შაში = შავი + ღვინისფერი
	Chess = Color3.fromRGB(228, 220, 202),
	ChessDark = Color3.fromRGB(30, 70, 78),
	Checkers = Color3.fromRGB(128, 32, 44),
	CheckersDark = Color3.fromRGB(30, 22, 22),

	-- აქცენტები — მშვიდი, კლასიკური
	Gold = Color3.fromRGB(236, 228, 208), -- სპილოს ძვალი (მთავარი აქცენტი)
	GoldDark = Color3.fromRGB(150, 118, 84),
	Green = Color3.fromRGB(70, 150, 140),
	GreenDark = Color3.fromRGB(30, 74, 72),
	Purple = Color3.fromRGB(80, 96, 108),
	PurpleDark = Color3.fromRGB(36, 44, 52),
	Pink = Color3.fromRGB(150, 60, 70),
	Danger = Color3.fromRGB(176, 52, 58),
	Energy = Color3.fromRGB(236, 228, 208),
}

UITheme.Gradients = {
	Chess = { Color3.fromRGB(70, 120, 124), Color3.fromRGB(24, 56, 62) },
	Checkers = { Color3.fromRGB(150, 44, 56), Color3.fromRGB(60, 16, 22) },
	Gold = { Color3.fromRGB(246, 240, 226), Color3.fromRGB(196, 182, 156) },
	Green = { Color3.fromRGB(64, 132, 124), Color3.fromRGB(26, 66, 64) },
	Purple = { Color3.fromRGB(72, 70, 68), Color3.fromRGB(34, 32, 30) },
	Panel = { Color3.fromRGB(40, 37, 34), Color3.fromRGB(18, 17, 16) },
	Danger = { Color3.fromRGB(170, 56, 62), Color3.fromRGB(90, 22, 28) },
}

UITheme.Fonts = {
	Title = Enum.Font.GothamBlack, -- მკვეთრი, „esports“ სტილი
	Body = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Black = Enum.Font.GothamBlack,
}

UITheme.Corner = UDim.new(0, 10)
UITheme.SmallCorner = UDim.new(0, 6)

return UITheme
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Rules"}, "BoardState", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Rules"}, "MoveGenerator", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Rules"}, "RulesEngine", "ModuleScript", [=[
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
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Util"}, "Format", "ModuleScript", [=[
--[[
	Format — Chess VS Checkers!
	რიცხვებისა და დროის ფორმატირება.
]]

local Format = {}

-- 1234567 → "1,234,567"
function Format.Commas(n: number): string
	local s = tostring(math.floor(n))
	local neg = string.sub(s, 1, 1) == "-"
	if neg then
		s = string.sub(s, 2)
	end
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
	if string.sub(out, 1, 1) == "," then
		out = string.sub(out, 2)
	end
	return (if neg then "-" else "") .. out
end

-- 1500 → "1.5K", 2300000 → "2.3M"
function Format.Short(n: number): string
	local abs = math.abs(n)
	if abs >= 1e6 then
		return (string.gsub(string.format("%.1fM", n / 1e6), "%.0M", "M"))
	elseif abs >= 1e3 then
		return (string.gsub(string.format("%.1fK", n / 1e3), "%.0K", "K"))
	end
	return tostring(math.floor(n))
end

-- 75 → "1:15"
function Format.Time(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return Format
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Util"}, "Signal", "ModuleScript", [=[
--[[
	Signal — Chess VS Checkers!
	მარტივი მოვლენების სისტემა (Connect / Fire / Wait / Once).
]]

local Signal = {}
Signal.__index = Signal

export type Connection = { Disconnect: (self: any) -> (), Connected: boolean }

function Signal.new()
	return setmetatable({ _handlers = {} }, Signal)
end

function Signal:Connect(fn)
	local handlers = self._handlers
	local connection = { Connected = true }
	function connection.Disconnect(c)
		if not c.Connected then
			return
		end
		c.Connected = false
		for i, h in handlers do
			if h == fn then
				table.remove(handlers, i)
				break
			end
		end
	end
	table.insert(handlers, fn)
	return connection
end

function Signal:Once(fn)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		fn(...)
	end)
	return connection
end

function Signal:Fire(...)
	for _, h in table.clone(self._handlers) do
		task.spawn(h, ...)
	end
end

function Signal:Wait()
	local thread = coroutine.running()
	self:Once(function(...)
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	table.clear(self._handlers)
end

return Signal
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Util"}, "TweenUtil", "ModuleScript", [=[
--[[
	TweenUtil — Chess VS Checkers!
	TweenService-ის მოკლე დამხმარეები.
]]

local TweenService = game:GetService("TweenService")

local TweenUtil = {}

function TweenUtil.Tween(instance: Instance, time: number, props, style: Enum.EasingStyle?, direction: Enum.EasingDirection?, delay: number?)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out, 0, false, delay or 0)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

function TweenUtil.Pop(instance: GuiObject, scaleObject: UIScale?, from: number?, to: number?, time: number?)
	local scale = scaleObject or instance:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = instance
	end
	scale.Scale = from or 0.6
	return TweenUtil.Tween(scale, time or 0.35, { Scale = to or 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

function TweenUtil.Loop(instance: Instance, time: number, props, style: Enum.EasingStyle?)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

function TweenUtil.ModelTo(model: Model, target: CFrame, time: number, style: Enum.EasingStyle?)
	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()
	local conn = value.Changed:Connect(function(cf)
		model:PivotTo(cf)
	end)
	local tween = TweenUtil.Tween(value, time, { Value = target }, style)
	tween.Completed:Once(function()
		conn:Disconnect()
		value:Destroy()
	end)
	return tween
end

return TweenUtil
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Visual"}, "BoardThemes", "ModuleScript", [=[
--[[
	BoardThemes — Chess VS Checkers!
	დაფის თემები (მაღაზიაში იყიდება ეტაპი 4-ში). თითოეული მოთამაშე ხედავს თავის თემას.
]]

local M = Enum.Material

local BoardThemes = {}

BoardThemes.Themes = {
	ClassicWood = {
		Name = "Classic Wood",
		Light = Color3.fromRGB(232, 210, 172), LightMat = M.Wood,
		Dark = Color3.fromRGB(139, 90, 60), DarkMat = M.Wood,
		Frame = Color3.fromRGB(59, 36, 22), FrameMat = M.Wood,
		Grout = Color3.fromRGB(40, 25, 15),
		Trim = Color3.fromRGB(59, 36, 22),
		Glow = Color3.fromRGB(59, 36, 22),
		Coord = Color3.fromRGB(232, 210, 172),
	},
	NeonGrid = {
		Name = "Tournament",
		Light = Color3.fromRGB(236, 236, 210), LightMat = M.SmoothPlastic,
		Dark = Color3.fromRGB(110, 142, 80), DarkMat = M.SmoothPlastic,
		Frame = Color3.fromRGB(40, 36, 30), FrameMat = M.Wood,
		Grout = Color3.fromRGB(28, 26, 22),
		Trim = Color3.fromRGB(40, 36, 30),
		Glow = Color3.fromRGB(40, 36, 30),
		Coord = Color3.fromRGB(236, 236, 210),
	},
	CandyLand = {
		Name = "Midnight Slate",
		Light = Color3.fromRGB(140, 142, 146), LightMat = M.Slate,
		Dark = Color3.fromRGB(36, 37, 40), DarkMat = M.Slate,
		Frame = Color3.fromRGB(22, 22, 24), FrameMat = M.Metal,
		Grout = Color3.fromRGB(12, 12, 14),
		Trim = Color3.fromRGB(22, 22, 24),
		Glow = Color3.fromRGB(22, 22, 24),
		Coord = Color3.fromRGB(190, 190, 194),
	},
	IceKingdom = {
		Name = "Marble",
		Light = Color3.fromRGB(230, 228, 222), LightMat = M.Marble,
		Dark = Color3.fromRGB(54, 54, 58), DarkMat = M.Marble,
		Frame = Color3.fromRGB(30, 30, 32), FrameMat = M.Granite,
		Grout = Color3.fromRGB(18, 18, 20),
		Trim = Color3.fromRGB(30, 30, 32),
		Glow = Color3.fromRGB(30, 30, 32),
		Coord = Color3.fromRGB(230, 228, 222),
	},
	Galaxy = {
		Name = "Granite",
		Light = Color3.fromRGB(156, 150, 142), LightMat = M.Granite,
		Dark = Color3.fromRGB(72, 68, 64), DarkMat = M.Granite,
		Frame = Color3.fromRGB(40, 38, 36), FrameMat = M.Slate,
		Grout = Color3.fromRGB(26, 24, 22),
		Trim = Color3.fromRGB(40, 38, 36),
		Glow = Color3.fromRGB(40, 38, 36),
		Coord = Color3.fromRGB(210, 206, 200),
	},
	RoyalGold = {
		Name = "Royal Walnut",
		Light = Color3.fromRGB(206, 176, 136), LightMat = M.Wood,
		Dark = Color3.fromRGB(88, 54, 34), DarkMat = M.WoodPlanks,
		Frame = Color3.fromRGB(28, 18, 12), FrameMat = M.Wood,
		Grout = Color3.fromRGB(18, 12, 8),
		Trim = Color3.fromRGB(28, 18, 12),
		Glow = Color3.fromRGB(28, 18, 12),
		Coord = Color3.fromRGB(206, 176, 136),
	},
}

BoardThemes.Default = "ClassicWood"

function BoardThemes.Get(id: string?)
	return BoardThemes.Themes[id or BoardThemes.Default] or BoardThemes.Themes[BoardThemes.Default]
end

return BoardThemes
]=])
put(game:GetService("ReplicatedStorage"), {"Shared", "Visual"}, "PieceFactory", "ModuleScript", [=[
--[[
	PieceFactory — Chess VS Checkers!
	3D ფიგურების აწყობა Part-ებიდან (SmoothPlastic + Neon აქცენტები), სკინების მიხედვით.

	PieceFactory.Build(kind, skinId?, options?) → Model
	  kind    = "King" | "Queen" | "Rook" | "Bishop" | "Knight" | "Pawn" | "Man" | "Dame"
	  options = { Stack = 1|2, Decor = bool (ანკერირებული, შეჯახებადი — ლობის დეკორაციისთვის), Scale = number }

	მოდელის PrimaryPart = "Root" (ქვედა ცენტრი). ფიგურის „წინა მხარე“ = -Z.
	ზომა გათვლილია 2-სტადიან უჯრაზე (scale 1).
]]

local PieceFactory = {}

local M = Enum.Material

PieceFactory.Skins = {
	Chess = {
		Classic = {
			Name = "Ivory",
			Shine = 0.05,
			Body = Color3.fromRGB(242, 234, 216), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(30, 70, 78), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(30, 70, 78), AccentMat = M.SmoothPlastic,
		},
		NeonCyber = {
			Name = "Gunmetal",
			Shine = 0.08,
			Body = Color3.fromRGB(72, 76, 82), BodyMat = M.Metal,
			Trim = Color3.fromRGB(24, 24, 26), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(24, 24, 26), AccentMat = M.SmoothPlastic,
		},
		CandyPop = {
			Name = "Obsidian",
			Shine = 0.1,
			Body = Color3.fromRGB(22, 22, 24), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(96, 96, 100), TrimMat = M.Metal,
			Accent = Color3.fromRGB(96, 96, 100), AccentMat = M.Metal,
		},
		RoboRoyals = {
			Name = "Iron Guard",
			Shine = 0.03,
			Body = Color3.fromRGB(104, 94, 84), BodyMat = M.CorrodedMetal,
			Trim = Color3.fromRGB(34, 32, 30), TrimMat = M.Metal,
			Accent = Color3.fromRGB(34, 32, 30), AccentMat = M.Metal,
		},
		GalaxyRoyals = {
			Name = "Granite",
			Body = Color3.fromRGB(128, 124, 118), BodyMat = M.Granite,
			Trim = Color3.fromRGB(42, 40, 38), TrimMat = M.Slate,
			Accent = Color3.fromRGB(42, 40, 38), AccentMat = M.Slate,
		},
		GoldenRoyals = {
			Name = "Royal Bronze",
			Shine = 0.06,
			Body = Color3.fromRGB(138, 96, 60), BodyMat = M.Metal,
			Trim = Color3.fromRGB(30, 26, 24), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(30, 26, 24), AccentMat = M.SmoothPlastic,
		},
	},
	Checkers = {
		Classic = {
			Name = "Ebony",
			Shine = 0.06,
			Body = Color3.fromRGB(28, 26, 26), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(128, 32, 44), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(128, 32, 44), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(236, 228, 208),
		},
		JellyDrops = {
			Name = "Slate",
			Body = Color3.fromRGB(54, 58, 62), BodyMat = M.Slate,
			Trim = Color3.fromRGB(130, 134, 138), TrimMat = M.Metal,
			Accent = Color3.fromRGB(130, 134, 138), AccentMat = M.Metal,
			Crown = Color3.fromRGB(200, 200, 204),
		},
		DonutSquad = {
			Name = "Bronze Legion",
			Shine = 0.05,
			Body = Color3.fromRGB(118, 80, 48), BodyMat = M.Metal,
			Trim = Color3.fromRGB(38, 30, 24), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(38, 30, 24), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(196, 160, 116),
		},
		LavaLamp = {
			Name = "Mahogany",
			Body = Color3.fromRGB(98, 42, 30), BodyMat = M.Wood,
			Trim = Color3.fromRGB(40, 22, 16), TrimMat = M.Wood,
			Accent = Color3.fromRGB(40, 22, 16), AccentMat = M.Wood,
			Crown = Color3.fromRGB(236, 228, 208),
		},
		CosmicDiscs = {
			Name = "Carbon",
			Shine = 0.04,
			Body = Color3.fromRGB(34, 35, 38), BodyMat = M.DiamondPlate,
			Trim = Color3.fromRGB(110, 30, 36), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(110, 30, 36), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(220, 220, 224),
		},
		CrystalSwarm = {
			Name = "Iron Shield",
			Shine = 0.05,
			Body = Color3.fromRGB(82, 86, 90), BodyMat = M.DiamondPlate,
			Trim = Color3.fromRGB(28, 28, 30), TrimMat = M.Metal,
			Accent = Color3.fromRGB(28, 28, 30), AccentMat = M.Metal,
			Crown = Color3.fromRGB(176, 178, 182),
		},
	},
}

local CHESS_KINDS = { King = true, Queen = true, Rook = true, Bishop = true, Knight = true, Pawn = true }

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function newPart(model: Model, root: BasePart, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	local w = Instance.new("WeldConstraint")
	w.Part0 = root
	w.Part1 = p
	w.Parent = p
	return p
end

local UP = CFrame.Angles(0, 0, math.rad(90))

local function cyl(model, root, name, height, diameter, y, color, material)
	return newPart(model, root, name, Vector3.new(height, diameter, diameter), CFrame.new(0, y, 0) * UP, color, material, Enum.PartType.Cylinder)
end

local function ball(model, root, name, diameter, pos: Vector3, color, material)
	return newPart(model, root, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function ellipsoid(model, root, name, size: Vector3, cf: CFrame, color, material)
	local p = newPart(model, root, name, size, cf, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- ფუძე: ფართო ძირი + თხელი ფერადი ზოლი + საფეხური
local function chessBase(model, root, s, width)
	cyl(model, root, "Base", 0.22, width, 0.11, s.Body, s.BodyMat)
	cyl(model, root, "BaseTrim", 0.07, width + 0.03, 0.255, s.Trim, s.TrimMat)
	cyl(model, root, "BaseStep", 0.16, width * 0.8, 0.37, s.Body, s.BodyMat)
end

-- ელიფსოიდი ვერტიკალურად (მრგვალი, გლუვი ფორმებისთვის)
local function bulb(model, root, name, w: number, h: number, y: number, color, material)
	return ellipsoid(model, root, name, Vector3.new(w, h, w), CFrame.new(0, y, 0), color, material)
end

---------------------------------------------------------------------------
-- ♟️ ჭადრაკის ფიგურები (გლუვი, კლასიკური „სტაუნტონის“ სტილი)
-- სიმაღლეები: პაიკი 2.0 · ეტლი 2.5 · მხედარი 2.5 · კუ 3.1 · ლაზიერი 3.2 · მეფე 3.8
---------------------------------------------------------------------------
local Builders = {}

function Builders.Pawn(model, root, s)
	chessBase(model, root, s, 1.3)
	bulb(model, root, "Stem", 0.66, 1.15, 0.86, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 0.86, 1.3, s.Trim, s.TrimMat)
	cyl(model, root, "Neck", 0.08, 0.6, 1.38, s.Body, s.BodyMat)
	ball(model, root, "Head", 0.74, Vector3.new(0, 1.66, 0), s.Body, s.BodyMat)
end

function Builders.Rook(model, root, s)
	chessBase(model, root, s, 1.45)
	cyl(model, root, "Tower", 0.95, 0.98, 0.92, s.Body, s.BodyMat)
	cyl(model, root, "TowerTop", 0.45, 0.9, 1.6, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 1.1, 1.86, s.Trim, s.TrimMat)
	cyl(model, root, "Top", 0.38, 1.18, 2.09, s.Body, s.BodyMat)
	cyl(model, root, "Hollow", 0.03, 0.66, 2.285, s.Trim, s.TrimMat)
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		newPart(model, root, "Merlon", Vector3.new(0.34, 0.28, 0.34),
			CFrame.new(math.cos(a) * 0.4, 2.42, math.sin(a) * 0.4) * CFrame.Angles(0, -a, 0), s.Body, s.BodyMat)
	end
end

function Builders.Knight(model, root, s)
	chessBase(model, root, s, 1.45)
	cyl(model, root, "Body", 0.42, 0.9, 0.66, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 1.0, 0.9, s.Trim, s.TrimMat)
	-- კისერი და თავი (წინ = -Z)
	newPart(model, root, "Neck", Vector3.new(0.62, 1.1, 0.8), CFrame.new(0, 1.42, 0.1) * CFrame.Angles(math.rad(-12), 0, 0), s.Body, s.BodyMat)
	newPart(model, root, "Head", Vector3.new(0.6, 0.5, 0.95), CFrame.new(0, 1.9, -0.32) * CFrame.Angles(math.rad(24), 0, 0), s.Body, s.BodyMat)
	ellipsoid(model, root, "Muzzle", Vector3.new(0.52, 0.4, 0.5), CFrame.new(0, 1.7, -0.72), s.Body, s.BodyMat)
	newPart(model, root, "Mane", Vector3.new(0.18, 1.2, 0.26), CFrame.new(0, 1.62, 0.5) * CFrame.Angles(math.rad(-14), 0, 0), s.Trim, s.TrimMat)
	for _, x in { -0.18, 0.18 } do
		local ear = newPart(model, root, "Ear", Vector3.new(0.12, 0.3, 0.2), CFrame.new(x, 2.28, 0.02), s.Body, s.BodyMat)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Parent = ear
		ball(model, root, "Eye", 0.11, Vector3.new(x * 1.65, 2.0, -0.3), Color3.fromRGB(20, 20, 20), M.SmoothPlastic)
	end
end

function Builders.Bishop(model, root, s)
	chessBase(model, root, s, 1.45)
	bulb(model, root, "Stem", 0.72, 1.7, 1.15, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.09, 0.96, 1.86, s.Trim, s.TrimMat)
	cyl(model, root, "Neck", 0.1, 0.62, 1.95, s.Body, s.BodyMat)
	bulb(model, root, "Mitre", 0.82, 1.1, 2.48, s.Body, s.BodyMat)
	newPart(model, root, "Slit", Vector3.new(0.08, 0.5, 0.86), CFrame.new(0, 2.58, 0) * CFrame.Angles(0, 0, math.rad(35)), s.Trim, s.TrimMat)
	ball(model, root, "Tip", 0.24, Vector3.new(0, 3.06, 0), s.Body, s.BodyMat)
end

function Builders.Queen(model, root, s)
	chessBase(model, root, s, 1.6)
	bulb(model, root, "Stem", 0.8, 2.0, 1.25, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.09, 1.04, 2.16, s.Trim, s.TrimMat)
	cyl(model, root, "Cup", 0.22, 0.8, 2.3, s.Body, s.BodyMat)
	cyl(model, root, "CupTop", 0.16, 0.98, 2.48, s.Body, s.BodyMat)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		ball(model, root, "Coronet", 0.2, Vector3.new(math.cos(a) * 0.44, 2.66, math.sin(a) * 0.44), s.Body, s.BodyMat)
	end
	bulb(model, root, "Dome", 0.66, 0.42, 2.62, s.Body, s.BodyMat)
	ball(model, root, "Top", 0.26, Vector3.new(0, 2.95, 0), s.Trim, s.TrimMat)
end

function Builders.King(model, root, s)
	chessBase(model, root, s, 1.65)
	bulb(model, root, "Stem", 0.86, 2.2, 1.35, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.1, 1.1, 2.36, s.Trim, s.TrimMat)
	cyl(model, root, "Cup", 0.24, 0.84, 2.52, s.Body, s.BodyMat)
	cyl(model, root, "CupTop", 0.16, 1.02, 2.71, s.Body, s.BodyMat)
	bulb(model, root, "Dome", 0.84, 0.5, 2.8, s.Body, s.BodyMat)
	newPart(model, root, "CrossV", Vector3.new(0.22, 0.78, 0.22), CFrame.new(0, 3.38, 0), s.Trim, s.TrimMat)
	newPart(model, root, "CrossH", Vector3.new(0.6, 0.2, 0.22), CFrame.new(0, 3.46, 0), s.Trim, s.TrimMat)
end

---------------------------------------------------------------------------
-- 🔴 შაშის ქვები
---------------------------------------------------------------------------
local DISC_H = 0.42

local function checkerDisc(model, root, s, y0, index)
	local suffix = tostring(index)
	cyl(model, root, "Disc" .. suffix, DISC_H, 1.7, y0 + DISC_H / 2, s.Body, s.BodyMat)
	cyl(model, root, "DiscGlow" .. suffix, 0.07, 1.73, y0 + DISC_H / 2, s.Accent, s.AccentMat)
	cyl(model, root, "DiscTop" .. suffix, 0.04, 1.3, y0 + DISC_H + 0.01, s.Crown or s.Trim, s.TrimMat)
	cyl(model, root, "DiscTopIn" .. suffix, 0.045, 1.14, y0 + DISC_H + 0.012, s.Body, s.BodyMat)
	cyl(model, root, "DiscInner" .. suffix, 0.05, 0.62, y0 + DISC_H + 0.02, s.Body, s.BodyMat)
end

local function dameCrown(model, root, s, y0)
	local crownColor = s.Crown or Color3.fromRGB(210, 210, 214)
	cyl(model, root, "CrownBand", 0.2, 0.92, y0 + 0.1, crownColor, M.SmoothPlastic)
	for i = 0, 4 do
		local a = math.rad(i * 72)
		local x, z = math.cos(a) * 0.38, math.sin(a) * 0.38
		newPart(model, root, "CrownSpike", Vector3.new(0.16, 0.34, 0.16), CFrame.new(x, y0 + 0.36, z) * CFrame.Angles(0, -a, 0), crownColor, M.SmoothPlastic)
		ball(model, root, "CrownGem", 0.13, Vector3.new(x, y0 + 0.56, z), s.Accent, s.AccentMat or M.SmoothPlastic)
	end
end

local function buildChecker(model, root, s, kind, stack)
	for i = 1, stack do
		checkerDisc(model, root, s, (i - 1) * (DISC_H + 0.02), i)
	end
	if kind == "Dame" then
		dameCrown(model, root, s, stack * (DISC_H + 0.02) + 0.02)
	end
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function PieceFactory.GetSkin(side: string, skinId: string?)
	local list = PieceFactory.Skins[side]
	return list[skinId or "Classic"] or list.Classic
end

function PieceFactory.Build(kind: string, skinId: string?, options)
	options = options or {}
	local side = if CHESS_KINDS[kind] then "Chess" else "Checkers"
	local skin = PieceFactory.GetSkin(side, skinId)

	local model = Instance.new("Model")
	model.Name = kind
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Side", side)

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.CFrame = CFrame.new(0, 0, 0)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Parent = model
	model.PrimaryPart = root

	if side == "Chess" then
		Builders[kind](model, root, skin)
	else
		buildChecker(model, root, skin, kind, options.Stack or 1)
	end

	-- ✨ ოდნავ პრიალა (ნამდვილი ფიგურების მსგავსად)
	if skin.Shine then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d ~= root then
				d.Reflectance = skin.Shine
			end
		end
	end

	if options.Decor then
		for _, d in model:GetDescendants() do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.Massless = false
				d.CanCollide = d.Name ~= "Root"
				d.CanTouch = false
				d.CanQuery = false
			end
		end
	end

	if options.Scale and options.Scale ~= 1 then
		model:ScaleTo(options.Scale)
	end
	return model
end

return PieceFactory
]=])
put(game:GetService("ServerScriptService"), {"Server"}, "Main", "Script", [=[
--[[
	Main — Chess VS Checkers! სერვერის გამშვები.
	რიგითობა: Remotes → განათება → ლობი → მაგიდები → Matchmaking → მატჩები → პროგრესი / მაღაზია / ...
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Services = script.Parent:WaitForChild("Services")
local RemoteService = require(Services.RemoteService)
local LightingService = require(Services.LightingService)
local LobbyBuilder = require(Services.LobbyBuilder)
local TableService = require(Services.TableService)
local MatchmakingService = require(Services.MatchmakingService)
local MatchService = require(Services.MatchService)

local t0 = os.clock()

RemoteService.Init()
LightingService.Init()
local _, lobbyTables = LobbyBuilder.Build()
TableService.Init(lobbyTables)
MatchmakingService.Init()
MatchService.Init()

-- კავშირები სერვისებს შორის
TableService.IsPlayerBusy = MatchService.IsInMatch
MatchmakingService.IsPlayerBusy = MatchService.IsInMatch
MatchmakingService.OnPaired = MatchService.StartQuickMatch

-- 💾 პროგრესი, 💳 Pass-ები, 💰 ეკონომიკა, 🛒 მაღაზია და სხვა (რიგითობა მნიშვნელოვანია!)
local deps = { MatchService = MatchService, TableService = TableService, MatchmakingService = MatchmakingService }
for _, name in {
	"DataService",
	"GamePassService",
	"EconomyService",
	"ShopService",
	"QuestService",
	"DailyRewardService",
	"CodesService",
	"FactionService",
	"NameplateService",
	"PartyService",
	"BalanceStatsService",
	"ProgressionService",
} do
	local module = Services:FindFirstChild(name)
	if module then
		local ok, service = pcall(require, module)
		if ok and type(service) == "table" and type(service.Init) == "function" then
			local initOk, err = pcall(service.Init, deps)
			if not initOk then
				warn("[Main] " .. name .. ".Init: " .. tostring(err))
			end
		elseif not ok then
			warn("[Main] " .. name .. ": " .. tostring(service))
		end
	end
end

-- 🕳️ თუ ვინმე კუნძულიდან ჩამოვარდა — ბრუნდება ლობიში
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root.Position.Y < GameConfig.Lobby.KillY and not MatchService.IsInMatch(player) then
				char:PivotTo(LobbyBuilder.GetSpawnCFrame())
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end
	end
end)

print(string.format("♟️ %s v%s — server ready in %.2fs", GameConfig.GameName, GameConfig.Version, os.clock() - t0))

if RunService:IsStudio() and GameConfig.DebugSelfTestInStudio then
	MatchService.RunSelfTest("Hard", "Hard")
end
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "BalanceStatsService", "ModuleScript", [=[
--[[
	BalanceStatsService — Chess VS Checkers!
	ბალანსის სტატისტიკა ნამდვილი მატჩებიდან (DataStore-ში, ყველა სერვერიდან ერთად):
	  • რამდენჯერ მოიგო Chess / Checkers / ფრე — რეჟიმების მიხედვით (Quick, Table, Party, Bot_Easy...)
	  • მოგების მიზეზები (CleanSweep, ToppleKing, TripleCrown, FinalWhistle...), საშუალო რაუნდი

	📊 როგორ ვნახო: Studio → Play → View → Command Bar-ში (Server-ზე) ჩაწერე:
	     _G.CvCBalance()
	   Output-ში დაიწერება ცხრილი. მიზანი: Quick-ში 47%–53% თითოეული მხარისთვის.
	   თუ ერთი მხარე ძალიან იგებს — იხილე GDD §9 „სწრაფი გადამრთველები“ (BalanceConfig).
]]

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local BalanceStatsService = {}

local STORE_NAME = "CvC_BalanceStats_v1"
local FLUSH_EVERY = 120

local store = nil
local pending = {} -- [key] = { Games, Chess, Checkers, Draw, Rounds, Reasons = {} }
local KEYS = { "Quick", "Table", "Party", "Bot_Easy", "Bot_Medium", "Bot_Hard", "Bot_Expert" }

local function empty()
	return { Games = 0, Chess = 0, Checkers = 0, Draw = 0, Rounds = 0, Reasons = {} }
end

local function record(summary)
	local key = if summary.Mode == "Bot" then ("Bot_" .. tostring(summary.BotLevel)) else summary.Mode
	local entry = pending[key]
	if not entry then
		entry = empty()
		pending[key] = entry
	end
	if (summary.Reason == "Left" or summary.Reason == "Resign") and (summary.Rounds or 0) <= 2 then
		-- ძალიან ადრე დატოვებული მატჩები ბალანსს არ ასახავს
		return
	end
	entry.Games += 1
	local w = summary.Winner
	if w == "Chess" or w == "Checkers" then
		entry[w] += 1
	else
		entry.Draw += 1
	end
	entry.Rounds += summary.Rounds or 0
	entry.Reasons[summary.Reason] = (entry.Reasons[summary.Reason] or 0) + 1
end

local function merge(old, add)
	old = old or empty()
	old.Games += add.Games
	old.Chess += add.Chess
	old.Checkers += add.Checkers
	old.Draw += add.Draw
	old.Rounds += add.Rounds
	old.Reasons = old.Reasons or {}
	for k, v in add.Reasons do
		old.Reasons[k] = (old.Reasons[k] or 0) + v
	end
	return old
end

local function flush()
	if not store then
		return
	end
	local batch = pending
	pending = {}
	for key, add in batch do
		if add.Games > 0 then
			local ok, err = pcall(function()
				store:UpdateAsync(key, function(old)
					return merge(old, add)
				end)
			end)
			if not ok then
				warn("[BalanceStats] save failed: " .. tostring(err))
				pending[key] = merge(pending[key], add)
			end
		end
	end
end

local function report()
	if not store then
		print("[BalanceStats] DataStore unavailable (enable Studio Access to API Services).")
		return
	end
	flush()
	print("📊 Chess VS Checkers! — balance report")
	for _, key in KEYS do
		local ok, data = pcall(function()
			return store:GetAsync(key)
		end)
		if ok and data and data.Games > 0 then
			local reasons = {}
			for k, v in data.Reasons or {} do
				table.insert(reasons, k .. "=" .. v)
			end
			table.sort(reasons)
			print(string.format("  %-11s games %5d | 👑 Chess %5.1f%% | 🔴 Checkers %5.1f%% | Draw %4.1f%% | avg round %.1f | %s",
				key, data.Games, data.Chess / data.Games * 100, data.Checkers / data.Games * 100, data.Draw / data.Games * 100,
				data.Rounds / data.Games, table.concat(reasons, " ")))
		end
	end
end

function BalanceStatsService.Init(deps)
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[BalanceStats] DataStore unavailable: " .. tostring(result))
	end

	deps.MatchService.MatchEnded:Connect(function(summary)
		local recOk, err = pcall(record, summary)
		if not recOk then
			warn("[BalanceStats] " .. tostring(err))
		end
		if RunService:IsStudio() then
			print(string.format("📊 Match ended: %s | winner=%s | reason=%s | rounds=%d", summary.Mode, tostring(summary.Winner), tostring(summary.Reason), summary.Rounds or 0))
		end
	end)

	task.spawn(function()
		while true do
			task.wait(FLUSH_EVERY)
			flush()
		end
	end)
	game:BindToClose(function()
		flush()
	end)

	_G.CvCBalance = report
end

return BalanceStatsService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "BotService", "ModuleScript", [=[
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
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "CodesService", "ModuleScript", [=[
--[[
	CodesService — Chess VS Checkers!
	🎟️ პრომო კოდების გააქტიურება (CodesConfig). თითო მოთამაშეზე — ერთხელ.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CodesConfig = require(Shared.Config.CodesConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local CodesService = {}

local function expired(def): boolean
	if not def.Expires then
		return false
	end
	local y, m, d = string.match(def.Expires, "^(%d+)-(%d+)-(%d+)$")
	if not y then
		return false
	end
	local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 23, min = 59, sec = 59 })
	return os.time() > t
end

function CodesService.Init()
	RemoteService.Get("RedeemCode").OnServerInvoke = function(player, code)
		if type(code) ~= "string" or #code > 40 or not RemoteService.RateLimit(player, "Code", 1.5) then
			return { Ok = false, Message = "Slow down!" }
		end
		local data = DataService.Get(player)
		if not data then
			return { Ok = false, Message = "Loading… try again." }
		end
		local key = string.upper((string.gsub(code, "%s", "")))
		local def = CodesConfig[key]
		if not def then
			return { Ok = false, Message = "❌ Invalid code." }
		end
		if expired(def) then
			return { Ok = false, Message = "⌛ This code has expired." }
		end
		if data.RedeemedCodes[key] then
			return { Ok = false, Message = "✅ You already used this code." }
		end
		data.RedeemedCodes[key] = os.time()
		EconomyService.AddCurrency(player, def.Coins, def.Gems)
		local parts = {}
		if def.Coins then
			table.insert(parts, "+" .. def.Coins .. " 💰")
		end
		if def.Gems then
			table.insert(parts, "+" .. def.Gems .. " 💎")
		end
		return { Ok = true, Message = "🎉 Code redeemed! " .. table.concat(parts, " ") }
	end
end

return CodesService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "DailyRewardService", "ModuleScript", [=[
--[[
	DailyRewardService — Chess VS Checkers!
	🎁 7 დღიანი ყოველდღიური ჯილდო: 50 → 75 → 100 → 150 → 200 → 250 💰 → დღე 7: 10 💎
	დღის გამოტოვება = თავიდან. 👑 VIP-ს დამატებით: +50 💰 +1 💎 ყოველდღე.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)
local GamePassService = require(Services.GamePassService)

local DailyRewardService = {}

local function status(player: Player, data)
	local today = EconomyConfig.DayId()
	local d = data.Daily
	local canClaim = d.LastClaimDay ~= today
	local streak = d.Streak
	if d.LastClaimDay < today - 1 then
		streak = 0 -- გამოტოვებული დღე
	end
	local nextIndex = if canClaim then (streak % #EconomyConfig.DailyRewards) + 1 else ((streak - 1) % #EconomyConfig.DailyRewards) + 1
	return canClaim, streak, nextIndex
end

function DailyRewardService.Init()
	RemoteService.Get("ClaimDaily").OnServerInvoke = function(player)
		local data = DataService.Get(player)
		if not data or not RemoteService.RateLimit(player, "Daily", 1) then
			return { Ok = false, Message = "Try again." }
		end
		local canClaim, streak, index = status(player, data)
		if not canClaim then
			return { Ok = false, Message = "Come back tomorrow! ⏰" }
		end
		local reward = EconomyConfig.DailyRewards[index]
		data.Daily.Streak = streak + 1
		data.Daily.LastClaimDay = EconomyConfig.DayId()
		local coins, gems = reward.Coins or 0, reward.Gems or 0
		local text = string.format("🎁 Day %d: %s", index, if gems > 0 then ("+" .. gems .. " 💎") else ("+" .. coins .. " 💰"))
		if GamePassService.Owns(player, "VIP") and data.Daily.VIPLastDay ~= data.Daily.LastClaimDay then
			data.Daily.VIPLastDay = data.Daily.LastClaimDay
			coins += EconomyConfig.VIPDailyBonus.Coins
			gems += EconomyConfig.VIPDailyBonus.Gems
			text ..= string.format("  👑 VIP +%d 💰 +%d 💎", EconomyConfig.VIPDailyBonus.Coins, EconomyConfig.VIPDailyBonus.Gems)
		end
		EconomyService.AddCurrency(player, coins, gems)
		return { Ok = true, Message = text }
	end

	table.insert(DataService.SnapshotExtras, function(player, data, snap)
		local canClaim, streak, index = status(player, data)
		snap.Daily = {
			CanClaim = canClaim,
			Streak = streak,
			Index = index,
			Rewards = EconomyConfig.DailyRewards,
			ResetsIn = EconomyConfig.SecondsUntilNextDay(),
			VIPBonus = EconomyConfig.VIPDailyBonus,
		}
	end)
end

return DailyRewardService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "DataService", "ModuleScript", [=[
--[[
	DataService — Chess VS Checkers!
	💾 მოთამაშის პროგრესის შენახვა DataStoreService-ით — უსაფრთხოდ:
	  • ყველა ოპერაცია pcall-ით, 4 მცდელობა (1, 2, 4, 8 წამის ლოდინით)
	  • UpdateAsync (არა SetAsync) — მონაცემები არ იკარგება
	  • Session Lock: თუ მოთამაშე სხვა სერვერზე გადავიდა, ძველი სერვერი ჯერ ინახავს
	  • Autosave ყოველ 120 წამში + გასვლისას + სერვერის დახურვისას (BindToClose)
	  • ახალი ველები ავტომატურად ემატება ძველ შენახულ მონაცემებს (Reconcile)
	  • Studio-ში API Access-ის გარეშე: თამაში მუშაობს, მაგრამ არ ინახავს (გაფრთხილებით)

	API: Get(player) · WaitFor(player) · Changed(player) · Loaded სიგნალი · Snapshot(player)
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local ShopCatalog = require(Shared.Config.ShopCatalog)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)

local DataService = {}
DataService.Loaded = Signal.new() -- (player, data)
DataService.BeforeSave = Signal.new() -- (player, data)

-- სხვა სერვისები აყენებენ (snapshot-ის დასამატებლად)
DataService.PassProvider = function(_player)
	return {}
end
DataService.SnapshotExtras = {} -- { function(player, data, snap) }

local SAVE_EVERY = 120
local LOCK_TIMEOUT = 30 * 60
local JOB_ID = if game.JobId ~= "" then game.JobId else ("studio-" .. HttpService:GenerateGUID(false))

DataService.Template = {
	Version = 1,
	Coins = 300, -- 💰 საწყისი ფული
	Gems = 0,
	XP = 0,
	Level = 1,
	Trophies = 0,
	Stats = {
		MatchesPlayed = 0, Wins = 0, Losses = 0, Draws = 0, ChessWins = 0, CheckersWins = 0,
		BotWins = { Easy = 0, Medium = 0, Hard = 0, Expert = 0 },
		Bonks = 0, ShieldsCracked = 0, BestCombo = 0, Promotions = 0, Crowns = 0, AbilitiesUsed = 0,
		WinStreak = 0, BestWinStreak = 0, Breakthroughs = 0,
	},
	Season = { Id = 1, XP = 0, Tier = 0 }, -- 🎟️ Season Pass
	Achievements = {}, -- 🏅 [id] = true (მიღებული)
	Owned = { ChessSkins = {}, CheckerSkins = {}, Boards = {}, BonkEffects = {}, Emotes = {}, Dances = {}, Titles = {}, Abilities = {} },
	Equipped = { ChessSkin = "Classic", CheckerSkin = "Classic", Board = "ClassicWood", BonkEffect = "Stars", Dance = "Spin", Title = "Rookie" },
	Loadout = { Chess = { "RoyalGuard", "CastleSwap", "Reinforcements", "GrandTactic" }, Checkers = { "Dash", "StackUp", "BounceBack", "KingMe" } },
	Boosters = { EnergyDrink = 0, BonusShield = 0, Undo = 5, Hint = 5 }, -- 💡 5 მინიშნება + ↩️ 5 Undo თავიდანვე
	Daily = { LastClaimDay = 0, Streak = 0, VIPLastDay = 0 },
	Quests = { Day = 0, List = {}, WeekId = 0, Weekly = { Progress = 0, Claimed = false } },
	Faction = { WeekId = 0, Team = "", RewardCheckedWeek = 0 },
	RedeemedCodes = {},
	BotDaily = { Day = 0, Wins = 0 },
	FirstWinDay = 0,
	ExpertUnlocked = false,
	TutorialDone = false,
	GroupRewardClaimed = false,
	Settings = { Music = 0.5, SFX = 0.8, Assist = true, ReducedMotion = false, LowGraphics = false },
	CreatedAt = 0,
	LastSeen = 0,
}

local profiles = {} -- [player] = { Data, Key, Loaded, Saving, CanSave }
local store = nil
local loadedSignals = {}

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function deepCopy(t)
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, v in t do
		c[k] = deepCopy(v)
	end
	return c
end

-- ახალი ველები შაბლონიდან (არსებულს არ ცვლის)
local function reconcile(data, template)
	for k, v in template do
		if data[k] == nil then
			data[k] = deepCopy(v)
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil and #v == 0 then
			reconcile(data[k], v)
		end
	end
end

local function retry(label: string, fn)
	local delay = 1
	for attempt = 1, 4 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(string.format("[DataService] %s failed (attempt %d): %s", label, attempt, tostring(result)))
		if attempt < 4 then
			task.wait(delay)
			delay *= 2
		end
	end
	return false, nil
end

local function keyFor(player: Player): string
	return "Player_" .. player.UserId
end

---------------------------------------------------------------------------
-- ჩატვირთვა
---------------------------------------------------------------------------
local function load(player: Player)
	local profile = { Data = nil, Key = keyFor(player), Loaded = false, CanSave = store ~= nil, Dirty = false }
	profiles[player] = profile

	local data = nil
	if store then
		for lockAttempt = 1, 6 do
			local blocked = false
			local ok, result = retry("Load", function()
				return store:UpdateAsync(profile.Key, function(old)
					old = old or { Data = nil, Lock = nil }
					local lock = old.Lock
					if lock and lock.JobId ~= JOB_ID and os.time() - (lock.Time or 0) < LOCK_TIMEOUT and lockAttempt < 6 then
						blocked = true
						return nil -- არ ვცვლით, ველოდებით
					end
					old.Lock = { JobId = JOB_ID, Time = os.time() }
					return old
				end)
			end)
			if not ok then
				profile.CanSave = false
				RemoteService.Notify(player, "⚠️ Couldn't load your progress — it won't be saved this session.", "Error", 8)
				break
			end
			if blocked then
				task.wait(5) -- სხვა სერვერი ჯერ ინახავს
			else
				data = result and result.Data or nil
				break
			end
		end
	else
		RemoteService.Notify(player, "⚠️ Saving is off (Studio: enable API Services).", "Warning", 6)
	end

	if not player.Parent then
		return
	end
	if type(data) ~= "table" then
		data = deepCopy(DataService.Template)
		data.CreatedAt = os.time()
	end
	reconcile(data, DataService.Template)
	-- 🎁 საწყისი პაკეტი ძველ მოთამაშეებსაც (ერთხელ): 5 Hint, 5 Undo, მინ. 300 მონეტა
	if not data.StarterPackV2 then
		data.StarterPackV2 = true
		data.Boosters = data.Boosters or {}
		data.Boosters.Hint = math.max(data.Boosters.Hint or 0, 5)
		data.Boosters.Undo = math.max(data.Boosters.Undo or 0, 5)
		data.Coins = math.max(data.Coins or 0, 300)
	end
	data.LastSeen = os.time()
	profile.Data = data
	profile.Loaded = true

	player:SetAttribute("ExpertUnlocked", data.ExpertUnlocked == true)
	DataService.Loaded:Fire(player, data)
	if loadedSignals[player] then
		loadedSignals[player]:Fire(data)
	end
	DataService.Changed(player)
end

---------------------------------------------------------------------------
-- შენახვა
---------------------------------------------------------------------------
local function save(player: Player, release: boolean)
	local profile = profiles[player]
	if not profile or not profile.Loaded or not profile.CanSave or not store then
		return false
	end
	if profile.Saving then
		-- ველოდებით წინა შენახვას
		local t0 = os.clock()
		while profile.Saving and os.clock() - t0 < 15 do
			task.wait(0.2)
		end
	end
	profile.Saving = true
	DataService.BeforeSave:Fire(player, profile.Data)
	profile.Data.LastSeen = os.time()
	local snapshot = deepCopy(profile.Data)
	local ok = retry("Save", function()
		store:UpdateAsync(profile.Key, function(old)
			old = old or {}
			if old.Lock and old.Lock.JobId ~= JOB_ID and os.time() - (old.Lock.Time or 0) < LOCK_TIMEOUT then
				-- სხვა სერვერმა აიღო — არ გადავაწერთ
				return nil
			end
			old.Data = snapshot
			old.Lock = if release then nil else { JobId = JOB_ID, Time = os.time() }
			return old
		end)
	end)
	profile.Saving = false
	return ok
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function DataService.Get(player: Player)
	local p = profiles[player]
	return p and p.Loaded and p.Data or nil
end

function DataService.WaitFor(player: Player, timeout: number?)
	local data = DataService.Get(player)
	if data then
		return data
	end
	local t0 = os.clock()
	while player.Parent and os.clock() - t0 < (timeout or 30) do
		data = DataService.Get(player)
		if data then
			return data
		end
		task.wait(0.2)
	end
	return nil
end

function DataService.IsSaving(player: Player): boolean
	local p = profiles[player]
	return p ~= nil and p.CanSave
end

-- კლიენტისთვის უსაფრთხო ასლი
function DataService.Snapshot(player: Player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	local passes = DataService.PassProvider(player) or {}
	local ownedCtx = {
		Owned = data.Owned,
		Passes = passes,
		Level = data.Level,
		Trophies = data.Trophies,
		Stats = data.Stats,
		Group = data.GroupRewardClaimed,
	}
	local owned = ShopCatalog.OwnedFor(ownedCtx)
	if data.Owned.Titles.FactionChampion then
		owned.Titles.FactionChampion = true
	end
	local rank, nextRank = EconomyConfig.RankFor(data.Trophies)
	local today = EconomyConfig.DayId()
	local snap = {
		UserId = player.UserId,
		Coins = data.Coins,
		Gems = data.Gems,
		XP = data.XP,
		Level = data.Level,
		XPNeeded = EconomyConfig.XPForLevel(data.Level),
		Trophies = data.Trophies,
		Rank = { Name = rank.Name, Emoji = rank.Emoji, Next = nextRank and nextRank.Min or nil, NextName = nextRank and nextRank.Name or nil },
		Stats = deepCopy(data.Stats),
		Owned = owned,
		Equipped = deepCopy(data.Equipped),
		Loadout = deepCopy(data.Loadout),
		Boosters = deepCopy(data.Boosters),
		Passes = deepCopy(passes),
		Settings = deepCopy(data.Settings),
		TutorialDone = data.TutorialDone,
		ExpertUnlocked = data.ExpertUnlocked,
		FirstWinAvailable = data.FirstWinDay ~= today,
		GroupId = GameConfig.GroupId,
		GroupRewardClaimed = data.GroupRewardClaimed,
		Saving = DataService.IsSaving(player),
	}
	for _, fn in DataService.SnapshotExtras do
		local ok, err = pcall(fn, player, data, snap)
		if not ok then
			warn("[DataService] snapshot extra: " .. tostring(err))
		end
	end
	return snap
end

-- ცვლილების შემდეგ: კლიენტს ახალი მონაცემები (ერთ კადრში ერთხელ)
local pendingPush = {}
function DataService.Changed(player: Player)
	local p = profiles[player]
	if p then
		p.Dirty = true
	end
	if pendingPush[player] then
		return
	end
	pendingPush[player] = true
	task.defer(function()
		pendingPush[player] = nil
		if player.Parent and DataService.Get(player) then
			local snap = DataService.Snapshot(player)
			RemoteService.Get("ProfileUpdated"):FireClient(player, snap)
		end
	end)
end

function DataService.OnLoaded(player: Player, fn)
	local data = DataService.Get(player)
	if data then
		task.spawn(fn, data)
		return
	end
	loadedSignals[player] = loadedSignals[player] or Signal.new()
	loadedSignals[player]:Once(fn)
end

function DataService.Save(player: Player)
	return save(player, false)
end

---------------------------------------------------------------------------
-- Init
---------------------------------------------------------------------------
function DataService.Init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(GameConfig.DataStoreName)
	end)
	if ok then
		store = result
		-- Studio-ში API Access-ის შემოწმება
		if RunService:IsStudio() then
			local testOk = pcall(function()
				store:GetAsync("__ping")
			end)
			if not testOk then
				warn("[DataService] Studio has no DataStore access → progress will NOT be saved. Game Settings → Security → Enable Studio Access to API Services.")
				store = nil
			end
		end
	else
		warn("[DataService] DataStore unavailable: " .. tostring(result))
	end

	RemoteService.Get("GetProfile").OnServerInvoke = function(player)
		DataService.WaitFor(player, 15)
		return DataService.Snapshot(player)
	end

	RemoteService.Get("SaveSettings").OnServerEvent:Connect(function(player, settings)
		local data = DataService.Get(player)
		if not data or type(settings) ~= "table" or not RemoteService.RateLimit(player, "Settings", 1) then
			return
		end
		local s = data.Settings
		if type(settings.Music) == "number" then
			s.Music = math.clamp(settings.Music, 0, 1)
		end
		if type(settings.SFX) == "number" then
			s.SFX = math.clamp(settings.SFX, 0, 1)
		end
		for _, key in { "Assist", "ReducedMotion", "LowGraphics" } do
			if type(settings[key]) == "boolean" then
				s[key] = settings[key]
			end
		end
	end)

	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		save(player, true)
		profiles[player] = nil
		loadedSignals[player] = nil
		pendingPush[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(SAVE_EVERY)
			for player, p in profiles do
				if p.Loaded and p.Dirty and player.Parent then
					p.Dirty = false
					task.spawn(save, player, false)
				end
			end
		end
	end)

	game:BindToClose(function()
		local remaining = 0
		for player in profiles do
			remaining += 1
			task.spawn(function()
				save(player, true)
				remaining -= 1
			end)
		end
		local t0 = os.clock()
		while remaining > 0 and os.clock() - t0 < 25 do
			task.wait(0.2)
		end
	end)
end

-- ⚡ უნარების Loadout ვალიდაცია
function DataService.ValidLoadout(player: Player, side: string, loadout)
	local snap = DataService.Snapshot(player)
	if not snap or not AbilityConfig.IsValidLoadout(side, loadout) then
		return false
	end
	for _, id in loadout do
		if not snap.Owned.Abilities[id] then
			return false
		end
	end
	return true
end

return DataService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "EconomyService", "ModuleScript", [=[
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
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "FactionService", "ModuleScript", [=[
--[[
	FactionService — Chess VS Checkers!
	⚔️ Faction War: ყოველ კვირას მოთამაშე ირჩევს Team Chess ან Team Checkers.
	  • ყველა სერვერის მოგებები ერთად ითვლება (DataStore, ყოველ 60 წამში)
	  • ორშაბათს გამარჯვებული გუნდის წევრები იღებენ 5 💎 + ტიტულს „Faction Champion“
	  • ლობიში „⚔️ FACTION WAR“ დაფა აჩვენებს ანგარიშს
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local FactionService = {}

local store = nil
local pending = { Chess = 0, Checkers = 0 }
local totals = { Week = 0, Chess = 0, Checkers = 0 }
local weekCache = {} -- [weekId] = { Chess, Checkers }

local function weekKey(week: number): string
	return "W" .. week
end

local function readWeek(week: number)
	if weekCache[week] then
		return weekCache[week]
	end
	if not store then
		return nil
	end
	local ok, data = pcall(function()
		return store:GetAsync(weekKey(week))
	end)
	if ok then
		local value = data or { Chess = 0, Checkers = 0 }
		if week < EconomyConfig.WeekId() then
			weekCache[week] = value
		end
		return value
	end
	return nil
end

local function flush()
	local week = EconomyConfig.WeekId()
	local add = pending
	pending = { Chess = 0, Checkers = 0 }
	if store and (add.Chess > 0 or add.Checkers > 0) then
		local ok = pcall(function()
			store:UpdateAsync(weekKey(week), function(old)
				old = old or { Chess = 0, Checkers = 0 }
				old.Chess += add.Chess
				old.Checkers += add.Checkers
				return old
			end)
		end)
		if not ok then
			pending.Chess += add.Chess
			pending.Checkers += add.Checkers
		end
	end
	local current = readWeek(week)
	if current then
		totals = { Week = week, Chess = current.Chess + pending.Chess, Checkers = current.Checkers + pending.Checkers }
	else
		totals.Week = week
	end
end

local function updateBoard()
	local lobby = workspace:FindFirstChild("Lobby")
	local lb = lobby and lobby:FindFirstChild("Leaderboards")
	local board = lb and lb:FindFirstChild("FactionWar")
	local gui = board and board:FindFirstChild("Gui")
	local list = gui and gui:FindFirstChild("List")
	if not list then
		return
	end
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local total = math.max(1, totals.Chess + totals.Checkers)
	local line = Instance.new("TextLabel")
	line.BackgroundTransparency = 1
	line.Size = UDim2.new(1, 0, 0, 60)
	line.Font = Enum.Font.GothamBlack
	line.TextScaled = true
	line.TextColor3 = Color3.new(1, 1, 1)
	line.Text = string.format("👑 %d  (%d%%)   VS   (%d%%)  %d ", totals.Chess, math.floor(totals.Chess / total * 100 + 0.5),
		math.floor(totals.Checkers / total * 100 + 0.5), totals.Checkers)
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(21, 21, 21)
	s.Parent = line
	line.Parent = list
	local hours = math.floor(EconomyConfig.SecondsUntilNextWeek() / 3600)
	local sub = line:Clone()
	sub.Size = UDim2.new(1, 0, 0, 34)
	sub.Font = Enum.Font.GothamBold
	sub.Text = string.format("Ends in %dd %dh · Pick your team in ⚔️ FACTION", hours // 24, hours % 24)
	sub.Parent = list
end

local function broadcast()
	RemoteService.Get("FactionStatus"):FireAllClients({ Week = totals.Week, Chess = totals.Chess, Checkers = totals.Checkers, EndsIn = EconomyConfig.SecondsUntilNextWeek() })
	updateBoard()
end

-- 🏆 წინა კვირის ჯილდო
local function checkReward(player: Player, data)
	local f = data.Faction
	local week = EconomyConfig.WeekId()
	if f.Team ~= "" and f.WeekId < week and f.RewardCheckedWeek ~= f.WeekId then
		local result = readWeek(f.WeekId)
		if result then
			f.RewardCheckedWeek = f.WeekId
			local winner = if result.Chess > result.Checkers then "Chess" elseif result.Checkers > result.Chess then "Checkers" else nil
			if winner and winner == f.Team then
				data.Owned.Titles.FactionChampion = true
				EconomyService.AddCurrency(player, 0, EconomyConfig.FactionWinReward.Gems)
				RemoteService.Notify(player, "⚔️ Your team won last week's Faction War! +" .. EconomyConfig.FactionWinReward.Gems .. " 💎 + title Faction Champion!", "Reward", 8)
			end
			DataService.Changed(player)
		end
	end
end

function FactionService.Init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("CvC_Faction_v1")
	end)
	if ok then
		store = result
	end

	DataService.Loaded:Connect(function(player, data)
		task.spawn(checkReward, player, data)
		task.delay(3, function()
			if player.Parent then
				RemoteService.Get("FactionStatus"):FireClient(player, { Week = totals.Week, Chess = totals.Chess, Checkers = totals.Checkers, EndsIn = EconomyConfig.SecondsUntilNextWeek() })
			end
		end)
	end)

	RemoteService.Get("ChooseFaction").OnServerInvoke = function(player, team)
		local data = DataService.Get(player)
		if not data or (team ~= "Chess" and team ~= "Checkers") or not RemoteService.RateLimit(player, "Faction", 1) then
			return { Ok = false, Message = "Try again." }
		end
		local week = EconomyConfig.WeekId()
		if data.Faction.WeekId == week and data.Faction.Team ~= "" then
			return { Ok = false, Message = "You already picked a team this week!" }
		end
		checkReward(player, data)
		data.Faction.WeekId = week
		data.Faction.Team = team
		player:SetAttribute("Faction", team)
		DataService.Changed(player)
		return { Ok = true, Message = if team == "Chess" then "👑 You joined TEAM CHESS!" else "You joined TEAM CHECKERS!" }
	end

	-- მოგება ითვლება გუნდისთვის (ბოტზე — მხოლოდ Hard / Expert)
	EconomyService.MatchRewarded:Connect(function(player, info)
		local data = DataService.Get(player)
		if not data or info.Result ~= "Win" or info.Short then
			return
		end
		if info.Mode == "Bot" and info.BotLevel ~= "Hard" and info.BotLevel ~= "Expert" then
			return
		end
		local f = data.Faction
		if f.WeekId == EconomyConfig.WeekId() and (f.Team == "Chess" or f.Team == "Checkers") then
			pending[f.Team] += 1
			totals[f.Team] += 1
		end
	end)

	table.insert(DataService.SnapshotExtras, function(player, data, snap)
		local week = EconomyConfig.WeekId()
		local team = if data.Faction.WeekId == week then data.Faction.Team else ""
		player:SetAttribute("Faction", team)
		snap.Faction = {
			Team = team,
			CanChoose = team == "",
			Week = week,
			Totals = { Chess = totals.Chess, Checkers = totals.Checkers },
			EndsIn = EconomyConfig.SecondsUntilNextWeek(),
			Reward = EconomyConfig.FactionWinReward.Gems,
		}
	end)

	task.spawn(function()
		while true do
			pcall(flush)
			pcall(broadcast)
			task.wait(60)
		end
	end)
	game:BindToClose(function()
		pcall(flush)
	end)
end

function FactionService.GetTotals()
	return totals
end

return FactionService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "GamePassService", "ModuleScript", [=[
--[[
	GamePassService — Chess VS Checkers!
	💳 Game Pass-ები (MarketplaceService):
	  • შესვლისას ამოწმებს რომელი Pass აქვს მოთამაშეს (UserOwnsGamePassAsync, pcall)
	  • თამაშში ყიდვისას მაშინვე რთავს (PromptGamePassPurchaseFinished)
	  • ატრიბუტები "Pass_VIP", "Pass_DoubleCoins"... (კლიენტიც ხედავს)
	ID-ები: ReplicatedStorage → Shared → Config → GamePassConfig
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GamePassConfig = require(Shared.Config.GamePassConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)

local GamePassService = {}
GamePassService.PassGranted = Signal.new() -- (player, key)

local owned = {} -- [player] = { [key] = true }

-- 🛠️ ადმინის მიერ გაცემული Pass-ები (ცალკე DataStore — მოქმედებს offline მოთამაშეზეც)
local DataStoreService = game:GetService("DataStoreService")
local grantStore = nil
pcall(function()
	grantStore = DataStoreService:GetDataStore("CvC_PassGrants_v1")
end)

local function isAdmin(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if table.find(GameConfig.AdminUserIds or {}, player.UserId) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User then
		return player.UserId == game.CreatorId
	elseif game.CreatorType == Enum.CreatorType.Group then
		local ok, rank = pcall(function()
			return player:GetRankInGroup(game.CreatorId)
		end)
		return ok and rank == 255
	end
	return false
end

local function loadGrants(userId: number): { [string]: boolean }
	if not grantStore then
		return {}
	end
	local ok, data = pcall(function()
		return grantStore:GetAsync("u_" .. userId)
	end)
	return if ok and type(data) == "table" then data else {}
end

local THANKS = {
	VIP = "👑 Welcome to the VIP Club! +20% Coins, VIP Lounge & golden nameplate!",
	DoubleCoins = "💰 Double Coins activated! Every reward is now x2!",
	EmoteParty = "🎉 8 party emotes unlocked! Use them in your next match!",
	RoyalSkins = "💎 Royal Skins unlocked! Equip them in 🎒 Items.",
	PartyHost = "🎊 You can now host Party tables! Open ▶ PLAY → 🎉 PARTY.",
}

local function keyForId(id: number): string?
	for key, def in GamePassConfig do
		if type(def) == "table" and def.Id == id and id ~= 0 then
			return key
		end
	end
	return nil
end

local function setOwned(player: Player, key: string, isNew: boolean)
	owned[player] = owned[player] or {}
	if owned[player][key] then
		return
	end
	owned[player][key] = true
	player:SetAttribute("Pass_" .. key, true)
	GamePassService.PassGranted:Fire(player, key)
	DataService.Changed(player)
	if isNew then
		RemoteService.Notify(player, THANKS[key] or "Thank you for your purchase! 💖", "Success", 6)
	end
end

local function check(player: Player)
	owned[player] = owned[player] or {}
	local admin = isAdmin(player)
	player:SetAttribute("IsAdmin", admin)
	-- 👑 შემქმნელს / ადმინს ყველა Pass აქვს
	local grantAll = admin or (RunService:IsStudio() and GameConfig.StudioGrantAllPasses)
	for key, on in loadGrants(player.UserId) do
		if on and GamePassConfig[key] then
			setOwned(player, key, false)
		end
	end
	for key, def in GamePassConfig do
		if type(def) == "table" then
			if grantAll then
				setOwned(player, key, false)
			elseif def.Id and def.Id ~= 0 then
				local ok, has = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(player.UserId, def.Id)
				end)
				if ok and has then
					setOwned(player, key, false)
				end
			end
		end
	end
end

function GamePassService.Owns(player: Player, key: string): boolean
	return owned[player] ~= nil and owned[player][key] == true
end

function GamePassService.GetOwned(player: Player)
	return owned[player] or {}
end

function GamePassService.Init()
	DataService.PassProvider = function(player)
		return table.clone(owned[player] or {})
	end

	Players.PlayerAdded:Connect(check)
	for _, p in Players:GetPlayers() do
		task.spawn(check, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
	end)

	-- 👑 VIP Lounge
	local LobbyBuilder = require(Services.LobbyBuilder)
	RemoteService.Get("LobbyAction").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Lobby", 1) then
			return
		end
		local char = player.Character
		if not char then
			return
		end
		if payload.Action == "VIPLounge" then
			if GamePassService.Owns(player, "VIP") then
				char:PivotTo(LobbyBuilder.GetLoungeCFrame())
			else
				RemoteService.Notify(player, "👑 The VIP Lounge is for VIP Club members!", "Error", 3)
			end
		elseif payload.Action == "LeaveLounge" then
			char:PivotTo(LobbyBuilder.GetSpawnCFrame())
		end
	end)

	-- 🛠️ ადმინ პანელი: Pass-ის მიცემა / წართმევა მოთამაშისთვის (სახელით)
	RemoteService.Get("AdminAction").OnServerInvoke = function(player, payload)
		if not isAdmin(player) then
			return { Ok = false, Message = "Admins only." }
		end
		if type(payload) ~= "table" or type(payload.Target) ~= "string" or type(payload.Pass) ~= "string" then
			return { Ok = false, Message = "Bad request." }
		end
		local name = string.gsub(payload.Target, "^%s*@?(.-)%s*$", "%1")
		if name == "" then
			return { Ok = false, Message = "Type a username." }
		end
		local keys = {}
		if payload.Pass == "ALL" then
			for key, def in GamePassConfig do
				if type(def) == "table" then
					table.insert(keys, key)
				end
			end
		elseif type(GamePassConfig[payload.Pass]) == "table" then
			keys = { payload.Pass }
		else
			return { Ok = false, Message = "Unknown pass." }
		end
		local grant = payload.Action ~= "Revoke"
		-- მოთამაშის პოვნა: ჯერ სერვერზე, მერე Roblox-ში სახელით
		local target: Player? = nil
		for _, p in Players:GetPlayers() do
			if string.lower(p.Name) == string.lower(name) or string.lower(p.DisplayName) == string.lower(name) then
				target = p
				break
			end
		end
		local userId = target and target.UserId
		if not userId then
			local ok, id = pcall(function()
				return Players:GetUserIdFromNameAsync(name)
			end)
			if not ok or not id then
				return { Ok = false, Message = "Player \"" .. name .. "\" not found." }
			end
			userId = id
		end
		if grantStore then
			local ok = pcall(function()
				grantStore:UpdateAsync("u_" .. userId, function(old)
					old = if type(old) == "table" then old else {}
					for _, key in keys do
						old[key] = if grant then true else nil
					end
					return old
				end)
			end)
			if not ok then
				return { Ok = false, Message = "Could not save (enable API Services in Game Settings)." }
			end
		end
		if target then
			for _, key in keys do
				if grant then
					setOwned(target, key, false)
					RemoteService.Notify(target, "🎁 You received: " .. (GamePassConfig[key].Name or key) .. "!", "Success", 5)
				elseif owned[target] and owned[target][key] then
					owned[target][key] = nil
					target:SetAttribute("Pass_" .. key, false)
					DataService.Changed(target)
				end
			end
		end
		local what = if payload.Pass == "ALL" then "all passes" else (GamePassConfig[payload.Pass].Name or payload.Pass)
		return { Ok = true, Message = (if grant then "✅ Gave " else "🗑️ Removed ") .. what .. (if grant then " to " else " from ") .. name .. (if target then "" else " (applies next time they join)") }
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		local key = keyForId(passId)
		if key then
			setOwned(player, key, true)
		end
	end)
end

return GamePassService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "LeaderboardService", "ModuleScript", [=[
--[[
	LeaderboardService — Chess VS Checkers!
	🏆 გლობალური ლიდერბორდები (OrderedDataStore): TOP WINS · TOP TROPHIES · BEST COMBO
	ლობიში დაფები ახლდება ყოველ 2 წუთში. მოთამაშის შედეგები იწერება შენახვისას.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local Services = script.Parent
local DataService = require(Services.DataService)

local LeaderboardService = {}

local BOARDS = {
	{ Board = "TopWins", Store = "CvC_LB_Wins_v1", Value = function(d) return d.Stats.Wins end, Icon = "🏆" },
	{ Board = "TopTrophies", Store = "CvC_LB_Trophies_v1", Value = function(d) return d.Trophies end, Icon = "🏅" },
	{ Board = "BestCombo", Store = "CvC_LB_Combo_v1", Value = function(d) return d.Stats.BestCombo end, Icon = "🔥" },
}

local stores = {}
local nameCache = {}
local lastWritten = {} -- [player] = { [store] = value }

local function nameOf(userId: number): string
	if nameCache[userId] then
		return nameCache[userId]
	end
	local p = Players:GetPlayerByUserId(userId)
	if p then
		nameCache[userId] = p.DisplayName
		return p.DisplayName
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	nameCache[userId] = if ok then name else ("Player " .. userId)
	return nameCache[userId]
end

local function write(player: Player, data)
	lastWritten[player] = lastWritten[player] or {}
	for _, b in BOARDS do
		local store = stores[b.Store]
		local value = math.floor(b.Value(data) or 0)
		if store and value > 0 and lastWritten[player][b.Store] ~= value then
			local ok = pcall(function()
				store:SetAsync(tostring(player.UserId), value)
			end)
			if ok then
				lastWritten[player][b.Store] = value
			end
		end
	end
end

local function refreshBoard(def)
	local store = stores[def.Store]
	local lobby = workspace:FindFirstChild("Lobby")
	local lb = lobby and lobby:FindFirstChild("Leaderboards")
	local board = lb and lb:FindFirstChild(def.Board)
	local list = board and board:FindFirstChild("Gui") and board.Gui:FindFirstChild("List")
	if not store or not list then
		return
	end
	local ok, pages = pcall(function()
		return store:GetSortedAsync(false, 10)
	end)
	if not ok then
		return
	end
	local entries = pages:GetCurrentPage()
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	if #entries == 0 then
		local empty = Instance.new("TextLabel")
		empty.BackgroundTransparency = 1
		empty.Size = UDim2.new(1, 0, 0, 34)
		empty.Font = Enum.Font.GothamBold
		empty.TextScaled = true
		empty.TextColor3 = Color3.fromRGB(192, 192, 192)
		empty.Text = "Be the first one here!"
		empty.Parent = list
		return
	end
	local medals = { "🥇", "🥈", "🥉" }
	for rank, e in entries do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = if rank % 2 == 0 then Color3.fromRGB(42, 42, 42) else Color3.fromRGB(32, 32, 32)
		row.BackgroundTransparency = 0.2
		row.LayoutOrder = rank
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = row
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.new(0.72, -10, 1, -4)
		name.Position = UDim2.new(0, 10, 0, 2)
		name.Font = Enum.Font.GothamBold
		name.TextScaled = true
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextColor3 = if rank <= 3 then Color3.fromRGB(219, 219, 219) else Color3.new(1, 1, 1)
		name.Text = (medals[rank] or ("#" .. rank)) .. "  " .. nameOf(tonumber(e.key) or 0)
		name.Parent = row
		local value = name:Clone()
		value.Size = UDim2.new(0.28, -10, 1, -4)
		value.Position = UDim2.new(0.72, 0, 0, 2)
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Text = tostring(e.value) .. " " .. def.Icon
		value.Parent = row
		row.Parent = list
	end
end

function LeaderboardService.Init()
	for _, b in BOARDS do
		local ok, store = pcall(function()
			return DataStoreService:GetOrderedDataStore(b.Store)
		end)
		if ok then
			stores[b.Store] = store
		end
	end

	DataService.BeforeSave:Connect(function(player, data)
		task.spawn(write, player, data)
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastWritten[player] = nil
	end)

	task.spawn(function()
		task.wait(5)
		while true do
			for _, b in BOARDS do
				pcall(refreshBoard, b)
			end
			task.wait(120)
		end
	end)
end

return LeaderboardService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "LightingService", "ModuleScript", [=[
--[[
	LightingService — Chess VS Checkers!
	„ღამის არენის“ ატმოსფერო (ოქრო + ელექტრო-ლურჯი): Atmosphere, Bloom, SunRays, ColorCorrection, DepthOfField, Sky, Clouds.
]]

local Lighting = game:GetService("Lighting")

local LightingService = {}

local function ensure(className: string, parent: Instance, name: string?)
	local existing = parent:FindFirstChildOfClass(className)
	if existing then
		return existing
	end
	local obj = Instance.new(className)
	if name then
		obj.Name = name
	end
	obj.Parent = parent
	return obj
end

function LightingService.Init()
	-- Future განათება (თუ Studio-ს Properties-ში უკვე არ არის დაყენებული)
	pcall(function()
		(Lighting :: any).Technology = Enum.Technology.Future
	end)

	Lighting.Ambient = Color3.fromRGB(76, 72, 68)
	Lighting.OutdoorAmbient = Color3.fromRGB(125, 125, 128)
	Lighting.Brightness = 2.2
	Lighting.ClockTime = 14
	Lighting.GeographicLatitude = 24
	Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
	Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.85
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.35
	Lighting.ExposureCompensation = 0

	local atmosphere = ensure("Atmosphere", Lighting)
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.18
	atmosphere.Color = Color3.fromRGB(206, 202, 196)
	atmosphere.Decay = Color3.fromRGB(100, 100, 104)
	atmosphere.Glare = 0
	atmosphere.Haze = 1.2

	local sky = ensure("Sky", Lighting)
	sky.SunAngularSize = 16
	sky.MoonAngularSize = 9
	sky.StarCount = 3500
	sky.CelestialBodiesShown = true

	local bloom = ensure("BloomEffect", Lighting)
	bloom.Intensity = 0.15
	bloom.Size = 12
	bloom.Threshold = 2

	local rays = ensure("SunRaysEffect", Lighting)
	rays.Intensity = 0
	rays.Spread = 0.65

	local cc = ensure("ColorCorrectionEffect", Lighting)
	cc.Saturation = -0.15
	cc.Contrast = 0.1
	cc.Brightness = 0.02
	cc.TintColor = Color3.fromRGB(255, 255, 255)

	local dof = ensure("DepthOfFieldEffect", Lighting)
	dof.FarIntensity = 0.18
	dof.FocusDistance = 70
	dof.InFocusRadius = 90
	dof.NearIntensity = 0

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.55
		clouds.Color = Color3.fromRGB(235, 235, 235)
		clouds.Parent = terrain
	end
end

return LightingService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "LobbyBuilder", "ModuleScript", [=[
--[[
	LobbyBuilder — Chess VS Checkers!
	„The Grand Game Hall“ — მცურავი კუნძული, რომელიც მთლიანად კოდით იქმნება:
	  • გიგანტური ჭადრაკის დაფის იატაკი + ნეონის კიდე და ღობე
	  • ცენტრში შადრევანი, მის თავზე ტრიალებს ჰოლოგრამა-ლოგო, მეფე და დამკა
	  • 8 სათამაშო მაგიდა (სკამები, ნათურები, სტატუსის დაფა)
	  • ⚡ Quick Match პორტალი (ჩრდილოეთი), 🤖 Bot Arena — 4 კარი (სამხრეთი)
	  • 🛒 მაღაზია მცველი ქანდაკებებით (აღმოსავლეთი), 🏆 ლიდერბორდები (დასავლეთი)
	  • 🎁 Daily სკივრი, 🎟️ Codes დაფა, 🎈 Jump Pad-ები, ფანრები, მცურავი კუნძულები
	ასევე ქმნის „არენებს“ (Arena) — ცალკე პლატფორმებს Quick Match და Bot მატჩებისთვის.

	CollectionService თეგები (კლიენტი ანიმირებს): "Spin", "Bob", "JumpPad"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BotConfig = require(Shared.Config.BotConfig)
local PieceFactory = require(Shared.Visual.PieceFactory)

local LobbyBuilder = {}

local LOBBY = GameConfig.Lobby
local BOARD = GameConfig.Board
local M = Enum.Material

local C = {
	-- 🎨 კლასიკური: ქვა + ხე, სპილოს ძვალი და შავი; მცირე აქცენტები — მუქი ზღვისფერი და ღვინისფერი
	TileLight = Color3.fromRGB(214, 204, 186),
	TileDark = Color3.fromRGB(62, 50, 42),
	Marble = Color3.fromRGB(226, 220, 208),
	Gold = Color3.fromRGB(150, 118, 84), -- ხე / ბრინჯაო (ჩამქრალი)
	Indigo = Color3.fromRGB(30, 28, 28),
	Rock = Color3.fromRGB(88, 84, 80),
	RockDark = Color3.fromRGB(52, 50, 48),
	NeonPurple = Color3.fromRGB(40, 92, 98), -- მუქი ზღვისფერი აქცენტი
	NeonBlue = Color3.fromRGB(70, 96, 108),
	NeonPink = Color3.fromRGB(120, 36, 46), -- ღვინისფერი აქცენტი
	Chess = Color3.fromRGB(236, 228, 210), -- თეთრი სკამი
	Checkers = Color3.fromRGB(32, 28, 28), -- შავი სკამი
	Warm = Color3.fromRGB(255, 228, 190),
	Water = Color3.fromRGB(86, 128, 138),
}

---------------------------------------------------------------------------
-- 🏰 დამხმარეები
---------------------------------------------------------------------------
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

-- ვერტიკალური ცილინდრი: center = ცენტრის პოზიცია
local function cylinder(parent, name, height, diameter, center: CFrame, color, material)
	return part(parent, name, Vector3.new(height, diameter, diameter), center * UPRIGHT, color, material, Enum.PartType.Cylinder)
end

local function ballPart(parent, name, diameter, pos: Vector3, color, material)
	return part(parent, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function folder(parent: Instance, name: string)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function model(parent: Instance, name: string)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function noCollide(p: BasePart)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

local function light(p: BasePart, color: Color3, range: number, brightness: number)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Parent = p
	return l
end

local function sparkles(p: BasePart, color: Color3, rate: number, size: number?)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Rate = rate
	e.Lifetime = NumberRange.new(1.5, 3)
	e.Speed = NumberRange.new(0.5, 2)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, size or 0.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0.1)
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Parent = p
	e.Enabled = false -- ✂️ ნაპერწკლები გამორთულია (ზედმეტი)
	return e
end

local function gradient(parent: Instance, c1: Color3, c2: Color3, rotation: number?)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local function stroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local function label(parent: Instance, name: string, text: string, size: UDim2, pos: UDim2, font: Enum.Font?)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Size = size
	t.Position = pos
	t.Font = font or Enum.Font.GothamBlack
	t.Text = text
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Parent = parent
	return t
end

-- BillboardGui ორხაზიანი სათაურით (studs-ში)
local function billboard(adornee: BasePart, title: string, subtitle: string?, width: number, height: number, c1: Color3, c2: Color3, offsetY: number?)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Sign"
	bb.Size = UDim2.new(width, 0, height, 0)
	bb.StudsOffset = Vector3.new(0, offsetY or 0, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 260
	bb.AlwaysOnTop = false
	bb.Adornee = adornee
	bb.Parent = adornee
	local t = label(bb, "Title", title, UDim2.fromScale(1, if subtitle then 0.62 else 1), UDim2.fromScale(0, 0))
	gradient(t, c1, c2)
	stroke(t, Color3.fromRGB(21, 21, 21), 3)
	if subtitle then
		local s = label(bb, "Subtitle", subtitle, UDim2.fromScale(1, 0.34), UDim2.fromScale(0, 0.64), Enum.Font.GothamBold)
		stroke(s, Color3.fromRGB(21, 21, 21), 2)
	end
	return bb
end

local function prompt(parent: Instance, action: string, actionText: string, objectText: string, distance: number?)
	local p = Instance.new("ProximityPrompt")
	p.Name = "Prompt"
	p.ActionText = actionText
	p.ObjectText = objectText
	p.HoldDuration = 0
	p.MaxActivationDistance = distance or 12
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p:SetAttribute("Action", action)
	p.Parent = parent
	return p
end

local function tag(inst: Instance, tagName: string, attrs)
	CollectionService:AddTag(inst, tagName)
	if attrs then
		for k, v in attrs do
			inst:SetAttribute(k, v)
		end
	end
end

local function decorPiece(parent: Instance, kind: string, skin: string?, scale: number, cf: CFrame, stack: number?)
	local m = PieceFactory.Build(kind, skin, { Decor = true, Stack = stack or 1 })
	m:ScaleTo(scale)
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

-- ნეონის რგოლი სეგმენტებით (ცილინდრი ღრუ ვერ იქნება)
local function ring(parent: Instance, name: string, center: Vector3, radius: number, segments: number, thickness: number, height: number, color: Color3, material: Enum.Material?)
	local m = model(parent, name)
	local segLen = 2 * math.pi * radius / segments * 1.04
	for i = 0, segments - 1 do
		local a = (i + 0.5) / segments * math.pi * 2
		local pos = center + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
		local cf = CFrame.lookAt(pos, center)
		noCollide(part(m, "Seg", Vector3.new(segLen, height, thickness), cf, color, material or M.SmoothPlastic))
	end
	return m
end

---------------------------------------------------------------------------
-- 🏝️ კუნძული
---------------------------------------------------------------------------
local function buildIsland(lobby: Instance)
	local island = folder(lobby, "Island")
	local floor = folder(island, "Floor")
	local R = LOBBY.Radius
	local T = LOBBY.FloorTile
	local n = math.ceil(R / T)
	for gx = -n, n - 1 do
		for gz = -n, n - 1 do
			local cx, cz = gx * T + T / 2, gz * T + T / 2
			if math.sqrt(cx * cx + cz * cz) <= R - T * 0.45 then
				local dark = (gx + gz) % 2 == 0
				local tile = part(floor, "Tile", Vector3.new(T, 1, T), CFrame.new(cx, -0.5, cz),
					if dark then C.TileDark else C.TileLight, M.SmoothPlastic)
				tile.Reflectance = if dark then 0.08 else 0.02
			end
		end
	end

	-- ქვედა ფენა (ბრტყელი დისკო კიდეების შესავსებად)
	cylinder(island, "Slab", 3, R * 2 + 2, CFrame.new(0, -2.4, 0), C.Marble, M.SmoothPlastic)

	-- მცურავი კუნძულის კლდოვანი ქვედა მხარე
	local layers = {
		{ 8, 0.95, C.Rock }, { 10, 0.82, C.Rock }, { 12, 0.66, C.RockDark },
		{ 14, 0.48, C.RockDark }, { 14, 0.3, C.Rock }, { 12, 0.14, C.RockDark },
	}
	local y = -3.9
	for _, l in layers do
		local h = l[1]
		cylinder(island, "Rock", h, R * 2 * l[2], CFrame.new(0, y - h / 2, 0), l[3], M.Slate)
		y -= h - 1
	end
	-- მანათობელი კრისტალები ქვემოთ
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		local r = R * (0.35 + (i % 3) * 0.15)
		local c = if i % 2 == 0 then C.NeonPurple else C.NeonBlue
		local crystal = part(island, "Crystal", Vector3.new(4, 10, 4), CFrame.new(math.cos(a) * r, -18 - (i % 4) * 5, math.sin(a) * r)
			* CFrame.Angles(math.rad(180 + (i % 3) * 8), a, math.rad(12)), c, M.SmoothPlastic)
		noCollide(crystal)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Parent = crystal
	end

	-- კიდე: ნეონის რგოლი + დაბალი ღობე
	ring(island, "EdgeGlow", Vector3.new(0, 0.05, 0), R + 0.6, 96, 1.4, 0.3, C.NeonPurple)
	local fence = model(island, "Fence")
	local segs = 80
	local segLen = 2 * math.pi * (R + 1.5) / segs * 1.02
	for i = 0, segs - 1 do
		local a = (i + 0.5) / segs * math.pi * 2
		local pos = Vector3.new(math.cos(a) * (R + 1.5), 1.6, math.sin(a) * (R + 1.5))
		local cf = CFrame.lookAt(pos, Vector3.new(0, 1.6, 0))
		part(fence, "Rail", Vector3.new(segLen, 3.2, 1.2), cf, C.Marble, M.SmoothPlastic)
		noCollide(part(fence, "RailGlow", Vector3.new(segLen, 0.25, 1.3), cf * CFrame.new(0, 1.7, 0), C.NeonPink, M.SmoothPlastic))
	end

	-- 🌫️ ჰაერში მოფარფატე ნაპერწკლები
	local sparkleZone = noCollide(part(island, "SparkleZone", Vector3.new(R * 2, 40, R * 2), CFrame.new(0, 22, 0), C.Gold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	local e = sparkles(sparkleZone, Color3.fromRGB(227, 227, 227), 30, 0.45)
	e.Lifetime = NumberRange.new(5, 9)
	e.Speed = NumberRange.new(0.3, 1)
	e.Color = ColorSequence.new(Color3.fromRGB(227, 227, 227), Color3.fromRGB(191, 191, 191))
end

---------------------------------------------------------------------------
-- ⛲ ცენტრი: შადრევანი + ჰოლოგრამა
---------------------------------------------------------------------------
local function buildCenter(lobby: Instance)
	local center = folder(lobby, "Center")
	cylinder(center, "BasinOuter", 2.4, 34, CFrame.new(0, 1.2, 0), C.Marble, M.Marble)
	noCollide(cylinder(center, "BasinGlow", 0.3, 34.6, CFrame.new(0, 2.3, 0), C.NeonBlue, M.SmoothPlastic))
	local water = cylinder(center, "Water", 0.6, 30, CFrame.new(0, 2.1, 0), C.Water, M.Glass)
	water.Transparency = 0.35
	water.Reflectance = 0.2
	cylinder(center, "Pillar", 9, 4.5, CFrame.new(0, 6.5, 0), C.Marble, M.Marble)
	cylinder(center, "PillarGold", 0.8, 5.4, CFrame.new(0, 3, 0), C.Gold, M.SmoothPlastic)
	cylinder(center, "Bowl", 1.4, 14, CFrame.new(0, 11.4, 0), C.Marble, M.Marble)
	noCollide(cylinder(center, "BowlGlow", 0.3, 14.4, CFrame.new(0, 12.1, 0), C.Gold, M.SmoothPlastic))
	local spout = noCollide(part(center, "Spout", Vector3.new(1, 1, 1), CFrame.new(0, 12.6, 0), C.Water, M.Glass))
	spout.Transparency = 1
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spray.Color = ColorSequence.new(Color3.fromRGB(215, 215, 215))
	spray.LightEmission = 0.8
	spray.Rate = 60
	spray.Lifetime = NumberRange.new(1.2, 1.8)
	spray.Speed = NumberRange.new(10, 14)
	spray.SpreadAngle = Vector2.new(25, 25)
	spray.Acceleration = Vector3.new(0, -18, 0)
	spray.Size = NumberSequence.new(0.5, 0.15)
	spray.Transparency = NumberSequence.new(0.2, 1)
	spray.EmissionDirection = Enum.NormalId.Top
	spray.Parent = spout
	light(spout, C.NeonBlue, 30, 1.5)

	-- 🌀 ჰოლოგრამის რგოლები (კლიენტი ატრიალებს)
	local ring1 = ring(center, "HoloRing1", Vector3.new(0, 26, 0), 15, 36, 0.6, 0.6, C.NeonPurple)
	tag(ring1, "Spin", { SpinSpeed = 20 })
	local ring2 = ring(center, "HoloRing2", Vector3.new(0, 31, 0), 11, 28, 0.5, 0.5, C.NeonBlue)
	tag(ring2, "Spin", { SpinSpeed = -30 })

	-- 👑 გიგანტური მეფე და დამკა
	local king = decorPiece(center, "King", "Classic", 4, CFrame.new(-9, 16, 0))
	for _, p in king:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	tag(king, "Spin", { SpinSpeed = 35 })
	tag(king, "Bob", { BobHeight = 1.5, BobSpeed = 1.1 })
	local dame = decorPiece(center, "Dame", "Classic", 4.5, CFrame.new(9, 17, 0), 2)
	for _, p in dame:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	tag(dame, "Spin", { SpinSpeed = -35 })
	tag(dame, "Bob", { BobHeight = 1.5, BobSpeed = 1.3 })

	-- ✨ ლოგო-ჰოლოგრამა
	local anchor = noCollide(part(center, "HoloLogo", Vector3.new(1, 1, 1), CFrame.new(0, 36, 0), C.Gold, M.SmoothPlastic))
	anchor.Transparency = 1
	local bb = Instance.new("BillboardGui")
	bb.Name = "Logo"
	bb.Size = UDim2.new(34, 0, 15, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 600
	bb.Adornee = anchor
	bb.Parent = anchor
	local l1 = label(bb, "Chess", "CHESS", UDim2.fromScale(1, 0.38), UDim2.fromScale(0, 0))
	gradient(l1, Color3.fromRGB(255, 255, 255), Color3.fromRGB(155, 155, 155))
	stroke(l1, Color3.fromRGB(21, 21, 21), 4)
	local l2 = label(bb, "VS", "VS", UDim2.fromScale(0.3, 0.24), UDim2.fromScale(0.35, 0.37))
	gradient(l2, Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))
	stroke(l2, Color3.fromRGB(21, 21, 21), 4)
	local l3 = label(bb, "Checkers", "CHECKERS!", UDim2.fromScale(1, 0.38), UDim2.fromScale(0, 0.6))
	gradient(l3, Color3.fromRGB(240, 240, 240), Color3.fromRGB(125, 125, 125))
	stroke(l3, Color3.fromRGB(21, 21, 21), 4)
	tag(anchor, "Bob", { BobHeight = 1, BobSpeed = 0.8 })
	sparkles(anchor, Color3.fromRGB(228, 228, 228), 12, 0.8)
end

---------------------------------------------------------------------------
-- 💺 მაგიდა (ლობიც და არენაც)
-- tableCF: მაგიდის ცენტრი იატაკის დონეზე. ლოკალური +Z = ჭადრაკის სკამი, -Z = შაშის სკამი
---------------------------------------------------------------------------
local function chair(parent: Instance, side: string, cf: CFrame)
	local color = if side == "Chess" then C.Chess else C.Checkers
	local seat = Instance.new("Seat")
	seat.Name = side .. "Seat"
	seat.Size = Vector3.new(3, 0.6, 3)
	seat.CFrame = cf * CFrame.new(0, 1.7, 0)
	seat.Color = color
	seat.Material = M.SmoothPlastic
	seat.Anchored = true
	seat.TopSurface = Enum.SurfaceType.Smooth
	seat.BottomSurface = Enum.SurfaceType.Smooth
	seat:SetAttribute("Side", side)
	seat.Parent = parent
	-- საზურგე და ფეხები
	part(parent, "Back", Vector3.new(3, 3.2, 0.5), cf * CFrame.new(0, 3.4, 1.35), color, M.SmoothPlastic)
	noCollide(part(parent, "BackGlow", Vector3.new(3.1, 0.25, 0.6), cf * CFrame.new(0, 5.05, 1.35), C.Gold, M.SmoothPlastic))
	for _, off in { Vector3.new(-1.2, 0.7, -1.2), Vector3.new(1.2, 0.7, -1.2), Vector3.new(-1.2, 0.7, 1.2), Vector3.new(1.2, 0.7, 1.2) } do
		part(parent, "Leg", Vector3.new(0.35, 1.4, 0.35), cf * CFrame.new(off), C.Indigo, M.SmoothPlastic)
	end
	local sitPrompt = prompt(seat, "Sit", "Sit", if side == "Chess" then "👑 Royal Court (Chess)" else "Checker Swarm (Checkers)", 9)
	sitPrompt:SetAttribute("Side", side)
	return seat
end

function LobbyBuilder.BuildTable(parent: Instance, name: string, tableCF: CFrame, tableId: string, kind: string)
	local t = model(parent, name)
	t:SetAttribute("TableId", tableId)
	t:SetAttribute("Kind", kind)

	cylinder(t, "Platform", 0.5, 27, tableCF * CFrame.new(0, 0.25, 0), C.Indigo, M.SmoothPlastic)
	noCollide(cylinder(t, "PlatformGlow", 0.14, 27.6, tableCF * CFrame.new(0, 0.1, 0), C.NeonPurple, M.SmoothPlastic))
	cylinder(t, "Pedestal", 2.0, 3, tableCF * CFrame.new(0, 1.5, 0), C.Gold, M.SmoothPlastic)

	local top = BOARD.TopY
	part(t, "TableTrim", Vector3.new(19.6, 0.3, 19.6), tableCF * CFrame.new(0, top - 0.85, 0), C.Gold, M.SmoothPlastic)
	part(t, "TableTop", Vector3.new(19, 0.7, 19), tableCF * CFrame.new(0, top - 0.35, 0), Color3.fromRGB(41, 41, 41), M.SmoothPlastic)

	-- დეკორატიული დაფა (მატჩის დროს კლიენტი მალავს და ხატავს ნამდვილს)
	local decor = model(t, "DecorBoard")
	local ts = BOARD.TileSize
	for row = 1, 8 do
		for col = 1, 8 do
			local x = (col - 4.5) * ts
			local z = -(row - 4.5) * ts
			local dark = (row + col) % 2 == 0
			noCollide(part(decor, "Tile", Vector3.new(ts, 0.08, ts), tableCF * CFrame.new(x, top + 0.04, z),
				if dark then C.TileDark else C.TileLight, M.SmoothPlastic))
		end
	end

	local anchor = noCollide(part(t, "BoardAnchor", Vector3.new(ts * 8, 0.1, ts * 8), tableCF * CFrame.new(0, top, 0), C.Gold, M.SmoothPlastic))
	anchor.Transparency = 1

	chair(t, "Chess", tableCF * CFrame.new(0, 0, 12.5))
	chair(t, "Checkers", tableCF * CFrame.new(0, 0, -12.5) * CFrame.Angles(0, math.pi, 0))

	-- ფანრები
	for _, x in { -12.5, 12.5 } do
		cylinder(t, "LampPole", 7, 0.5, tableCF * CFrame.new(x, 3.5, 0), C.Indigo, M.SmoothPlastic)
		local bulb = ballPart(t, "LampBulb", 1.4, (tableCF * CFrame.new(x, 7.4, 0)).Position, C.Warm, M.SmoothPlastic)
		noCollide(bulb)
		light(bulb, C.Warm, 18, 1.2)
	end

	-- სტატუსი
	local statusPoint = noCollide(part(t, "StatusPoint", Vector3.new(1, 1, 1), tableCF * CFrame.new(0, 11.5, 0), C.Gold, M.SmoothPlastic))
	statusPoint.Transparency = 1
	local bb = billboard(statusPoint, if kind == "Lobby" then "TABLE " .. tableId else "ARENA", "Sit down to play!", 12, 4.2,
		Color3.fromRGB(249, 249, 249), Color3.fromRGB(182, 182, 182))
	bb.Name = "Status"

	local watch = prompt(statusPoint, "Watch", "Watch", "LIVE match", 26)
	watch.Enabled = false
	watch.Name = "WatchPrompt"
	watch.UIOffset = Vector2.new(0, 0)

	return t
end

local function buildTables(lobby: Instance)
	local tables = folder(lobby, "Tables")
	local list = {}
	for i = 1, LOBBY.TableCount do
		local a = math.rad((i - 0.5) * (360 / LOBBY.TableCount))
		local pos = Vector3.new(math.cos(a) * LOBBY.TableRadius, 0, math.sin(a) * LOBBY.TableRadius)
		-- -Z (შაშის მხარე) ცენტრისკენ
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		table.insert(list, LobbyBuilder.BuildTable(tables, "Table" .. i, cf, tostring(i), "Lobby"))
	end
	return list
end

---------------------------------------------------------------------------
-- ⚡ Quick Match პორტალი
---------------------------------------------------------------------------
local function arch(parent: Instance, cf: CFrame, width: number, height: number, color: Color3, pillar: number)
	part(parent, "PillarL", Vector3.new(pillar, height, pillar), cf * CFrame.new(-width / 2, height / 2, 0), C.Marble, M.Marble)
	part(parent, "PillarR", Vector3.new(pillar, height, pillar), cf * CFrame.new(width / 2, height / 2, 0), C.Marble, M.Marble)
	part(parent, "Beam", Vector3.new(width + pillar, pillar, pillar), cf * CFrame.new(0, height + pillar / 2, 0), C.Marble, M.Marble)
	noCollide(part(parent, "GlowL", Vector3.new(pillar + 0.2, height, 0.3), cf * CFrame.new(-width / 2, height / 2, -pillar / 2), color, M.SmoothPlastic))
	noCollide(part(parent, "GlowR", Vector3.new(pillar + 0.2, height, 0.3), cf * CFrame.new(width / 2, height / 2, -pillar / 2), color, M.SmoothPlastic))
	noCollide(part(parent, "GlowTop", Vector3.new(width + pillar, 0.4, pillar + 0.2), cf * CFrame.new(0, height + pillar, 0), color, M.SmoothPlastic))
	local door = part(parent, "Door", Vector3.new(width - pillar, height - 0.5, 0.4), cf * CFrame.new(0, (height - 0.5) / 2, 0), color, M.ForceField)
	door.CanCollide = false
	local e = sparkles(door, color, 25, 0.6)
	e.Speed = NumberRange.new(0.2, 1)
	light(door, color, 22, 2)
	return door
end

local function buildPortal(lobby: Instance)
	local portal = model(lobby, "QuickMatchPortal")
	local pos = LOBBY.PortalPosition
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	cylinder(portal, "Base", 1, 30, cf * CFrame.new(0, 0.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(cylinder(portal, "BaseGlow", 0.2, 30.6, cf * CFrame.new(0, 0.2, 0), C.NeonPurple, M.SmoothPlastic))
	local door = arch(portal, cf * CFrame.new(0, 1, 0), 18, 20, C.NeonPurple, 3)
	prompt(door, "QuickMatch", "Find Match", "⚡ Quick Match 1v1", 16)
	local signPoint = noCollide(part(portal, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 27, 0), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "⚡ QUICK MATCH", "1v1 vs real players", 22, 6.5, Color3.fromRGB(221, 221, 221), Color3.fromRGB(137, 137, 137))
	tag(signPoint, "Bob", { BobHeight = 0.6, BobSpeed = 1 })
end

---------------------------------------------------------------------------
-- 🤖 Bot Arena — 4 კარი
---------------------------------------------------------------------------
local function buildBotArena(lobby: Instance)
	local arena = model(lobby, "BotArena")
	local z = LOBBY.BotArenaZ
	local base = CFrame.lookAt(Vector3.new(0, 0, z), Vector3.new(0, 0, 0))
	part(arena, "Stage", Vector3.new(84, 1, 16), base * CFrame.new(0, 0.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(part(arena, "StageGlow", Vector3.new(84.6, 0.2, 16.6), base * CFrame.new(0, 0.15, 0), C.NeonBlue, M.SmoothPlastic))

	local xs = { 30, 10, -10, -30 }
	for i, levelId in BotConfig.Order do
		local level = BotConfig.Levels[levelId]
		local color = Color3.fromHex(level.Color)
		local doorModel = model(arena, "Door" .. levelId)
		local cf = base * CFrame.new(xs[i], 1, 0)
		local door = arch(doorModel, cf, 11, 13, color, 2)
		local p = prompt(door, "BotDoor", "Play", level.Emoji .. " " .. level.Name .. " (" .. level.Label .. ")", 12)
		p:SetAttribute("Level", levelId)
		local signPoint = noCollide(part(doorModel, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 18.5, 0), C.Gold, M.SmoothPlastic))
		signPoint.Transparency = 1
		billboard(signPoint, level.Emoji .. " " .. level.Label, level.Name, 9, 4.2, Color3.new(1, 1, 1), color)
		if level.RequiresUnlock then
			local lock = model(doorModel, "Lock")
			part(lock, "LockBody", Vector3.new(3, 2.6, 1), cf * CFrame.new(0, 6, -0.6), C.Gold, M.SmoothPlastic)
			local shackle = part(lock, "LockShackle", Vector3.new(0.5, 2.6, 2.4), cf * CFrame.new(0, 7.6, -0.6) * CFrame.Angles(0, math.rad(90), 0), C.Marble, M.Metal, Enum.PartType.Cylinder)
			shackle.CanCollide = false
			doorModel:SetAttribute("Locked", true)
		end
	end

	local signPoint = noCollide(part(arena, "SignPoint", Vector3.new(1, 1, 1), base * CFrame.new(0, 26, 0), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "🤖 AI ARENA", "Challenge 4 AI rivals", 26, 7, Color3.fromRGB(230, 230, 230), Color3.fromRGB(145, 145, 145))
	tag(signPoint, "Bob", { BobHeight = 0.6, BobSpeed = 0.9 })
end

---------------------------------------------------------------------------
-- 🛒 მაღაზია + მცველი ქანდაკებები
---------------------------------------------------------------------------
-- 🗿 მცველი ქანდაკებები (მაღაზიის ორივე მხარეს): ოქროს მეფე და ბროლის დამკა, განათებულ კვარცხლბეკზე
local function buildGuardian(parent: Instance, cf: CFrame, kind: string, skin: string, stack: number, color: Color3)
	local g = model(parent, "Guardian" .. kind)
	cylinder(g, "Pedestal", 1.6, 6.4, cf * CFrame.new(0, 0.8, 0), C.Indigo, M.SmoothPlastic)
	cylinder(g, "PedestalTop", 0.3, 6.8, cf * CFrame.new(0, 1.65, 0), C.Gold, M.SmoothPlastic)
	noCollide(cylinder(g, "PedestalGlow", 0.14, 7, cf * CFrame.new(0, 0.12, 0), color, M.SmoothPlastic))
	noCollide(cylinder(g, "PedestalLine", 0.1, 6.5, cf * CFrame.new(0, 1.1, 0), color, M.SmoothPlastic))
	local statue = decorPiece(g, kind, skin, if kind == "King" then 2.4 else 2.8, cf * CFrame.new(0, 1.8, 0), stack)
	for _, p in statue:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	local halo = ring(g, "Halo", (cf * CFrame.new(0, 2.4, 0)).Position, 3.6, 24, 0.22, 0.22, color)
	tag(halo, "Spin", { SpinSpeed = 35 })
	local lamp = noCollide(part(g, "Lamp", Vector3.new(0.2, 0.2, 0.2), cf * CFrame.new(0, 14, -3) * CFrame.Angles(math.rad(-75), 0, 0), color, M.SmoothPlastic))
	lamp.Transparency = 1
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Front
	spot.Angle = 40
	spot.Range = 18
	spot.Brightness = 3
	spot.Color = color:Lerp(Color3.new(1, 1, 1), 0.5)
	spot.Parent = lamp
	return g
end

local function buildShop(lobby: Instance)
	local shop = model(lobby, "Shop")
	local pos = LOBBY.ShopPosition
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	part(shop, "Floor", Vector3.new(26, 0.6, 16), cf * CFrame.new(0, 0.3, 0), C.Indigo, M.SmoothPlastic)
	part(shop, "Counter", Vector3.new(16, 3.6, 3.5), cf * CFrame.new(0, 2.4, -2), C.Marble, M.Marble)
	noCollide(part(shop, "CounterGlow", Vector3.new(16.2, 0.3, 3.7), cf * CFrame.new(0, 4.25, -2), C.Gold, M.SmoothPlastic))
	for _, x in { -8, 8 } do
		part(shop, "Post", Vector3.new(0.8, 10, 0.8), cf * CFrame.new(x, 5.6, 2.5), C.Gold, M.SmoothPlastic)
		part(shop, "PostFront", Vector3.new(0.8, 10, 0.8), cf * CFrame.new(x, 5.6, -4.5), C.Gold, M.SmoothPlastic)
	end
	for i = -3, 3 do
		local color = if i % 2 == 0 then C.Checkers else Color3.new(1, 1, 1)
		part(shop, "Awning", Vector3.new(2.4, 0.4, 9), cf * CFrame.new(i * 2.4, 10.9, -1) * CFrame.Angles(math.rad(-12), 0, 0), color, M.SmoothPlastic)
	end
	local counter = shop:FindFirstChild("Counter") :: BasePart
	prompt(counter, "Shop", "Open Shop", "🛒 Skins, Boards & Emotes", 12)
	local signPoint = noCollide(part(shop, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 15, -1), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "🛒 SHOP", "Skins • Boards • Emotes", 16, 5.5, Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))

	buildGuardian(shop, cf * CFrame.new(-11.5, 0, -1), "King", "GoldenRoyals", 1, C.Gold)
	buildGuardian(shop, cf * CFrame.new(11.5, 0, -1), "Dame", "CrystalSwarm", 2, C.NeonBlue)
end

---------------------------------------------------------------------------
-- 🏆 ლიდერბორდები
---------------------------------------------------------------------------
local function leaderboard(parent: Instance, name: string, title: string, cf: CFrame, c1: Color3, c2: Color3)
	local board = part(parent, name, Vector3.new(14, 11, 0.8), cf * CFrame.new(0, 7.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(part(parent, name .. "Frame", Vector3.new(14.6, 11.6, 0.6), cf * CFrame.new(0, 7.5, 0.2), C.Gold, M.SmoothPlastic))
	part(parent, name .. "Leg", Vector3.new(1, 2.2, 1), cf * CFrame.new(-5, 1.1, 0), C.Gold, M.SmoothPlastic)
	part(parent, name .. "Leg2", Vector3.new(1, 2.2, 1), cf * CFrame.new(5, 1.1, 0), C.Gold, M.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(560, 440)
	gui.LightInfluence = 0
	gui.Parent = board
	local t = label(gui, "Title", title, UDim2.new(1, -20, 0, 64), UDim2.new(0, 10, 0, 8))
	gradient(t, c1, c2)
	stroke(t, Color3.fromRGB(21, 21, 21), 3)
	local list = Instance.new("Frame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -30, 1, -90)
	list.Position = UDim2.new(0, 15, 0, 80)
	list.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local placeholder = label(list, "Loading", "Loading…", UDim2.new(1, 0, 0, 36), UDim2.new(), Enum.Font.GothamBold)
	placeholder.TextColor3 = Color3.fromRGB(192, 192, 192)
	return board
end

local function buildLeaderboards(lobby: Instance)
	local lb = model(lobby, "Leaderboards")
	local pos = LOBBY.LeaderboardPosition
	local base = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	part(lb, "Floor", Vector3.new(50, 0.6, 14), base * CFrame.new(0, 0.3, 0), C.Indigo, M.SmoothPlastic)
	leaderboard(lb, "TopWins", "🏆 TOP WINS", base * CFrame.new(-16, 0.6, 0) * CFrame.Angles(0, math.rad(12), 0), Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))
	leaderboard(lb, "TopTrophies", "🏅 TOP TROPHIES", base * CFrame.new(0, 0.6, -1.5), Color3.fromRGB(239, 239, 239), Color3.fromRGB(155, 155, 155))
	leaderboard(lb, "BestCombo", "💥 BEST COMBO", base * CFrame.new(16, 0.6, 0) * CFrame.Angles(0, math.rad(-12), 0), Color3.fromRGB(232, 232, 232), Color3.fromRGB(130, 130, 130))
	local faction = leaderboard(lb, "FactionWar", "⚔️ FACTION WAR", base * CFrame.new(0, 12, -1.5), Color3.fromRGB(191, 191, 191), Color3.fromRGB(139, 139, 139))
	faction.Size = Vector3.new(22, 7, 0.8)
	local frame = lb:FindFirstChild("FactionWarFrame") :: BasePart
	frame.Size = Vector3.new(22.6, 7.6, 0.6)
	local legs = { lb:FindFirstChild("FactionWarLeg"), lb:FindFirstChild("FactionWarLeg2") }
	for _, l in legs do
		if l then
			l:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- 🎁 Daily სკივრი, 🎟️ Codes, ფანრები, Jump Pad-ები, დეკორი
---------------------------------------------------------------------------
local function buildSpawnArea(lobby: Instance)
	local area = model(lobby, "SpawnArea")
	local sp = LOBBY.SpawnPosition

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Shape = Enum.PartType.Cylinder
	spawn.Size = Vector3.new(0.4, 12, 12)
	spawn.CFrame = CFrame.new(sp.X, 0.2, sp.Z) * UPRIGHT
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = C.NeonPurple
	spawn.Material = M.SmoothPlastic
	spawn.Transparency = 0.35
	spawn.CanCollide = false
	spawn.Parent = area
	-- ✂️ Daily სკივრი და Codes დაფა მოხსნილია — ორივე HUD-ის მენიუშია (🎁 DAILY, 🎟️ CODES)
end

local function buildDecor(lobby: Instance)
	local decor = folder(lobby, "Decor")
	local R = LOBBY.Radius

	-- 🏮 ფანრები
	for i = 0, 11 do
		local a = math.rad(i * 30 + 15)
		local pos = Vector3.new(math.cos(a) * (R - 8), 0, math.sin(a) * (R - 8))
		cylinder(decor, "LampPost", 10, 0.7, CFrame.new(pos + Vector3.new(0, 5, 0)), C.Indigo, M.SmoothPlastic)
		cylinder(decor, "LampCap", 0.5, 2.2, CFrame.new(pos + Vector3.new(0, 10.2, 0)), C.Gold, M.SmoothPlastic)
		local bulb = noCollide(ballPart(decor, "LampBulb", 1.8, pos + Vector3.new(0, 11.2, 0), C.Warm, M.SmoothPlastic))
		light(bulb, C.Warm, 26, 1.4)
	end

	-- 🗿 გიგანტური ფიგურები + 🎈 Jump Pad-ები (დიაგონალებზე)
	local giants = {
		{ Kind = "Rook", Angle = 45, Scale = 6 },
		{ Kind = "Knight", Angle = 135, Scale = 6 },
		{ Kind = "Dame", Angle = 225, Scale = 5, Stack = 2 },
		{ Kind = "Queen", Angle = 315, Scale = 5.5 },
	}
	for _, g in giants do
		local a = math.rad(g.Angle)
		local pos = Vector3.new(math.cos(a) * (R - 18), 0, math.sin(a) * (R - 18))
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		decorPiece(decor, g.Kind, "Classic", g.Scale, cf, g.Stack)
	end
end

---------------------------------------------------------------------------
-- 👑 VIP Lounge (მცურავი კუნძული პორტალის უკან) + შესასვლელი Pad ლობიში
---------------------------------------------------------------------------
local function buildVIP(lobby: Instance)
	local vipGold = Color3.fromRGB(205, 205, 205)
	-- 🟡 Pad ლობიში
	local padPos = LOBBY.VIPPadPosition
	local padModel = model(lobby, "VIPPad")
	local pad = cylinder(padModel, "Pad", 0.6, 8, CFrame.new(padPos + Vector3.new(0, 0.3, 0)), vipGold, M.SmoothPlastic)
	cylinder(padModel, "Rim", 0.4, 9, CFrame.new(padPos + Vector3.new(0, 0.2, 0)), C.Marble, M.SmoothPlastic)
	sparkles(pad, vipGold, 14, 0.5)
	light(pad, vipGold, 16, 1.5)
	prompt(pad, "VIPLounge", "Enter", "👑 VIP Lounge", 10)
	local sp = noCollide(part(padModel, "SignPoint", Vector3.new(1, 1, 1), CFrame.new(padPos + Vector3.new(0, 7, 0)), vipGold, M.SmoothPlastic))
	sp.Transparency = 1
	billboard(sp, "👑 VIP LOUNGE", "VIP Club members only", 12, 4, Color3.fromRGB(249, 249, 249), vipGold)
	tag(sp, "Bob", { BobHeight = 0.5, BobSpeed = 1.2 })

	-- 🏝️ Lounge კუნძული
	local pos = LOBBY.VIPLoungePosition
	local lounge = model(lobby, "VIPLounge")
	cylinder(lounge, "Floor", 2, 64, CFrame.new(pos - Vector3.new(0, 1, 0)), Color3.fromRGB(36, 36, 36), M.Marble)
	cylinder(lounge, "Inlay", 0.1, 40, CFrame.new(pos + Vector3.new(0, 0.02, 0)), vipGold, M.Foil)
	cylinder(lounge, "Rock", 10, 56, CFrame.new(pos - Vector3.new(0, 7, 0)), C.RockDark, M.Slate)
	cylinder(lounge, "Rock2", 12, 30, CFrame.new(pos - Vector3.new(0, 16, 0)), C.Rock, M.Slate)
	ring(lounge, "Glow", pos + Vector3.new(0, 0.1, 0), 32.3, 48, 1, 0.3, vipGold)
	for i = 0, 39 do
		local a = (i + 0.5) / 40 * math.pi * 2
		local p = pos + Vector3.new(math.cos(a) * 32.8, 1.6, math.sin(a) * 32.8)
		part(lounge, "Rail", Vector3.new(2 * math.pi * 32.8 / 40 * 1.03, 3.2, 1), CFrame.lookAt(p, pos + Vector3.new(0, 1.6, 0)), vipGold, M.SmoothPlastic)
	end
	-- 🛋️ დივნები
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		local cpos = pos + Vector3.new(math.cos(a) * 24, 0, math.sin(a) * 24)
		local cf = CFrame.lookAt(cpos, pos)
		part(lounge, "Sofa", Vector3.new(8, 1.6, 3), cf * CFrame.new(0, 0.8, 0), Color3.fromRGB(70, 70, 70), M.Fabric)
		part(lounge, "SofaBack", Vector3.new(8, 2.6, 0.8), cf * CFrame.new(0, 2.1, 1.3), Color3.fromRGB(60, 60, 60), M.Fabric)
		local orb = noCollide(ballPart(lounge, "Orb", 1.6, (cf * CFrame.new(5, 3.5, 0)).Position, vipGold, M.SmoothPlastic))
		light(orb, vipGold, 20, 1.2)
	end
	-- 🗿 ოქროს ფიგურები
	decorPiece(lounge, "King", "GoldenRoyals", 3, CFrame.new(pos + Vector3.new(-14, 0, -14)) * CFrame.Angles(0, math.rad(45), 0))
	decorPiece(lounge, "Dame", "CrystalSwarm", 3, CFrame.new(pos + Vector3.new(14, 0, -14)), 2)
	local sparkleZone = noCollide(part(lounge, "SparkleZone", Vector3.new(60, 20, 60), CFrame.new(pos + Vector3.new(0, 10, 0)), vipGold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	sparkles(sparkleZone, Color3.fromRGB(228, 228, 228), 18, 0.4)
	local signPoint = noCollide(part(lounge, "SignPoint", Vector3.new(1, 1, 1), CFrame.new(pos + Vector3.new(0, 22, 0)), vipGold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "👑 VIP LOUNGE", "Thank you for supporting the game! 💖", 24, 7, Color3.fromRGB(249, 249, 249), vipGold)

	-- 🚪 გასასვლელი
	local exitPos = pos + Vector3.new(0, 0, 26)
	local exit = cylinder(lounge, "ExitPad", 0.5, 6, CFrame.new(exitPos + Vector3.new(0, 0.25, 0)), C.NeonPurple, M.SmoothPlastic)
	prompt(exit, "LeaveLounge", "Return", "🏝️ Back to the lobby", 10)

	-- 💺 ოქროს მაგიდა
	local t = LobbyBuilder.BuildTable(lounge, "VIPTable", CFrame.new(pos + Vector3.new(0, 0, -2)), "VIP", "Lobby")
	for _, d in t:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "TableTrim" or d.Name == "Pedestal" or d.Name == "BackGlow") then
			d.Color = vipGold
			d.Material = M.Foil
		end
	end
	local status = t:FindFirstChild("StatusPoint")
	local title = status and status:FindFirstChild("Status") and status.Status:FindFirstChild("Title")
	if title then
		title.Text = "👑 VIP TABLE"
	end
	return t
end

function LobbyBuilder.GetLoungeCFrame(): CFrame
	local pos = LOBBY.VIPLoungePosition
	return CFrame.lookAt(pos + Vector3.new(0, 3, 20), pos + Vector3.new(0, 3, 0))
end

---------------------------------------------------------------------------
-- 🏟️ არენა (Quick Match / Bot მატჩებისთვის)
---------------------------------------------------------------------------
function LobbyBuilder.BuildArena(index: number)
	local cfg = GameConfig.Arena
	local arenas = workspace:FindFirstChild("Arenas") or folder(workspace, "Arenas")
	local col = (index - 1) % cfg.PerRow
	local row = (index - 1) // cfg.PerRow
	local pos = cfg.Origin + Vector3.new(col * cfg.Spacing, 0, row * cfg.Spacing)

	local arena = model(arenas, "Arena" .. index)
	cylinder(arena, "Platform", 3, 64, CFrame.new(pos - Vector3.new(0, 1.5, 0)), C.TileDark, M.SmoothPlastic)
	cylinder(arena, "Rock", 10, 54, CFrame.new(pos - Vector3.new(0, 8, 0)), C.Rock, M.Slate)
	cylinder(arena, "Rock2", 10, 30, CFrame.new(pos - Vector3.new(0, 16, 0)), C.RockDark, M.Slate)
	ring(arena, "EdgeGlow", pos + Vector3.new(0, 0.05, 0), 32.2, 48, 1, 0.3, C.NeonPurple)
	local fenceSegs = 40
	for i = 0, fenceSegs - 1 do
		local a = (i + 0.5) / fenceSegs * math.pi * 2
		local p = pos + Vector3.new(math.cos(a) * 32.6, 1.6, math.sin(a) * 32.6)
		local cf = CFrame.lookAt(p, pos + Vector3.new(0, 1.6, 0))
		part(arena, "Rail", Vector3.new(2 * math.pi * 32.6 / fenceSegs * 1.03, 3.2, 1), cf, C.Marble, M.SmoothPlastic)
	end
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		local p = pos + Vector3.new(math.cos(a) * 25, 0, math.sin(a) * 25)
		cylinder(arena, "Pillar", 16, 2.4, CFrame.new(p + Vector3.new(0, 8, 0)), C.Marble, M.Marble)
		local orb = noCollide(ballPart(arena, "Orb", 3, p + Vector3.new(0, 17.5, 0), if i % 2 == 0 then C.NeonBlue else C.NeonPink, M.SmoothPlastic))
		light(orb, orb.Color, 40, 1.6)
		sparkles(orb, orb.Color, 6, 0.5)
	end
	local sparkleZone = noCollide(part(arena, "SparkleZone", Vector3.new(60, 24, 60), CFrame.new(pos + Vector3.new(0, 12, 0)), C.Gold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	sparkles(sparkleZone, Color3.fromRGB(227, 227, 227), 10, 0.35)

	local t = LobbyBuilder.BuildTable(arena, "Table", CFrame.new(pos), "A" .. index, "Arena")
	return t
end

---------------------------------------------------------------------------
-- მთავარი
---------------------------------------------------------------------------
function LobbyBuilder.Build()
	-- ძველი/სტანდარტული ობიექტების გასუფთავება (Baseplate შაბლონიდან)
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	for _, d in workspace:GetChildren() do
		if d:IsA("SpawnLocation") then
			d:Destroy()
		end
	end
	local old = workspace:FindFirstChild("Lobby")
	if old then
		old:Destroy()
	end

	pcall(function()
		workspace.FallenPartsDestroyHeight = -400
	end)

	local lobby = folder(workspace, "Lobby")
	buildIsland(lobby)
	buildCenter(lobby)
	local tables = buildTables(lobby)
	buildPortal(lobby)
	buildBotArena(lobby)
	buildShop(lobby)
	-- buildLeaderboards(lobby) -- ✂️ მოხსნილია (ზედმეტი)
	buildSpawnArea(lobby)
	buildDecor(lobby)
	table.insert(tables, buildVIP(lobby))

	LobbyBuilder.Tables = tables
	return lobby, tables
end

function LobbyBuilder.GetSpawnCFrame(): CFrame
	local sp = LOBBY.SpawnPosition
	return CFrame.lookAt(sp + Vector3.new(0, 3, 0), Vector3.new(0, 3, 0))
end

return LobbyBuilder
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "MatchService", "ModuleScript", [=[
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
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "MatchmakingService", "ModuleScript", [=[
--[[
	MatchmakingService — Chess VS Checkers!
	⚡ Quick Match რიგი (1v1).
	  • მოთამაშე ირჩევს სასურველ მხარეს: "Chess" / "Checkers" / "Any"
	  • ყოველ წამში ვაწყვილებთ თავსებად მოთამაშეებს (ვინც დიდხანს ელოდება — პირველი)
	  • 20 წამის შემდეგ ვთავაზობთ: „ითამაშე ბოტთან, სანამ ველოდებით?“
	    (თუ დათანხმდა, რიგში რჩება — ბოტის მატჩის შემდეგ ისევ ეძებს ადამიანს)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)

local MatchmakingService = {}

-- Main აყენებს
MatchmakingService.OnPaired = function(_chessPlayer: Player, _checkersPlayer: Player) end
MatchmakingService.IsPlayerBusy = function(_player: Player): boolean
	return false
end

local queue = {} -- { { Player, Side, JoinedAt, Busy, Offered } }
local rng = Random.new()

local VALID_SIDES = { Chess = true, Checkers = true, Any = true }

local function findEntry(player: Player)
	for i, e in queue do
		if e.Player == player then
			return e, i
		end
	end
	return nil, nil
end

local function sendStatus(entry)
	local now = os.clock()
	local elapsed = now - entry.JoinedAt
	local offer = false
	if not entry.Busy and not entry.Offered and elapsed >= GameConfig.Queue.OfferBotAfter then
		entry.Offered = true
		offer = true
	end
	RemoteService.Get("QueueStatus"):FireClient(entry.Player, {
		InQueue = true,
		Side = entry.Side,
		Elapsed = math.floor(elapsed),
		Count = #queue,
		OfferBot = offer,
		Busy = entry.Busy,
	})
end

local function sendLeft(player: Player)
	RemoteService.Get("QueueStatus"):FireClient(player, { InQueue = false })
end

function MatchmakingService.IsQueued(player: Player): boolean
	return findEntry(player) ~= nil
end

function MatchmakingService.Join(player: Player, side: string)
	if not VALID_SIDES[side] then
		side = "Any"
	end
	if MatchmakingService.IsPlayerBusy(player) then
		RemoteService.Notify(player, "You are already in a match!", "Error")
		return
	end
	local entry = findEntry(player)
	if entry then
		entry.Side = side
	else
		entry = { Player = player, Side = side, JoinedAt = os.clock(), Busy = false, Offered = false }
		table.insert(queue, entry)
	end
	sendStatus(entry)
	RemoteService.Notify(player, "⚡ Searching for an opponent…", "Info", 2)
end

function MatchmakingService.Leave(player: Player, silent: boolean?)
	local entry, index = findEntry(player)
	if entry then
		table.remove(queue, index)
		sendLeft(player)
		if not silent then
			RemoteService.Notify(player, "Left the queue.", "Info", 2)
		end
	end
end

-- ბოტთან თამაშისას: რიგში რჩება, მაგრამ არ წყვილდება
function MatchmakingService.SetBusy(player: Player, busy: boolean)
	local entry = findEntry(player)
	if entry then
		entry.Busy = busy
		if not busy then
			sendStatus(entry)
		end
	end
end

local function compatible(a, b): boolean
	return a.Side == "Any" or b.Side == "Any" or a.Side ~= b.Side
end

local function assignSides(a, b)
	if a.Side == "Chess" or b.Side == "Checkers" then
		return a.Player, b.Player
	elseif a.Side == "Checkers" or b.Side == "Chess" then
		return b.Player, a.Player
	end
	if rng:NextNumber() < 0.5 then
		return a.Player, b.Player
	end
	return b.Player, a.Player
end

local function tick()
	-- გასუფთავება
	for i = #queue, 1, -1 do
		local e = queue[i]
		if not e.Player.Parent then
			table.remove(queue, i)
		end
	end

	table.sort(queue, function(x, y)
		return x.JoinedAt < y.JoinedAt
	end)

	local paired = {}
	for i = 1, #queue do
		local a = queue[i]
		if not paired[a] and not a.Busy and not MatchmakingService.IsPlayerBusy(a.Player) then
			for j = i + 1, #queue do
				local b = queue[j]
				if not paired[b] and not b.Busy and not MatchmakingService.IsPlayerBusy(b.Player) and compatible(a, b) then
					paired[a] = true
					paired[b] = true
					local chess, checkers = assignSides(a, b)
					task.spawn(MatchmakingService.OnPaired, chess, checkers)
					break
				end
			end
		end
	end

	for i = #queue, 1, -1 do
		local e = queue[i]
		if paired[e] then
			table.remove(queue, i)
			sendLeft(e.Player)
		end
	end
	for _, e in queue do
		if not e.Busy then
			sendStatus(e)
		end
	end
end

function MatchmakingService.Init()
	RemoteService.Get("QueueRequest").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Queue", 0.5) then
			return
		end
		if payload.Action == "Join" then
			MatchmakingService.Join(player, tostring(payload.Side))
		elseif payload.Action == "Leave" then
			MatchmakingService.Leave(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		MatchmakingService.Leave(player, true)
	end)
	task.spawn(function()
		while true do
			task.wait(GameConfig.Queue.TickRate)
			local ok, err = pcall(tick)
			if not ok then
				warn("[Matchmaking] " .. tostring(err))
			end
		end
	end)
end

return MatchmakingService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "NameplateService", "ModuleScript", [=[
--[[
	NameplateService — Chess VS Checkers!
	🏷️ სახელის დაფა თავზე: სახელი, ტიტული, ⭐ დონე, ⚔️ ფრაქცია, 🏆 რანგი. VIP-ს — ოქროს.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local DataService = require(Services.DataService)
local GamePassService = require(Services.GamePassService)

local NameplateService = {}

local function build(player: Player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local data = DataService.Get(player)
	if not head or not data then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local gui = head:FindFirstChild("CvCNameplate")
	if not gui then
		gui = Instance.new("BillboardGui")
		gui.Name = "CvCNameplate"
		gui.Size = UDim2.new(7, 0, 2.2, 0)
		gui.StudsOffset = Vector3.new(0, 2.6, 0)
		gui.MaxDistance = 90
		gui.LightInfluence = 0
		gui.Adornee = head
		gui.Parent = head
		for _, def in { { "NameLabel", 0, 0.55 }, { "SubLabel", 0.55, 0.45 } } do
			local l = Instance.new("TextLabel")
			l.Name = def[1]
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, def[3])
			l.Position = UDim2.fromScale(0, def[2])
			l.Font = if def[1] == "NameLabel" then Enum.Font.GothamBlack else Enum.Font.GothamBold
			l.TextScaled = true
			l.TextColor3 = Color3.new(1, 1, 1)
			l.Parent = gui
			local s = Instance.new("UIStroke")
			s.Thickness = 2
			s.Color = Color3.fromRGB(21, 21, 21)
			s.Parent = l
		end
	end
	local nameLabel = gui:FindFirstChild("NameLabel") :: TextLabel
	local subLabel = gui:FindFirstChild("SubLabel") :: TextLabel
	local vip = GamePassService.Owns(player, "VIP")
	local faction = player:GetAttribute("Faction")
	local factionEmoji = "" -- ფრაქციის ნიშნები მოხსნილია (სუფთა სახელი)
	nameLabel.Text = factionEmoji .. player.DisplayName .. (if vip then " ✨" else "")
	nameLabel.TextColor3 = if vip then Color3.fromRGB(211, 211, 211) else Color3.new(1, 1, 1)
	local title = ShopCatalog.Get("Titles", data.Equipped.Title)
	-- 🏷️ ტიტული (თუ აქვს) + დონე. რანგის მედალი (🥉) მოხსნილია
	subLabel.Text = if title then string.format("%s %s · ⭐ Lv %d", title.Emoji, title.Name, data.Level) else string.format("⭐ Lv %d", data.Level)
	subLabel.TextColor3 = if vip then Color3.fromRGB(238, 238, 238) else Color3.fromRGB(212, 212, 212)
end

function NameplateService.Refresh(player: Player)
	pcall(build, player)
end

function NameplateService.Init()
	local function hook(player: Player)
		player.CharacterAdded:Connect(function(char)
			char:WaitForChild("Head", 10)
			task.wait(0.5)
			NameplateService.Refresh(player)
		end)
		if player.Character then
			NameplateService.Refresh(player)
		end
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in Players:GetPlayers() do
		hook(p)
	end
	DataService.Loaded:Connect(function(player)
		NameplateService.Refresh(player)
	end)
	-- ცვლილებებზე (ტიტული, დონე, ფრაქცია...) — მსუბუქი ციკლი
	task.spawn(function()
		while true do
			task.wait(5)
			for _, p in Players:GetPlayers() do
				NameplateService.Refresh(p)
			end
		end
	end)
end

return NameplateService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "PartyService", "ModuleScript", [=[
--[[
	PartyService — Chess VS Checkers!
	🎉 Party Mode: მოთამაშე „Party Host“ Game Pass-ით ქმნის მაგიდას საკუთარი წესებით:
	  ⏱️ ტაიმერი (15/30/60) · ❓ Mystery Box-ები · ⚡ საწყისი ენერგია (2–5) · 💥 Collapse On/Off
	სხვები უერთდებიან უფასოდ (▶ PLAY → 🎉 PARTY → JOIN).
	PartyRequest: { Action = "Create", Rules, Side } | { Action = "Cancel" } | { Action = "Join", HostUserId }
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local GamePassService = require(Services.GamePassService)
local MatchmakingService = require(Services.MatchmakingService)

local PartyService = {}

local parties = {} -- [host] = { Host, Rules, Side, Created }
local MatchService = nil

local function listPayload()
	local list = {}
	for host, p in parties do
		table.insert(list, {
			HostUserId = host.UserId,
			HostName = host.DisplayName,
			Rules = p.Rules,
			Side = p.Side,
			Created = p.Created,
		})
	end
	table.sort(list, function(a, b)
		return a.Created < b.Created
	end)
	return { Parties = list }
end

local function broadcast()
	RemoteService.Get("PartyList"):FireAllClients(listPayload())
end

local function contains(list, v): boolean
	for _, x in list do
		if x == v then
			return true
		end
	end
	return false
end

local function cleanRules(r)
	r = if type(r) == "table" then r else {}
	local turnTime = tonumber(r.TurnTime)
	local energy = tonumber(r.StartEnergy)
	return {
		TurnTime = if turnTime and contains(GameConfig.Party.TurnTimes, turnTime) then turnTime else 30,
		Mystery = r.Mystery ~= false,
		StartEnergy = if energy and contains(GameConfig.Party.StartEnergies, energy) then energy else 2,
		Collapse = r.Collapse ~= false,
	}
end

local function cancel(host: Player, silent: boolean?)
	if parties[host] then
		parties[host] = nil
		broadcast()
		if not silent then
			RemoteService.Notify(host, "🎉 Party closed.", "Info", 2)
		end
	end
end

function PartyService.Init(deps)
	MatchService = deps.MatchService

	RemoteService.Get("PartyRequest").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Party", 0.8) then
			return
		end
		if payload.Action == "Create" then
			if not GamePassService.Owns(player, "PartyHost") then
				RemoteService.Notify(player, "🎊 You need the Party Host pass to host a party!", "Error", 3)
				return
			end
			if MatchService.IsInMatch(player) then
				RemoteService.Notify(player, "Finish your match first!", "Error")
				return
			end
			local count = 0
			for _ in parties do
				count += 1
			end
			if not parties[player] and count >= GameConfig.Party.MaxOpenParties then
				RemoteService.Notify(player, "Too many open parties — try again soon!", "Error")
				return
			end
			local side = payload.Side
			if side ~= "Chess" and side ~= "Checkers" then
				side = "Any"
			end
			MatchmakingService.Leave(player, true)
			parties[player] = { Host = player, Rules = cleanRules(payload.Rules), Side = side, Created = os.clock() }
			broadcast()
			RemoteService.Notify(player, "🎉 Your party is open! Waiting for someone to join…", "Success", 4)
		elseif payload.Action == "Cancel" then
			cancel(player)
		elseif payload.Action == "Join" then
			local hostId = tonumber(payload.HostUserId)
			local host = hostId and Players:GetPlayerByUserId(hostId)
			local party = host and parties[host]
			if not party or host == player then
				RemoteService.Notify(player, "This party is no longer open.", "Error")
				broadcast()
				return
			end
			if MatchService.IsInMatch(player) or MatchService.IsInMatch(host) then
				RemoteService.Notify(player, "Can't join right now!", "Error")
				return
			end
			parties[host] = nil
			if parties[player] then
				parties[player] = nil
			end
			broadcast()
			MatchmakingService.Leave(player, true)
			local chess, checkers
			if party.Side == "Chess" then
				chess, checkers = host, player
			elseif party.Side == "Checkers" then
				chess, checkers = player, host
			elseif math.random() < 0.5 then
				chess, checkers = host, player
			else
				chess, checkers = player, host
			end
			MatchService.StartPartyMatch(chess, checkers, party.Rules)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		task.delay(3, function()
			if player.Parent then
				RemoteService.Get("PartyList"):FireClient(player, listPayload())
			end
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		cancel(player, true)
	end)
	MatchService.MatchStarted:Connect(function(match)
		for _, side in { "Chess", "Checkers" } do
			local p = match.Players[side].Player
			if p and parties[p] then
				cancel(p, true)
			end
		end
	end)
end

return PartyService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "ProgressionService", "ModuleScript", [=[
--[[
	ProgressionService — Chess VS Checkers!
	🎟️ Season Pass: ყოველი მატჩის შემდეგ Season XP → დონეები → ჯილდოები (ავტომატურად)
	🏅 Achievements: სტატისტიკა მოწმდება მატჩის შემდეგ და შესვლისას → ჯილდო ავტომატურად
	კლიენტი ხედავს: snap.Season, snap.Achievements (DataService.SnapshotExtras)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProgressionConfig = require(Shared.Config.ProgressionConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local ProgressionService = {}

local Season = ProgressionConfig.Season

local function ensure(data)
	if type(data.Season) ~= "table" or data.Season.Id ~= Season.Id then
		data.Season = { Id = Season.Id, XP = 0, Tier = 0 } -- ახალი სეზონი → თავიდან
	end
	data.Achievements = data.Achievements or {}
	data.Stats.Breakthroughs = data.Stats.Breakthroughs or 0
end

local function grant(player: Player, data, r, label: string)
	if r.Coins then
		data.Coins += r.Coins
	end
	if r.Gems then
		data.Gems += r.Gems
	end
	if r.Hint then
		data.Boosters.Hint = (data.Boosters.Hint or 0) + r.Hint
	end
	if r.Undo then
		data.Boosters.Undo = (data.Boosters.Undo or 0) + r.Undo
	end
	if r.Item then
		local cat = data.Owned[r.Item.Category]
		if cat then
			cat[r.Item.Id] = true
		end
	end
	RemoteService.Notify(player, label .. "  " .. ProgressionConfig.RewardText(r), "Reward", 5)
end

local function statValue(data, stat: string): number
	if stat == "Level" then
		return data.Level or 1
	elseif stat == "Trophies" then
		return data.Trophies or 0
	elseif stat == "SeasonTier" then
		return data.Season.Tier or 0
	elseif string.sub(stat, 1, 4) == "Bot:" then
		local lvl = string.sub(stat, 5)
		return (data.Stats.BotWins and data.Stats.BotWins[lvl]) or 0
	end
	return data.Stats[stat] or 0
end

function ProgressionService.Progress(data, def): number
	return statValue(data, def.Stat)
end

local function checkAchievements(player: Player, data): boolean
	local changed = false
	for _, def in ProgressionConfig.Achievements do
		if not data.Achievements[def.Id] and statValue(data, def.Stat) >= def.Goal then
			data.Achievements[def.Id] = true
			grant(player, data, { Coins = def.Coins, Gems = def.Gems }, "🏅 " .. def.Name .. "!")
			changed = true
		end
	end
	return changed
end

local function addSeasonXP(player: Player, data, amount: number)
	local s = data.Season
	if s.Tier >= Season.Tiers then
		return
	end
	s.XP += amount
	while s.XP >= Season.XPPerTier and s.Tier < Season.Tiers do
		s.XP -= Season.XPPerTier
		s.Tier += 1
		local r = ProgressionConfig.SeasonRewards[s.Tier]
		if r then
			grant(player, data, r, "🎟️ Season tier " .. s.Tier .. "!")
		end
	end
	if s.Tier >= Season.Tiers then
		s.XP = 0
	end
end

function ProgressionService.Init()
	DataService.Loaded:Connect(function(player, data)
		ensure(data)
		if checkAchievements(player, data) then
			DataService.Changed(player)
		end
	end)

	EconomyService.MatchRewarded:Connect(function(player, info)
		local data = DataService.Get(player)
		if not data then
			return
		end
		ensure(data)
		local xp = Season.XP[info.Result] or Season.XP.Loss
		if info.Mode == "Bot" and info.BotLevel then
			xp = math.floor(xp * (Season.BotXPMultiplier[info.BotLevel] or 1))
		end
		if info.Short then
			xp = math.floor(xp / 2)
		end
		addSeasonXP(player, data, xp)
		RemoteService.Notify(player, "🎟️ +" .. xp .. " Season XP", "Info", 3)
		checkAchievements(player, data)
		DataService.Changed(player)
	end)

	table.insert(DataService.SnapshotExtras, function(_player, data, snap)
		ensure(data)
		snap.Season = {
			Name = Season.Name,
			Tier = data.Season.Tier,
			XP = data.Season.XP,
			XPPerTier = Season.XPPerTier,
			Tiers = Season.Tiers,
		}
		local ach = {}
		for _, def in ProgressionConfig.Achievements do
			ach[def.Id] = { Done = data.Achievements[def.Id] == true, Progress = math.min(statValue(data, def.Stat), def.Goal) }
		end
		snap.Achievements = ach
	end)
end

return ProgressionService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "QuestService", "ModuleScript", [=[
--[[
	QuestService — Chess VS Checkers!
	📜 3 ყოველდღიური დავალება (ყოველ დღე ახალი, შემთხვევითი) + 1 ყოველკვირეული (15 მოგება → 15 💎).
	პროგრესი იზრდება მატჩის ბოლოს (EconomyService.MatchRewarded). ჯილდოს აიღებ ღილაკით „CLAIM“.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local QuestConfig = require(Shared.Config.QuestConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local QuestService = {}

-- ახალი დღე / კვირა → ახალი დავალებები
local function refresh(player: Player, data)
	local q = data.Quests
	local today = EconomyConfig.DayId()
	if q.Day ~= today then
		q.Day = today
		q.List = {}
		local rng = Random.new(today * 7919 + player.UserId)
		local pool = table.clone(QuestConfig.Daily)
		for _ = 1, math.min(QuestConfig.DailyCount, #pool) do
			local def = table.remove(pool, rng:NextInteger(1, #pool))
			table.insert(q.List, { Id = def.Id, Progress = 0, Claimed = false })
		end
	end
	local week = EconomyConfig.WeekId()
	if q.WeekId ~= week then
		q.WeekId = week
		q.Weekly = { Progress = 0, Claimed = false }
	end
end

local function claimable(data): number
	local n = 0
	for _, entry in data.Quests.List do
		local def = QuestConfig.Get(entry.Id)
		if def and not entry.Claimed and entry.Progress >= def.Goal then
			n += 1
		end
	end
	local w = data.Quests.Weekly
	if not w.Claimed and w.Progress >= QuestConfig.Weekly.Goal then
		n += 1
	end
	return n
end

function QuestService.Init()
	DataService.Loaded:Connect(function(player, data)
		refresh(player, data)
	end)

	EconomyService.MatchRewarded:Connect(function(player, info)
		local data = DataService.Get(player)
		if not data then
			return
		end
		refresh(player, data)
		local completed = {}
		for _, entry in data.Quests.List do
			local def = QuestConfig.Get(entry.Id)
			if def and not entry.Claimed and entry.Progress < def.Goal then
				entry.Progress = math.min(def.Goal, entry.Progress + QuestConfig.Progress(def, info))
				if entry.Progress >= def.Goal then
					table.insert(completed, def.Text)
				end
			end
		end
		local w = data.Quests.Weekly
		if not w.Claimed and w.Progress < QuestConfig.Weekly.Goal then
			w.Progress = math.min(QuestConfig.Weekly.Goal, w.Progress + QuestConfig.Progress(QuestConfig.Weekly, info))
			if w.Progress >= QuestConfig.Weekly.Goal then
				table.insert(completed, QuestConfig.Weekly.Text)
			end
		end
		for _, text in completed do
			RemoteService.Notify(player, "📜 Quest complete: " .. text .. " — claim your reward!", "Success", 5)
		end
		DataService.Changed(player)
	end)

	RemoteService.Get("ClaimQuest").OnServerInvoke = function(player, id)
		local data = DataService.Get(player)
		if not data or type(id) ~= "string" or not RemoteService.RateLimit(player, "Quest", 0.3) then
			return { Ok = false, Message = "Try again." }
		end
		refresh(player, data)
		if id == QuestConfig.Weekly.Id then
			local w = data.Quests.Weekly
			if w.Claimed or w.Progress < QuestConfig.Weekly.Goal then
				return { Ok = false, Message = "Not finished yet!" }
			end
			w.Claimed = true
			EconomyService.AddCurrency(player, QuestConfig.Weekly.Coins, QuestConfig.Weekly.Gems)
			return { Ok = true, Message = "🎉 +" .. (QuestConfig.Weekly.Gems or 0) .. " 💎" }
		end
		for _, entry in data.Quests.List do
			if entry.Id == id then
				local def = QuestConfig.Get(id)
				if entry.Claimed or entry.Progress < def.Goal then
					return { Ok = false, Message = "Not finished yet!" }
				end
				entry.Claimed = true
				EconomyService.AddCurrency(player, def.Coins, def.Gems)
				return { Ok = true, Message = "🎉 +" .. (def.Coins or 0) .. " 💰" }
			end
		end
		return { Ok = false, Message = "Quest not found." }
	end

	table.insert(DataService.SnapshotExtras, function(player, data, snap)
		refresh(player, data)
		local list = {}
		for _, entry in data.Quests.List do
			local def = QuestConfig.Get(entry.Id)
			if def then
				table.insert(list, { Id = def.Id, Text = def.Text, Goal = def.Goal, Progress = entry.Progress, Claimed = entry.Claimed, Coins = def.Coins, Gems = def.Gems })
			end
		end
		local w = data.Quests.Weekly
		snap.Quests = {
			Daily = list,
			Weekly = { Id = QuestConfig.Weekly.Id, Text = QuestConfig.Weekly.Text, Goal = QuestConfig.Weekly.Goal, Progress = w.Progress, Claimed = w.Claimed, Gems = QuestConfig.Weekly.Gems },
			Claimable = claimable(data),
			ResetsIn = EconomyConfig.SecondsUntilNextDay(),
			WeekResetsIn = EconomyConfig.SecondsUntilNextWeek(),
		}
	end)
end

return QuestService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "RemoteService", "ModuleScript", [=[
--[[
	RemoteService — Chess VS Checkers!
	ქმნის ყველა RemoteEvent / RemoteFunction-ს ReplicatedStorage.Shared.Remotes-ში
	და იცავს სერვერს სპამისგან (Rate Limit).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local RemoteService = {}

local EVENTS = {
	"Notify", -- S→C  { Text, Kind, Duration }
	"ProfileUpdated", -- S→C  (ეტაპი 4)
	"QueueRequest", -- C→S  { Action = "Join" | "Leave", Side }
	"QueueStatus", -- S→C  { InQueue, Side, Elapsed, Count, OfferBot }
	"BotMatchRequest", -- C→S  { Level, Side }
	"TableStatus", -- S→C  { Tables = {...} }
	"MatchStarted", -- S→C  { MatchId, YourSide, Players, BoardCFrame, State, ... }
	"MatchState", -- S→C  { MatchId, State, Deadline }
	"MatchEvent", -- S→C  { MatchId, Side, Events }
	"MatchAction", -- C→S  { Type, From, To, Id, Target, Promote }
	"MatchEnded", -- S→C  { MatchId, Winner, Reason, YourResult, ... }
	"PlayEmote", -- C→S / S→C
	"Spectate", -- C→S  { Stop = true }
	"SaveSettings", -- C→S  { Music, SFX, Assist, ReducedMotion, LowGraphics }
	"PartyRequest", -- C→S  { Action = "Create" | "Cancel" | "Join", ... }
	"PartyList", -- S→C  { Parties = {...} }
	"FactionStatus", -- S→C  { Week, Chess, Checkers, EndsIn }
	"LobbyAction", -- C→S  { Action = "VIPLounge" | "LeaveLounge" }
}

local FUNCTIONS = {
	"GetProfile",
	"ShopRequest",
	"ClaimDaily",
	"RedeemCode",
	"ClaimQuest",
	"SetLoadout",
	"ChooseFaction",
	"CompleteTutorial",
	"AdminAction", -- 🛠️ ადმინ პანელი (მხოლოდ შემქმნელი / ადმინები)
}

local folder: Folder
local lastCall = {}

function RemoteService.Init()
	local shared = ReplicatedStorage:WaitForChild("Shared")
	folder = shared:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = shared
	end
	for _, name in EVENTS do
		if not folder:FindFirstChild(name) then
			local e = Instance.new("RemoteEvent")
			e.Name = name
			e.Parent = folder
		end
	end
	for _, name in FUNCTIONS do
		if not folder:FindFirstChild(name) then
			local f = Instance.new("RemoteFunction")
			f.Name = name
			f.Parent = folder
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		lastCall[player] = nil
	end)
end

function RemoteService.Get(name: string)
	return folder:FindFirstChild(name)
end

-- true = დაშვებულია, false = ძალიან ხშირია
function RemoteService.RateLimit(player: Player, key: string, interval: number): boolean
	local now = os.clock()
	local calls = lastCall[player]
	if not calls then
		calls = {}
		lastCall[player] = calls
	end
	if calls[key] and now - calls[key] < interval then
		return false
	end
	calls[key] = now
	return true
end

function RemoteService.Notify(player: Player, text: string, kind: string?, duration: number?)
	folder.Notify:FireClient(player, { Text = text, Kind = kind or "Info", Duration = duration or 3 })
end

function RemoteService.NotifyAll(text: string, kind: string?, duration: number?)
	folder.Notify:FireAllClients({ Text = text, Kind = kind or "Info", Duration = duration or 3 })
end

return RemoteService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "ShopService", "ModuleScript", [=[
--[[
	ShopService — Chess VS Checkers!
	🛒 მაღაზია (სერვერი ამოწმებს ყველაფერს — კლიენტს არ ვენდობით):
	  ShopRequest:InvokeServer({ Action = "Buy",        Category, Id })
	  ShopRequest:InvokeServer({ Action = "Equip",      Category, Id })
	  ShopRequest:InvokeServer({ Action = "BuyAbility", Id })
	  SetLoadout:InvokeServer({ Side, Loadout = { id1, id2, id3, ult } })
	ასევე აწვდის MatchService-ს: სკინებს, ემოციებს, Loadout-ს და Booster-ებს.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local ShopService = {}

local function result(ok: boolean, message: string)
	return { Ok = ok, Message = message }
end

local function ownedNow(player: Player, category: string, id: string): boolean
	local snap = DataService.Snapshot(player)
	return snap ~= nil and snap.Owned[category] ~= nil and snap.Owned[category][id] == true
end

local function buy(player: Player, category: string, id: string)
	local data = DataService.Get(player)
	local item = ShopCatalog.Get(category, id)
	if not data or not item then
		return result(false, "Item not found.")
	end
	if item.Pass then
		return result(false, "This item comes with a Game Pass.")
	end
	if item.Unlock or not item.Price then
		return result(false, "This item can't be bought — earn it by playing!")
	end
	local isBooster = category == "Boosters"
	if not isBooster and ownedNow(player, category, id) then
		return result(false, "You already own this!")
	end
	if not EconomyService.Spend(player, item.Currency, item.Price) then
		return result(false, if item.Currency == "Gems" then "Not enough 💎 Gems!" else "Not enough 💰 Coins!")
	end
	if isBooster then
		data.Boosters[id] = (data.Boosters[id] or 0) + 1
	else
		data.Owned[category][id] = true
	end
	DataService.Changed(player)
	return result(true, "✅ Bought " .. item.Name .. "!")
end

local function equip(player: Player, category: string, id: string)
	local data = DataService.Get(player)
	local cat = ShopCatalog.GetCategory(category)
	if not data or not cat or not cat.Equip then
		return result(false, "Can't equip that.")
	end
	if not ownedNow(player, category, id) then
		return result(false, "You don't own this yet.")
	end
	data.Equipped[cat.Equip] = id
	DataService.Changed(player)
	return result(true, "✅ Equipped!")
end

local function buyAbility(player: Player, id: string)
	local data = DataService.Get(player)
	local def = AbilityConfig.Abilities[id]
	if not data or not def or not def.Unlock then
		return result(false, "Ability not found.")
	end
	if ownedNow(player, "Abilities", id) then
		return result(false, "Already unlocked!")
	end
	if not EconomyService.Spend(player, "Coins", def.Unlock.Coins) then
		return result(false, "Not enough 💰 Coins!")
	end
	data.Owned.Abilities[id] = true
	DataService.Changed(player)
	return result(true, "⚡ " .. def.Name .. " unlocked!")
end

-- ⚗️ Booster-ების ხარჯვა (MatchService იძახებს): აბრუნებს რაც რეალურად დაიხარჯა
function ShopService.ConsumeBoosters(player: Player, wanted)
	local data = DataService.Get(player)
	local used = {}
	if not data or type(wanted) ~= "table" then
		return used
	end
	for id, want in wanted do
		if want == true and type(id) == "string" and (data.Boosters[id] or 0) > 0 then
			data.Boosters[id] -= 1
			used[id] = true
		end
	end
	if next(used) then
		DataService.Changed(player)
	end
	return used
end

function ShopService.Init(deps)
	local MatchService = deps.MatchService

	RemoteService.Get("ShopRequest").OnServerInvoke = function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Shop", 0.3) then
			return result(false, "Slow down!")
		end
		local action = payload.Action
		local category, id = tostring(payload.Category), tostring(payload.Id)
		if action == "Buy" then
			return buy(player, category, id)
		elseif action == "Equip" then
			return equip(player, category, id)
		elseif action == "BuyAbility" then
			return buyAbility(player, id)
		end
		return result(false, "Unknown action.")
	end

	RemoteService.Get("SetLoadout").OnServerInvoke = function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Loadout", 0.3) then
			return result(false, "Slow down!")
		end
		local side = payload.Side
		local loadout = payload.Loadout
		if (side ~= "Chess" and side ~= "Checkers") or type(loadout) ~= "table" then
			return result(false, "Invalid loadout.")
		end
		local clean = {}
		for i = 1, AbilityConfig.SlotCount do
			clean[i] = tostring(loadout[i])
		end
		if not DataService.ValidLoadout(player, side, clean) then
			return result(false, "Pick 3 abilities + 1 Ultimate that you own.")
		end
		local data = DataService.Get(player)
		data.Loadout[side] = clean
		DataService.Changed(player)
		return result(true, "✅ Loadout saved!")
	end

	-- MatchService-ის „კაკვები“
	MatchService.LoadoutProvider = function(player, side)
		local data = DataService.Get(player)
		return data and data.Loadout[side]
	end
	MatchService.CosmeticsProvider = function(player)
		local data = DataService.Get(player)
		if not data then
			return nil
		end
		local e = data.Equipped
		local function valid(category, id, fallback)
			return if ownedNow(player, category, id) then id else fallback
		end
		return {
			PieceSkin = {
				Chess = valid("ChessSkins", e.ChessSkin, "Classic"),
				Checkers = valid("CheckerSkins", e.CheckerSkin, "Classic"),
			},
			Board = valid("Boards", e.Board, "ClassicWood"),
			BonkEffect = valid("BonkEffects", e.BonkEffect, "Stars"),
			Dance = valid("Dances", e.Dance, "Spin"),
		}
	end
	MatchService.EmoteValidator = function(player, emote)
		return ownedNow(player, "Emotes", emote)
	end
	MatchService.BoosterConsumer = ShopService.ConsumeBoosters
end

return ShopService
]=])
put(game:GetService("ServerScriptService"), {"Server", "Services"}, "TableService", "ModuleScript", [=[
--[[
	TableService — Chess VS Checkers!
	სათამაშო მაგიდები: ლობის 8 მაგიდა + არენები (Quick Match / Bot მატჩებისთვის).
	  • სკამზე დაჯდომა (ProximityPrompt ან უბრალოდ შეხება)
	  • როცა ორივე სკამი დაკავებულია → 3 წამიანი ათვლა → TableReady სიგნალი
	  • მოთამაშეების დასმა / ლობიში დაბრუნება
	  • ბოტის რობოტი-ავატარი სკამზე
	  • სტატუსის დაფა მაგიდის თავზე + „Watch“ (Spectate) ღილაკი
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BotConfig = require(Shared.Config.BotConfig)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local LobbyBuilder = require(Services.LobbyBuilder)
local RemoteService = require(Services.RemoteService)

local TableService = {}
TableService.Tables = {} -- [id] = record
TableService.TableReady = Signal.new() -- (record, chessPlayer, checkersPlayer)
TableService.WatchRequested = Signal.new() -- (player, record)
TableService.PlayerSat = Signal.new() -- (player, record, side)

-- Main აყენებს: function(player): boolean — არის თუ არა მოთამაშე მატჩში
TableService.IsPlayerBusy = function(_player)
	return false
end

local SIDES = { "Chess", "Checkers" }
local arenaCount = 0
local savedJump = {}

---------------------------------------------------------------------------
-- სტატუსი
---------------------------------------------------------------------------
local function setStatus(record, text: string)
	local point = record.Model:FindFirstChild("StatusPoint")
	local gui = point and point:FindFirstChild("Status")
	local sub = gui and gui:FindFirstChild("Subtitle")
	if sub then
		sub.Text = text
	end
end

local function broadcastTables()
	local list = {}
	for _, r in TableService.Tables do
		if r.Kind == "Lobby" then
			table.insert(list, {
				Id = r.Id,
				Chess = r.Occupants.Chess and r.Occupants.Chess.DisplayName or nil,
				Checkers = r.Occupants.Checkers and r.Occupants.Checkers.DisplayName or nil,
				Live = r.MatchId ~= nil,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.Id < b.Id
	end)
	RemoteService.Get("TableStatus"):FireAllClients({ Tables = list })
end

local function refresh(record)
	local watch = record.Model:FindFirstChild("StatusPoint") and record.Model.StatusPoint:FindFirstChild("WatchPrompt")
	for _, side in SIDES do
		local seat = record.Seats[side]
		local p = seat:FindFirstChild("Prompt")
		if p then
			p.Enabled = record.Kind == "Lobby" and record.MatchId == nil and seat.Occupant == nil
		end
		seat.Disabled = record.Kind ~= "Lobby" and record.MatchId == nil
	end
	if watch then
		watch.Enabled = record.Kind == "Lobby" and record.MatchId ~= nil
	end

	if record.MatchId then
		setStatus(record, "LIVE — press E to watch!")
	elseif record.Countdown then
		setStatus(record, "Starting in " .. record.Countdown .. "…")
	elseif record.Kind == "Lobby" then
		local chess, checkers = record.Occupants.Chess, record.Occupants.Checkers
		if chess and not checkers then
			setStatus(record, "👑 " .. chess.DisplayName .. " waits for Checkers!")
		elseif checkers and not chess then
			setStatus(record, "" .. checkers.DisplayName .. " waits for 👑 Chess!")
		else
			setStatus(record, "Sit down to play!")
		end
	else
		setStatus(record, "Arena")
	end
	if record.Kind == "Lobby" then
		broadcastTables()
	end
end

---------------------------------------------------------------------------
-- ხტომის ბლოკი (მატჩის დროს მოთამაშე სკამიდან ვერ ადგება)
---------------------------------------------------------------------------
local function lockJump(humanoid: Humanoid, locked: boolean)
	if locked then
		if not savedJump[humanoid] then
			savedJump[humanoid] = { humanoid.JumpPower, humanoid.JumpHeight }
		end
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
	else
		local saved = savedJump[humanoid]
		if saved then
			humanoid.JumpPower = saved[1]
			humanoid.JumpHeight = saved[2]
			savedJump[humanoid] = nil
		else
			humanoid.JumpPower = 50
			humanoid.JumpHeight = 7.2
		end
	end
end

local function getHumanoid(player: Player): Humanoid?
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

---------------------------------------------------------------------------
-- ათვლა
---------------------------------------------------------------------------
local function bothSeated(record)
	local a, b = record.Occupants.Chess, record.Occupants.Checkers
	if not a or not b or a == b then
		return false
	end
	local ha, hb = getHumanoid(a), getHumanoid(b)
	return ha ~= nil and hb ~= nil and record.Seats.Chess.Occupant == ha and record.Seats.Checkers.Occupant == hb
end

local function tryCountdown(record)
	if record.Kind ~= "Lobby" or record.MatchId or record.Countdown or not bothSeated(record) then
		return
	end
	task.spawn(function()
		for i = GameConfig.Match.TableCountdown, 1, -1 do
			record.Countdown = i
			refresh(record)
			task.wait(1)
			if not bothSeated(record) or record.MatchId then
				record.Countdown = nil
				refresh(record)
				return
			end
		end
		record.Countdown = nil
		local chess, checkers = record.Occupants.Chess, record.Occupants.Checkers
		if TableService.IsPlayerBusy(chess) or TableService.IsPlayerBusy(checkers) then
			refresh(record)
			return
		end
		TableService.TableReady:Fire(record, chess, checkers)
	end)
end

---------------------------------------------------------------------------
-- რეგისტრაცია
---------------------------------------------------------------------------
local function register(model: Model)
	local record = {
		Id = model:GetAttribute("TableId"),
		Kind = model:GetAttribute("Kind"),
		Model = model,
		Anchor = model:FindFirstChild("BoardAnchor"),
		Seats = {
			Chess = model:FindFirstChild("ChessSeat"),
			Checkers = model:FindFirstChild("CheckersSeat"),
		},
		Occupants = {},
		MatchId = nil,
		Countdown = nil,
		InUse = false,
		BotModel = nil,
	}
	TableService.Tables[record.Id] = record

	for _, side in SIDES do
		local seat: Seat = record.Seats[side]
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local hum = seat.Occupant
			local player = hum and Players:GetPlayerFromCharacter(hum.Parent) or nil

			if record.MatchId then
				-- მატჩის დროს: თუ მონაწილე წამოდგა, ისევ ვსვამთ
				local expected = record.Occupants[side]
				if expected and player ~= expected then
					task.delay(0.2, function()
						if record.MatchId and record.Occupants[side] == expected and expected.Parent then
							local h = getHumanoid(expected)
							if h and seat.Occupant == nil then
								seat:Sit(h)
							end
						end
					end)
				end
				if player and player ~= expected and hum then
					hum.Sit = false
				end
				return
			end

			if player and TableService.IsPlayerBusy(player) then
				hum.Sit = false
				return
			end
			if player then
				-- იგივე მოთამაშე მეორე სკამიდან გადმოჯდა
				for _, other in SIDES do
					if other ~= side and record.Occupants[other] == player then
						record.Occupants[other] = nil
					end
				end
				TableService.PlayerSat:Fire(player, record, side)
			end
			record.Occupants[side] = player
			refresh(record)
			tryCountdown(record)
		end)

		local p = seat:FindFirstChild("Prompt")
		if p then
			p.Triggered:Connect(function(player)
				if record.MatchId or seat.Occupant or TableService.IsPlayerBusy(player) then
					return
				end
				local hum = getHumanoid(player)
				if hum and hum.Health > 0 then
					if hum.SeatPart then
						hum.Sit = false
						task.wait(0.1)
					end
					seat:Sit(hum)
				end
			end)
		end
	end

	local watch = model:FindFirstChild("StatusPoint") and model.StatusPoint:FindFirstChild("WatchPrompt")
	if watch then
		watch.Triggered:Connect(function(player)
			if record.MatchId then
				TableService.WatchRequested:Fire(player, record)
			end
		end)
	end

	refresh(record)
	return record
end

function TableService.Init(lobbyTables)
	for _, model in lobbyTables do
		register(model)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, r in TableService.Tables do
			for _, side in SIDES do
				if r.Occupants[side] == player and not r.MatchId then
					r.Occupants[side] = nil
					refresh(r)
				end
			end
		end
	end)
	Players.PlayerAdded:Connect(function()
		task.delay(2, broadcastTables)
	end)
end

---------------------------------------------------------------------------
-- არენები
---------------------------------------------------------------------------
function TableService.AcquireArena()
	for _, r in TableService.Tables do
		if r.Kind == "Arena" and not r.InUse then
			r.InUse = true
			return r
		end
	end
	if arenaCount >= GameConfig.Arena.Max then
		return nil
	end
	arenaCount += 1
	local model = LobbyBuilder.BuildArena(arenaCount)
	local record = register(model)
	record.InUse = true
	return record
end

-- მოთამაშე აღარ ითვლება ამ მაგიდის მონაწილედ (მაგ. ახალ მატჩზე გადავიდა)
function TableService.ForgetOccupant(record, player: Player)
	for _, side in SIDES do
		if record.Occupants[side] == player then
			record.Occupants[side] = nil
		end
	end
end

function TableService.MarkInMatch(record, matchId)
	record.MatchId = matchId
	record.InUse = true
	refresh(record)
end

function TableService.Release(record)
	record.MatchId = nil
	record.InUse = false
	record.Countdown = nil
	TableService.RemoveBot(record)
	for _, side in SIDES do
		local p = record.Occupants[side]
		local seat = record.Seats[side]
		if not (p and seat.Occupant and getHumanoid(p) == seat.Occupant) then
			record.Occupants[side] = nil
		end
	end
	if record.Kind == "Arena" then
		record.Occupants = {}
	end
	refresh(record)
end

---------------------------------------------------------------------------
-- მოთამაშეების დასმა / დაბრუნება
---------------------------------------------------------------------------
function TableService.SeatPlayer(player: Player, record, side: string)
	record.Occupants[side] = player
	local seat: Seat = record.Seats[side]
	task.spawn(function()
		for _ = 1, 20 do
			local hum = getHumanoid(player)
			local char = player.Character
			if hum and char and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart") then
				if seat.Occupant == hum then
					lockJump(hum, true)
					break
				end
				if hum.SeatPart and hum.SeatPart ~= seat then
					hum.Sit = false
					task.wait(0.1)
				end
				seat.Disabled = false
				char:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
				task.wait(0.05)
				seat:Sit(hum)
				task.wait(0.15)
				if seat.Occupant == hum then
					lockJump(hum, true)
					break
				end
			end
			task.wait(0.25)
		end
	end)
end

function TableService.Unseat(player: Player)
	local hum = getHumanoid(player)
	if hum then
		lockJump(hum, false)
		if hum.SeatPart then
			hum.Sit = false
		end
	end
end

function TableService.ReturnToLobby(player: Player)
	TableService.Unseat(player)
	task.delay(0.1, function()
		local char = player.Character
		if char then
			local offset = Vector3.new(math.random(-4, 4), 0, math.random(-3, 3))
			char:PivotTo(LobbyBuilder.GetSpawnCFrame() + offset)
		end
	end)
end

function TableService.StandUpAtTable(player: Player, record, side: string)
	TableService.Unseat(player)
	task.delay(0.15, function()
		local char = player.Character
		local seat = record.Seats[side]
		if char and seat then
			char:PivotTo(seat.CFrame * CFrame.new(0, 3, 4.5))
		end
	end)
end

---------------------------------------------------------------------------
-- 🤖 ბოტის რობოტი-ავატარი
---------------------------------------------------------------------------
local function botPart(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 🎭 4 უნიკალური AI პერსონაჟი („ცოცხალი“ ჭადრაკის ავტომატები)
--   NOVA  — მეგობრული ფაიფურის დროიდი (სპილოს ძვალი + ზღვისფერი ვიზორი, ანტენა)
--   VOLT  — საათის მექანიზმის დუელისტი (ფოლადი + სპილენძის გერები, ცილინდრი-ქუდი, მონოკლი)
--   BLAZE — შავი რაინდი (ჯავშანი, მხედრის ჩაფხუტი, ღვინისფერი ბუმბული და მოსასხამი)
--   OMEGA — დიდოსტატი (ობსიდიანი, სპილოს ძვლის ნიღაბი, მეფის გვირგვინი, რგოლი)
local BOT_STYLES = {
	Easy = { Body = Color3.fromRGB(236, 230, 216), Plate = Color3.fromRGB(205, 198, 182), Dark = Color3.fromRGB(46, 52, 54), Head = "Droid" },
	Medium = { Body = Color3.fromRGB(150, 154, 160), Plate = Color3.fromRGB(110, 114, 120), Dark = Color3.fromRGB(42, 40, 38), Head = "Clockwork" },
	Hard = { Body = Color3.fromRGB(38, 36, 38), Plate = Color3.fromRGB(70, 68, 72), Dark = Color3.fromRGB(16, 15, 16), Head = "Knight" },
	Expert = { Body = Color3.fromRGB(22, 20, 22), Plate = Color3.fromRGB(236, 228, 208), Dark = Color3.fromRGB(10, 10, 10), Head = "Grandmaster" },
}

function TableService.PlaceBot(record, side: string, levelId: string)
	TableService.RemoveBot(record)
	local level = BotConfig.Levels[levelId]
	local accent = Color3.fromHex(level.Color)
	local st = BOT_STYLES[levelId] or BOT_STYLES.Easy
	local seat: Seat = record.Seats[side]
	local base = seat.CFrame * CFrame.new(0, 0.3, 0.2)
	local SP, MT, GL = Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Glass
	local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
	local UPC = CFrame.Angles(0, 0, math.rad(90)) -- ცილინდრი ვერტიკალურად
	local FWD = CFrame.Angles(0, math.rad(90), 0) -- ცილინდრი წინ (დისკი მკერდზე)

	local m = Instance.new("Model")
	m.Name = "BotAvatar"
	-- 🦾 სხეული (საერთო სილუეტი, სხვადასხვა მასალით)
	botPart(m, "Torso", Vector3.new(2.1, 2.3, 1.3), base * CFrame.new(0, 1.75, 0.2), st.Body, SP)
	botPart(m, "Waist", Vector3.new(0.5, 1.7, 1.7), base * CFrame.new(0, 0.7, 0.2) * UPC, st.Dark, SP, CYL)
	botPart(m, "ChestPlate", Vector3.new(1.7, 1.2, 0.2), base * CFrame.new(0, 2.15, -0.5), st.Plate, if levelId == "Medium" then MT else SP)
	for _, x in { -1.3, 1.3 } do
		botPart(m, "Shoulder", Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(x, 2.75, 0.15), st.Plate, SP, BALL)
		botPart(m, "Arm", Vector3.new(0.48, 1.55, 0.48), base * CFrame.new(x, 1.95, -0.35) * CFrame.Angles(math.rad(42), 0, 0), st.Body, SP)
		botPart(m, "Hand", Vector3.new(0.55, 0.42, 0.62), base * CFrame.new(x * 0.85, 1.3, -1.05), st.Dark, SP)
	end
	botPart(m, "Neck", Vector3.new(0.35, 0.55, 0.55), base * CFrame.new(0, 3.1, 0.15) * UPC, st.Dark, SP, CYL)

	local head: BasePart
	local visorGlow: BasePart
	if st.Head == "Droid" then
		-- 🤖 NOVA
		head = botPart(m, "Head", Vector3.new(1.55, 1.55, 1.55), base * CFrame.new(0, 3.85, 0.1), st.Body, SP, BALL)
		botPart(m, "Visor", Vector3.new(1.25, 0.55, 0.3), base * CFrame.new(0, 3.9, -0.6), st.Dark, GL)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.95, 0.14, 0.32), base * CFrame.new(0, 3.9, -0.62), accent, SP)
		botPart(m, "Antenna", Vector3.new(0.6, 0.08, 0.08), base * CFrame.new(0, 4.85, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "AntennaTip", Vector3.new(0.26, 0.26, 0.26), base * CFrame.new(0, 5.2, 0.1), accent, SP, BALL)
		botPart(m, "Heart", Vector3.new(0.12, 0.5, 0.5), base * CFrame.new(0, 2.15, -0.62) * FWD, accent, SP, CYL)
		for _, x in { -0.8, 0.8 } do
			botPart(m, "Ear", Vector3.new(0.2, 0.55, 0.55), base * CFrame.new(x, 3.85, 0.1), st.Plate, SP, CYL)
		end
	elseif st.Head == "Clockwork" then
		-- ⚙️ VOLT
		head = botPart(m, "Head", Vector3.new(1.45, 1.3, 1.35), base * CFrame.new(0, 3.75, 0.1), st.Body, MT)
		botPart(m, "HatBrim", Vector3.new(0.12, 1.9, 1.9), base * CFrame.new(0, 4.46, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "Hat", Vector3.new(1.05, 1.15, 1.15), base * CFrame.new(0, 5.0, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "HatBand", Vector3.new(0.18, 1.18, 1.18), base * CFrame.new(0, 4.62, 0.1) * UPC, accent, MT, CYL)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.28, 0.28, 0.28), base * CFrame.new(-0.32, 3.85, -0.62), accent, SP, BALL)
		botPart(m, "Eye2", Vector3.new(0.28, 0.28, 0.28), base * CFrame.new(0.32, 3.85, -0.62), accent, SP, BALL)
		botPart(m, "Monocle", Vector3.new(0.06, 0.5, 0.5), base * CFrame.new(0.32, 3.85, -0.72) * FWD, accent, MT, CYL)
		botPart(m, "Mouth", Vector3.new(0.7, 0.08, 0.08), base * CFrame.new(0, 3.45, -0.68), st.Dark, SP)
		for k, g in { { -0.35, 2.3, 0.62 }, { 0.32, 1.95, 0.48 }, { 0.05, 1.65, 0.36 } } do
			botPart(m, "Gear" .. k, Vector3.new(0.1, g[3], g[3]), base * CFrame.new(g[1], g[2], -0.62) * FWD, accent, MT, CYL)
		end
	elseif st.Head == "Knight" then
		-- 🐴 BLAZE
		head = botPart(m, "Head", Vector3.new(1.3, 1.5, 1.4), base * CFrame.new(0, 3.9, 0.15), st.Body, MT)
		botPart(m, "Snout", Vector3.new(0.9, 0.7, 0.9), base * CFrame.new(0, 3.55, -0.65) * CFrame.Angles(math.rad(18), 0, 0), st.Body, MT)
		botPart(m, "Visor", Vector3.new(1.05, 0.16, 0.12), base * CFrame.new(0, 4.05, -0.72), st.Dark, SP)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.8, 0.07, 0.14), base * CFrame.new(0, 4.05, -0.74), accent, SP)
		botPart(m, "Plume", Vector3.new(0.26, 0.6, 1.7), base * CFrame.new(0, 4.85, 0.35) * CFrame.Angles(math.rad(-12), 0, 0), accent, Enum.Material.Fabric)
		for _, x in { -0.42, 0.42 } do
			local ear = botPart(m, "Ear", Vector3.new(0.18, 0.5, 0.3), base * CFrame.new(x, 4.75, -0.05), st.Body, MT)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Wedge
			mesh.Parent = ear
		end
		botPart(m, "Cape", Vector3.new(2.3, 2.8, 0.12), base * CFrame.new(0, 1.7, 0.95) * CFrame.Angles(math.rad(-6), 0, 0), accent:Lerp(Color3.new(0, 0, 0), 0.35), Enum.Material.Fabric)
	else
		-- 👑 OMEGA
		head = botPart(m, "Head", Vector3.new(1.4, 1.65, 1.4), base * CFrame.new(0, 3.9, 0.12), st.Body, SP)
		botPart(m, "Mask", Vector3.new(1.15, 1.25, 0.2), base * CFrame.new(0, 3.88, -0.56), st.Plate, SP)
		botPart(m, "Visor", Vector3.new(0.95, 0.18, 0.08), base * CFrame.new(0, 4.02, -0.68), st.Dark, SP)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.7, 0.06, 0.1), base * CFrame.new(0, 4.02, -0.71), Color3.fromRGB(70, 150, 140), SP)
		botPart(m, "CrownBand", Vector3.new(0.3, 1.45, 1.45), base * CFrame.new(0, 4.82, 0.12) * UPC, st.Plate, SP, CYL)
		for k = 0, 5 do
			local a = math.rad(k * 60)
			botPart(m, "CrownSpike", Vector3.new(0.2, 0.4, 0.2), base * CFrame.new(math.cos(a) * 0.62, 5.1, 0.12 + math.sin(a) * 0.62), st.Plate, SP)
		end
		botPart(m, "CrossV", Vector3.new(0.16, 0.6, 0.16), base * CFrame.new(0, 5.35, 0.12), st.Plate, SP)
		botPart(m, "CrossH", Vector3.new(0.44, 0.14, 0.16), base * CFrame.new(0, 5.42, 0.12), st.Plate, SP)
		local halo = botPart(m, "Halo", Vector3.new(0.06, 2.4, 2.4), base * CFrame.new(0, 4.4, 0.75) * FWD, st.Plate, SP, CYL)
		halo.Transparency = 0.55
		for r = 0, 2 do
			for c = 0, 3 do
				local lightSq = (r + c) % 2 == 0
				botPart(m, "Square", Vector3.new(0.36, 0.36, 0.06), base * CFrame.new(-0.54 + c * 0.36, 2.5 - r * 0.36, -0.62), if lightSq then st.Plate else st.Dark, SP)
			end
		end
	end
	local glowLight = Instance.new("PointLight")
	glowLight.Color = visorGlow.Color
	glowLight.Range = 7
	glowLight.Brightness = 0.8
	glowLight.Parent = visorGlow
	visorGlow:SetAttribute("BaseColor", visorGlow.Color:ToHex())
	local color = accent

	-- სახელი
	local tagGui = Instance.new("BillboardGui")
	tagGui.Name = "NameTag"
	tagGui.Size = UDim2.new(7, 0, 1.3, 0)
	tagGui.StudsOffset = Vector3.new(0, 2.9, 0)
	tagGui.LightInfluence = 0
	tagGui.Adornee = head
	tagGui.Parent = head
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.fromScale(1, 1)
	name.Font = Enum.Font.GothamBlack
	name.TextScaled = true
	name.TextColor3 = color
	name.Text = level.Emoji .. " " .. level.Name .. "  ·  AI"
	name.Parent = tagGui
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(11, 11, 11)
	s.Parent = name

	-- რეაქცია (😮 / 😎) — მცირე ხნით ჩნდება თავს ზემოთ
	local reaction = Instance.new("BillboardGui")
	reaction.Name = "Reaction"
	reaction.Size = UDim2.new(2.4, 0, 2.4, 0)
	reaction.StudsOffset = Vector3.new(1.6, 1.6, 0)
	reaction.LightInfluence = 0
	reaction.Enabled = false
	reaction.Adornee = head
	reaction.Parent = head
	local emoji = Instance.new("TextLabel")
	emoji.Name = "Emoji"
	emoji.BackgroundTransparency = 1
	emoji.Size = UDim2.fromScale(1, 1)
	emoji.TextScaled = true
	emoji.Font = Enum.Font.GothamBold
	emoji.Text = ""
	emoji.Parent = reaction

	m.Parent = record.Model
	CollectionService:AddTag(m, "Bob")
	m:SetAttribute("BobHeight", 0.12)
	m:SetAttribute("BobSpeed", 1.6)
	record.BotModel = m
	record.BotLevel = levelId
	return m
end

function TableService.SetBotFace(record, emoji: string)
	local m = record.BotModel
	local head = m and m:FindFirstChild("Head")
	local reaction = head and head:FindFirstChild("Reaction")
	if not reaction then
		return
	end
	local level = record.BotLevel and BotConfig.Levels[record.BotLevel]
	local visor = m:FindFirstChild("VisorGlow")
	if level and emoji == level.Emoji then
		reaction.Enabled = false
		if visor then
			visor.Color = Color3.fromHex(visor:GetAttribute("BaseColor") or level.Color)
		end
		return
	end
	reaction.Emoji.Text = emoji
	reaction.Enabled = true
	if visor then
		visor.Color = Color3.new(1, 1, 1)
	end
end

function TableService.RemoveBot(record)
	if record.BotModel then
		record.BotModel:Destroy()
		record.BotModel = nil
	end
	record.BotLevel = nil
end

return TableService
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client"}, "ClientMain", "LocalScript", [=[
--[[
	ClientMain — Chess VS Checkers! კლიენტის გამშვები.
	ყველა UI და Controller მოდულს ტვირთავს, შემდეგ იძახებს Init() → Start().
	მოდული, რომელიც ჯერ არ არის დაწერილი (ცარიელი შაბლონი), უბრალოდ გამოტოვდება.
]]

local Client = script.Parent
local UI = Client:WaitForChild("UI")
local Controllers = Client:WaitForChild("Controllers")

local ORDER = {
	UI:WaitForChild("UIKit"),
	UI:WaitForChild("Notifications"),
	Controllers:WaitForChild("ProfileController"),
	Controllers:WaitForChild("SoundController"),
	Controllers:WaitForChild("EffectsController"),
	Controllers:WaitForChild("CameraController"),
	Controllers:WaitForChild("BoardRenderer"),
	Controllers:WaitForChild("InputController"),
	UI:WaitForChild("PlayMenu"),
	UI:WaitForChild("ResultsUI"),
	UI:WaitForChild("SettingsUI"),
	UI:WaitForChild("ShopUI"),
	UI:WaitForChild("InventoryUI"),
	UI:WaitForChild("QuestsUI"),
	UI:WaitForChild("DailyRewardUI"),
	UI:WaitForChild("CodesUI"),
	UI:WaitForChild("FactionUI"),
	UI:WaitForChild("HUD"),
	UI:WaitForChild("MatchHUD"),
	UI:WaitForChild("WelcomeUI"),
	Controllers:WaitForChild("LobbyController"),
}

-- სხვა მოდულები (ეტაპი 3–4), თუ არსებობს
for _, folder in { Controllers, UI } do
	for _, m in folder:GetChildren() do
		if m:IsA("ModuleScript") and not table.find(ORDER, m) then
			table.insert(ORDER, m)
		end
	end
end

local loaded = {}
for _, module in ORDER do
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" then
		table.insert(loaded, { Name = module.Name, Module = result })
	elseif not ok then
		warn("[ClientMain] " .. module.Name .. ": " .. tostring(result))
	end
end

for _, entry in loaded do
	if type(entry.Module.Init) == "function" then
		local ok, err = pcall(entry.Module.Init)
		if not ok then
			warn("[ClientMain] " .. entry.Name .. ".Init: " .. tostring(err))
		end
	end
end
for _, entry in loaded do
	if type(entry.Module.Start) == "function" then
		task.spawn(function()
			local ok, err = pcall(entry.Module.Start)
			if not ok then
				warn("[ClientMain] " .. entry.Name .. ".Start: " .. tostring(err))
			end
		end)
	end
end

print("♟️ Chess VS Checkers! client ready")
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "BoardRenderer", "ModuleScript", [=[
--[[
	BoardRenderer — Chess VS Checkers!
	3D დაფა და ფიგურები მატჩის დროს (ხატავს კლიენტი → გლუვი ანიმაციები, თითოეულს თავისი დაფის თემა).

	• Start(data) / Stop()                 — დაფის აგება / წაშლა მაგიდაზე
	• Enqueue(eventPayload) / EnqueueState — სერვერის მოვლენები რიგში: ჯერ ანიმაცია, მერე ზუსტი სინქრონიზაცია
	• SetLayer(name, markers)              — მონიშვნები (სვლები, BONK, ფარი, უნარის სამიზნეები...)
	• SquareAt(screenPosition)             — რომელ უჯრაზე დააჭირა მოთამაშემ
	სიგნალები: StateApplied(state), EventPlayed(event, payload)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PieceFactory = require(Shared.Visual.PieceFactory)
local BoardThemes = require(Shared.Visual.BoardThemes)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local Signal = require(Shared.Util.Signal)

local Controllers = script.Parent
local EffectsController = require(Controllers.EffectsController)
local SoundController = require(Controllers.SoundController)
local CameraController = require(Controllers.CameraController)

local BoardRenderer = {}
BoardRenderer.StateApplied = Signal.new()
BoardRenderer.EventPlayed = Signal.new()
BoardRenderer.Active = false
BoardRenderer.Speed = 1

local SIZE = BalanceConfig.BoardSize
local PIECE_Y = 0.14
local M = Enum.Material

local ctx = nil -- { MatchId, BoardCF, T, Theme, Skins, YourSide, TableModel }
local root: Folder? = nil
local tilesFolder, piecesFolder, markersFolder, specialsFolder, benchFolder, frameFolder
local tiles = {} -- [idx] = Part
local pieces = {} -- [id] = entry
local specials = {} -- [idx] = { Model, Type, Anim }
local goo = {} -- [idx] = Part
local layers = {} -- [layerName] = { markers }
local animated = {} -- { { Part, Base, Kind, Phase } }
local queue = {}
local pumping = false
local latestState = nil
local benchSignature = ""
local currentMin, currentMax = 1, SIZE
local decorHidden = {}
local renderConn = nil

local HEIGHTS = { King = 3.6, Queen = 3.1, Bishop = 3.2, Rook = 2.6, Knight = 2.4, Pawn = 2.05, Man = 0.45, Dame = 1.15 }

---------------------------------------------------------------------------
-- კოორდინატები
---------------------------------------------------------------------------
local function idxOf(x: number, y: number): number
	return (y - 1) * SIZE + x
end

local function xyOf(i: number): (number, number)
	return (i - 1) % SIZE + 1, (i - 1) // SIZE + 1
end

local function tileCF(x: number, y: number): CFrame
	local T = ctx.T
	return ctx.BoardCF * CFrame.new((x - 4.5) * T, 0, -(y - 4.5) * T)
end

local function pieceCF(x: number, y: number, side: string): CFrame
	local rot = if side == "Checkers" then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	return tileCF(x, y) * CFrame.new(0, PIECE_Y, 0) * rot
end

function BoardRenderer.TileCFrame(i: number): CFrame
	local x, y = xyOf(i)
	return tileCF(x, y)
end

function BoardRenderer.TilePosition(i: number): Vector3
	return BoardRenderer.TileCFrame(i).Position
end

---------------------------------------------------------------------------
-- ანიმაციის დამხმარეები
---------------------------------------------------------------------------
local function animate(duration: number, fn)
	duration = duration / BoardRenderer.Speed
	local t0 = os.clock()
	while true do
		local a = math.min(1, (os.clock() - t0) / duration)
		fn(a)
		if a >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
end

local function easeInOut(a: number): number
	if a < 0.5 then
		return 4 * a * a * a
	end
	return 1 - (-2 * a + 2) ^ 3 / 2
end

local function easeOut(a: number): number
	return 1 - (1 - a) ^ 3
end

local function moveModel(model: Model, fromCF: CFrame, toCF: CFrame, duration: number, arc: number, spins: number?)
	animate(duration, function(a)
		if not model.Parent then
			return
		end
		local e = easeInOut(a)
		local cf = fromCF:Lerp(toCF, e)
		local h = arc * 4 * e * (1 - e)
		local rot = if spins then CFrame.Angles(0, spins * math.pi * 2 * e, 0) else CFrame.identity
		model:PivotTo((cf + Vector3.new(0, h, 0)) * rot)
	end)
	if model.Parent then
		model:PivotTo(toCF)
	end
end

local function pop(model: Model, from: number, duration: number?)
	local base = model:GetScale()
	animate(duration or 0.25, function(a)
		if model.Parent then
			local s = from + (1 - from) * easeOut(a)
			model:ScaleTo(math.max(0.05, base * s))
		end
	end)
end

local function parallel(fns)
	local remaining = #fns
	local thread = coroutine.running()
	local waiting = false
	for _, fn in fns do
		task.spawn(function()
			pcall(fn)
			remaining -= 1
			if remaining == 0 and waiting then
				task.spawn(thread)
			end
		end)
	end
	if remaining > 0 then
		waiting = true
		coroutine.yield()
	end
end

-- 🎬 „მაგიდის“ ანიმაციები: აწევა → სრიალი → დადება (მშვიდი, ნამდვილი დაფის შეგრძნება)
local lastFromPos: Vector3? = nil

local function liftGlide(model: Model, fromCF: CFrame, toCF: CFrame, duration: number, lift: number)
	animate(duration, function(a)
		if not model.Parent then
			return
		end
		local cf = fromCF:Lerp(toCF, easeInOut(a))
		local h = lift * math.clamp(math.min(a / 0.22, (1 - a) / 0.22), 0, 1)
		model:PivotTo(cf + Vector3.new(0, h, 0))
	end)
	if model.Parent then
		model:PivotTo(toCF)
	end
end

local function settle(model: Model, cf: CFrame)
	animate(0.1, function(a)
		if model.Parent then
			model:PivotTo(cf - Vector3.new(0, math.sin(a * math.pi) * 0.06, 0))
		end
	end)
	if model.Parent then
		model:PivotTo(cf)
	end
end

-- აყვანილი ფიგურა გვერდზე ეცემა (ფუძის კიდის გარშემო)
local function topple(model: Model, dir: Vector3, duration: number)
	local base = model:GetPivot()
	local axis = Vector3.new(0, 1, 0):Cross(dir)
	if axis.Magnitude < 0.01 then
		axis = Vector3.new(1, 0, 0)
	end
	local pivot = base.Position + dir * 0.75
	animate(duration, function(a)
		if model.Parent then
			local rot = CFrame.fromAxisAngle(axis.Unit, (a * a) * math.rad(86))
			model:PivotTo(CFrame.new(pivot) * rot * CFrame.new(-pivot) * base)
		end
	end)
end

local function fadeOut(model: Model, duration: number)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(list, { d, d.Transparency })
		end
	end
	animate(duration, function(a)
		for _, item in list do
			item[1].Transparency = item[2] + (1 - item[2]) * a
		end
	end)
end

---------------------------------------------------------------------------
-- 🏰 დამხმარეები: Part-ები
---------------------------------------------------------------------------
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function surfaceIcon(p: BasePart, text: string, transparency: number?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.CanvasSize = Vector2.new(100, 100)
	gui.LightInfluence = 0
	gui.Parent = p
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Text = text
	l.TextScaled = true
	l.TextTransparency = transparency or 0
	l.Font = Enum.Font.GothamBlack
	l.Parent = gui
	return gui
end

---------------------------------------------------------------------------
-- დაფა
---------------------------------------------------------------------------
local function findTableModel(tableId: string)
	for _, d in workspace:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("TableId") == tableId then
			return d
		end
	end
	return nil
end

local hiddenGuis = {}
local signConn = nil
local function hideIfNear(d: Instance)
	if not ctx then
		return
	end
	if (d:IsA("BillboardGui") and d.Name ~= "Reaction") or d:IsA("ProximityPrompt") then -- ბოტის რეაქცია (😮) რჩება
		local adornee = if d:IsA("BillboardGui") then d.Adornee else nil
		local holder = if adornee and adornee:IsA("BasePart") then adornee else d:FindFirstAncestorWhichIsA("BasePart")
		-- მოთამაშეების სახელების წარწერებიც (თავზე) იმალება — დაფას აღარ ფარავს
		if holder and (holder.Position - ctx.BoardCF.Position).Magnitude < 60 and d.Enabled then
			hiddenGuis[d] = true
			d.Enabled = false
		end
	end
end

local function setSignsHidden(hidden: boolean)
	if hidden and ctx then
		-- ⚡ ერთხელ ვამოწმებთ ყველაფერს, შემდეგ მხოლოდ ახლად გაჩენილს (ადრე ყოველ 0.5 წამში — FPS-ს აგდებდა)
		for _, d in workspace:GetDescendants() do
			hideIfNear(d)
		end
		if not signConn then
			signConn = workspace.DescendantAdded:Connect(function(d)
				task.defer(hideIfNear, d)
			end)
		end
	else
		if signConn then
			signConn:Disconnect()
			signConn = nil
		end
		for d in hiddenGuis do
			if d.Parent then
				d.Enabled = true
			end
		end
		table.clear(hiddenGuis)
	end
end

local function setDecorHidden(hidden: boolean)
	setSignsHidden(hidden)
	if hidden and ctx and ctx.TableModel then
		local decor = ctx.TableModel:FindFirstChild("DecorBoard")
		if decor then
			for _, p in decor:GetChildren() do
				if p:IsA("BasePart") then
					decorHidden[p] = p.Transparency
					p.Transparency = 1
				end
			end
		end
	else
		for p, t in decorHidden do
			if p.Parent then
				p.Transparency = t
			end
		end
		table.clear(decorHidden)
	end
end

local function buildBoard()
	local T = ctx.T
	local theme = ctx.Theme
	local half = SIZE * T / 2
	
	-- 🟫 დაფის „სხეული“ (უჯრებს შორის მუქი ხაზები ამ ფენიდან ჩანს)
	part(frameFolder, "Base", Vector3.new(SIZE * T + 0.2, 0.36, SIZE * T + 0.2), ctx.BoardCF * CFrame.new(0, -0.1, 0), theme.Grout or theme.Frame, M.SmoothPlastic)

	-- უჯრები (ოდნავ ამოწეული, პრიალა)
	local gap = 0.03
	for y = 1, SIZE do
		for x = 1, SIZE do
			local dark = (x + y) % 2 == 0
			local t = part(tilesFolder, "Tile", Vector3.new(T - gap, 0.22, T - gap), tileCF(x, y) * CFrame.new(0, 0.03, 0),
				if dark then theme.Dark else theme.Light, if dark then theme.DarkMat else theme.LightMat)
			t.Reflectance = 0.02
			t.CanQuery = true
			t:SetAttribute("Idx", idxOf(x, y))
			tiles[idxOf(x, y)] = t
		end
	end

	-- 🖼️ ამოწეული ჩარჩო + ოქროს ზოლი + კუთხეები
	local w = 1.0
	for _, def in {
		{ Vector3.new(SIZE * T + w * 2, 0.5, w), CFrame.new(0, 0.05, half + w / 2) },
		{ Vector3.new(SIZE * T + w * 2, 0.5, w), CFrame.new(0, 0.05, -half - w / 2) },
		{ Vector3.new(w, 0.5, SIZE * T), CFrame.new(half + w / 2, 0.05, 0) },
		{ Vector3.new(w, 0.5, SIZE * T), CFrame.new(-half - w / 2, 0.05, 0) },
	} do
		part(frameFolder, "Frame", def[1], ctx.BoardCF * def[2], theme.Frame, theme.FrameMat)
	end


	-- 💡 რბილი, თანაბარი სინათლე დაფაზე (ჩრდილების და ბრწყინვის გარეშე)
	local lamp = part(frameFolder, "BoardLight", Vector3.new(0.2, 0.2, 0.2), ctx.BoardCF * CFrame.new(0, 10, 0), Color3.new(1, 1, 1), M.SmoothPlastic)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Range = 20
	glow.Brightness = 0.9
	glow.Color = Color3.fromRGB(255, 242, 224)
	glow.Shadows = false
	glow.Parent = lamp

	-- კოორდინატები (ჩარჩოზე)
	local letters = "ABCDEFGH"
	for i = 1, SIZE do
		for _, spec in {
			{ string.sub(letters, i, i), CFrame.new((i - 4.5) * T, 0.32, half + w / 2) },
			{ tostring(i), CFrame.new(-half - w / 2, 0.32, -(i - 4.5) * T) },
		} do
			local p = part(frameFolder, "Coord", Vector3.new(0.6, 0.02, 0.6), ctx.BoardCF * spec[2], theme.Frame, M.SmoothPlastic)
			p.Transparency = 1
			local gui = surfaceIcon(p, spec[1])
			local label = gui:FindFirstChildOfClass("TextLabel")
			label.TextColor3 = theme.Coord or Color3.fromRGB(236, 236, 236)
			label.Font = Enum.Font.GothamBlack
		end
	end
end

---------------------------------------------------------------------------
-- ✨ მაგიური უჯრები
---------------------------------------------------------------------------
local TILE_STYLE = {
	Crown = { Color = Color3.fromRGB(150, 150, 150), Icon = "♛", Transparency = 0.5 },
	Crystal = { Color = Color3.fromRGB(200, 200, 200), Icon = "", Transparency = 0.55 },
	Portal = { Color = Color3.fromRGB(110, 110, 110), Icon = "◎", Transparency = 0.35 },
	Ice = { Color = Color3.fromRGB(215, 215, 215), Icon = "❄", Transparency = 0.35 },
	Mystery = { Color = Color3.fromRGB(130, 130, 130), Icon = "?", Transparency = 0.5 },
}

local function removeSpecial(i: number)
	local s = specials[i]
	if s then
		s.Model:Destroy()
		specials[i] = nil
	end
	for k = #animated, 1, -1 do
		if animated[k].Idx == i then
			table.remove(animated, k)
		end
	end
end

local function createSpecial(i: number, tileType: string, active: boolean)
	removeSpecial(i)
	local T = ctx.T
	local style = TILE_STYLE[tileType]
	if not style then
		return
	end
	local m = Instance.new("Model")
	m.Name = tileType
	local cf = BoardRenderer.TileCFrame(i)
	local inset
	if tileType == "Crown" then
		-- 👑 ცენტრი: მხოლოდ ოქროს ჩარჩო + მკრთალი გვირგვინი (უჯრის ფერი ჩანს)
		local L, bw = T * 0.86, 0.09
		for _, o in {
			{ Vector3.new(L, 0.03, bw), CFrame.new(0, 0, L / 2 - bw / 2) },
			{ Vector3.new(L, 0.03, bw), CFrame.new(0, 0, -L / 2 + bw / 2) },
			{ Vector3.new(bw, 0.03, L), CFrame.new(L / 2 - bw / 2, 0, 0) },
			{ Vector3.new(bw, 0.03, L), CFrame.new(-L / 2 + bw / 2, 0, 0) },
		} do
			part(m, "Edge", o[1], cf * CFrame.new(0, 0.155, 0) * o[2], style.Color, M.SmoothPlastic).Transparency = 0.25
		end
		inset = part(m, "Inset", Vector3.new(T * 0.7, 0.02, T * 0.7), cf * CFrame.new(0, 0.15, 0), style.Color, M.SmoothPlastic)
		inset.Transparency = 1
		surfaceIcon(inset, "👑", 0.55)
	else
		inset = part(m, "Inset", Vector3.new(T * 0.9, 0.04, T * 0.9), cf * CFrame.new(0, 0.15, 0), style.Color, M.SmoothPlastic)
		inset.Transparency = style.Transparency
		if style.Icon ~= "" then
			surfaceIcon(inset, style.Icon, 0.15)
		end
	end
	if tileType == "Crystal" then
		local c = part(m, "Gem", Vector3.new(0.7, 0.7, 0.7), cf * CFrame.new(0, 1.1, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), style.Color, M.SmoothPlastic)
		local l = Instance.new("PointLight")
		l.Color = style.Color
		l.Range = 8
		l.Brightness = 1.5
		l.Parent = c
		table.insert(animated, { Idx = i, Part = c, Base = cf * CFrame.new(0, 1.1, 0), Kind = "Spin", Phase = math.random() * 6 })
	elseif tileType == "Mystery" then
		local box = part(m, "Box", Vector3.new(0.9, 0.9, 0.9), cf * CFrame.new(0, 1.1, 0), style.Color, M.SmoothPlastic)
		for _, face in Enum.NormalId:GetEnumItems() do
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.CanvasSize = Vector2.new(60, 60)
			gui.Parent = box
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, 1)
			l.Text = "?"
			l.TextScaled = true
			l.Font = Enum.Font.GothamBlack
			l.TextColor3 = Color3.new(1, 1, 1)
			l.Parent = gui
		end
		table.insert(animated, { Idx = i, Part = box, Base = cf * CFrame.new(0, 1.1, 0), Kind = "Spin", Phase = math.random() * 6 })
	elseif tileType == "Portal" then
		local ring = part(m, "Ring", Vector3.new(0.12, T * 0.8, T * 0.8), cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), style.Color, M.SmoothPlastic, Enum.PartType.Cylinder)
		ring.Transparency = 0.2
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(style.Color)
		e.LightEmission = 1
		e.Rate = 8
		e.Lifetime = NumberRange.new(0.6, 1)
		e.Speed = NumberRange.new(1, 2)
		e.Size = NumberSequence.new(0.35, 0)
		e.EmissionDirection = Enum.NormalId.Right
		e.Parent = ring
	end
	m.Parent = specialsFolder
	specials[i] = { Model = m, Type = tileType, Active = active }
	BoardRenderer.SetSpecialActive(i, active)
end

function BoardRenderer.SetSpecialActive(i: number, active: boolean)
	local s = specials[i]
	if not s then
		return
	end
	s.Active = active
	for _, p in s.Model:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Gem" or p.Name == "Box") then
			p.Transparency = if active then 0 else 0.85
			local l = p:FindFirstChildOfClass("PointLight")
			if l then
				l.Enabled = active
			end
		end
	end
end

local function setGoo(i: number, on: boolean)
	if on and not goo[i] then
		local cf = BoardRenderer.TileCFrame(i)
		local g = part(specialsFolder, "Goo", Vector3.new(ctx.T * 0.85, 0.35, ctx.T * 0.85), cf * CFrame.new(0, 0.2, 0), Color3.fromRGB(205, 205, 205), M.Glass)
		g.Transparency = 0.25
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = g
		goo[i] = g
	elseif not on and goo[i] then
		goo[i]:Destroy()
		goo[i] = nil
	end
end

---------------------------------------------------------------------------
-- 🎯 მონიშვნები
---------------------------------------------------------------------------
local MARKER = {
	Move = { Color = Color3.fromRGB(30, 34, 36), Style = "Dot", Transparency = 0.45 },
	Capture = { Color = Color3.fromRGB(150, 36, 48), Style = "Outline" },
	Shield = { Color = Color3.fromRGB(235, 228, 210), Style = "Outline" },
	Ability = { Color = Color3.fromRGB(40, 92, 98), Style = "Outline" },
	From = { Color = Color3.fromRGB(40, 92, 98), Style = "Outline" },
	Select = { Color = Color3.fromRGB(64, 132, 128), Style = "Fill", Transparency = 0.35 },
	Hover = { Color = Color3.fromRGB(255, 255, 255), Style = "Fill", Transparency = 0.8 },
	LastMove = { Color = Color3.fromRGB(96, 150, 140), Style = "Fill", Transparency = 0.55 },
	Danger = { Color = Color3.fromRGB(165, 40, 45), Style = "Fill", Transparency = 0.45 },
	Warning = { Color = Color3.fromRGB(150, 60, 50), Style = "Fill", Transparency = 0.6 },
}

local function makeMarker(kind: string, i: number)
	local def = MARKER[kind] or MARKER.Move
	local T = ctx.T
	local cf = BoardRenderer.TileCFrame(i) * CFrame.new(0, 0.17, 0)
	local m = Instance.new("Model")
	m.Name = "Marker_" .. kind
	if def.Style == "Dot" then
		local dot = part(m, "Dot", Vector3.new(0.06, T * 0.32, T * 0.32), cf * CFrame.Angles(0, 0, math.rad(90)), def.Color, M.SmoothPlastic, Enum.PartType.Cylinder)
		dot.Transparency = def.Transparency or 0
	elseif def.Style == "Fill" then
		local p = part(m, "Fill", Vector3.new(T * 0.96, 0.03, T * 0.96), cf, def.Color, M.SmoothPlastic)
		p.Transparency = def.Transparency or 0.5
	else
		local b = 0.14
		local L = T * 0.94
		for _, o in {
			{ Vector3.new(L, 0.1, b), CFrame.new(0, 0, L / 2 - b / 2) },
			{ Vector3.new(L, 0.1, b), CFrame.new(0, 0, -L / 2 + b / 2) },
			{ Vector3.new(b, 0.1, L), CFrame.new(L / 2 - b / 2, 0, 0) },
			{ Vector3.new(b, 0.1, L), CFrame.new(-L / 2 + b / 2, 0, 0) },
		} do
			part(m, "Edge", o[1], cf * o[2], def.Color, M.SmoothPlastic)
		end
		local fill = part(m, "Fill", Vector3.new(L, 0.02, L), cf, def.Color, M.SmoothPlastic)
		fill.Transparency = 0.75
	end
	m.Parent = markersFolder
	return m
end

-- markers = { { Idx = n, Kind = "Move" }, ... }
function BoardRenderer.SetLayer(name: string, markers)
	local old = layers[name]
	if old then
		for _, m in old do
			m:Destroy()
		end
	end
	layers[name] = {}
	if not ctx or not markers then
		return
	end
	for _, mk in markers do
		local x, y = xyOf(mk.Idx)
		if x >= currentMin and x <= currentMax and y >= currentMin and y <= currentMax then
			table.insert(layers[name], makeMarker(mk.Kind, mk.Idx))
		end
	end
end

local function clearLayers()
	for name in layers do
		BoardRenderer.SetLayer(name, nil)
	end
end

---------------------------------------------------------------------------
-- ♟️ ფიგურები
---------------------------------------------------------------------------
local function skinFor(side: string): string
	return ctx.Skins and ctx.Skins[side] or "Classic"
end

local function heightOf(kind: string, stack: number): number
	if kind == "Man" then
		return 0.45 * stack
	elseif kind == "Dame" then
		return 0.45 * stack + 0.7
	end
	return HEIGHTS[kind] or 2
end

local function setShield(entry, on: boolean)
	if on and not entry.Bubble then
		local h = heightOf(entry.Kind, entry.Stack)
		local root = entry.Model.PrimaryPart
		local b = Instance.new("Part")
		b.Name = "ShieldBubble"
		b.Size = Vector3.new(2.1, h + 0.7, 2.1)
		b.CFrame = root.CFrame * CFrame.new(0, (h + 0.7) / 2 - 0.1, 0)
		b.Color = Color3.fromRGB(179, 179, 179)
		b.Material = M.ForceField
		b.Anchored = false
		b.CanCollide = false
		b.CanQuery = false
		b.CanTouch = false
		b.Massless = true
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = b
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = b
		w.Parent = b
		b.Parent = entry.Model
		entry.Bubble = b
	elseif not on and entry.Bubble then
		entry.Bubble:Destroy()
		entry.Bubble = nil
	end
end

local function setFrozen(entry, on: boolean)
	if on and not entry.Ice then
		local h = heightOf(entry.Kind, entry.Stack)
		local root = entry.Model.PrimaryPart
		local c = Instance.new("Part")
		c.Name = "IceCube"
		c.Size = Vector3.new(1.95, h + 0.35, 1.95)
		c.CFrame = root.CFrame * CFrame.new(0, (h + 0.35) / 2, 0)
		c.Color = Color3.fromRGB(227, 227, 227)
		c.Material = M.Glass
		c.Transparency = 0.45
		c.Anchored = false
		c.CanCollide = false
		c.CanQuery = false
		c.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = c
		w.Parent = c
		c.Parent = entry.Model
		entry.Ice = c
	elseif not on and entry.Ice then
		entry.Ice:Destroy()
		entry.Ice = nil
	end
end

local function createPiece(p)
	local model = PieceFactory.Build(p.Kind, skinFor(p.Side), { Stack = p.Stack })
	model:SetAttribute("PieceId", p.Id)
	model:PivotTo(pieceCF(p.X, p.Y, p.Side))
	model.Parent = piecesFolder
	local entry = { Model = model, Kind = p.Kind, Stack = p.Stack, Side = p.Side, X = p.X, Y = p.Y, HP = p.HP }
	pieces[p.Id] = entry
	return entry
end

local function rebuildPiece(id: number, kind: string?, stack: number?)
	local entry = pieces[id]
	if not entry then
		return nil
	end
	local cf = entry.Model:GetPivot()
	local hadShield = entry.Bubble ~= nil
	local hadIce = entry.Ice ~= nil
	entry.Model:Destroy()
	local p = { Id = id, Kind = kind or entry.Kind, Stack = stack or entry.Stack, Side = entry.Side, X = entry.X, Y = entry.Y, HP = entry.HP }
	local fresh = createPiece(p)
	fresh.Model:PivotTo(cf)
	setShield(fresh, hadShield and fresh.Stack == 1)
	setFrozen(fresh, hadIce)
	return fresh
end

local function destroyPiece(id: number)
	local entry = pieces[id]
	if entry then
		entry.Model:Destroy()
		pieces[id] = nil
	end
end

---------------------------------------------------------------------------
-- 💺 სკამი (Bench) — BONK-ებული ფიგურები დაფის გვერდით
---------------------------------------------------------------------------
local function benchCF(side: string, index: number): CFrame
	local T = ctx.T
	local col = (index - 1) // 8
	local row = (index - 1) % 8
	local x = (SIZE / 2 * T + 2.2 + col * 1.5) * (if side == "Chess" then -1 else 1)
	local z = (row - 3.5) * T * 0.9
	return ctx.BoardCF * CFrame.new(x, -0.2, z) * (if side == "Checkers" then CFrame.Angles(0, math.pi, 0) else CFrame.identity)
end

local function syncBench(bench)
	local sig = table.concat(bench.Chess, ",") .. "|" .. table.concat(bench.Checkers, ",")
	if sig == benchSignature then
		return
	end
	benchSignature = sig
	benchFolder:ClearAllChildren()
	for _, side in { "Chess", "Checkers" } do
		for i, kind in bench[side] do
			if i > 16 then
				break
			end
			local m = PieceFactory.Build(kind, skinFor(side), nil)
			m:ScaleTo(0.5)
			m:PivotTo(benchCF(side, i))
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.CanQuery = false
				end
			end
			m.Parent = benchFolder
		end
	end
end

---------------------------------------------------------------------------
-- 💥 Collapse
---------------------------------------------------------------------------
local function applyBounds(minV: number, maxV: number, animated_: boolean)
	if minV == currentMin and maxV == currentMax then
		return
	end
	currentMin, currentMax = minV, maxV
	local falling = {}
	for i, t in tiles do
		local x, y = xyOf(i)
		if x < minV or x > maxV or y < minV or y > maxV then
			tiles[i] = nil
			removeSpecial(i)
			setGoo(i, false)
			table.insert(falling, t)
		end
	end
	for _, p in frameFolder:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "Base" and p.Name ~= "BoardLight" then
			if animated_ then
				TweenService:Create(p, TweenInfo.new(0.6), { Transparency = 1 }):Play()
			else
				p.Transparency = 1
			end
		end
	end
	if animated_ then
		for _, t in falling do
			t.Color = Color3.fromRGB(70, 70, 70)
			local delayT = math.random() * 0.35
			task.delay(delayT, function()
				TweenService:Create(t, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					CFrame = t.CFrame * CFrame.new(0, -18, 0) * CFrame.Angles(math.rad(math.random(-60, 60)), 0, math.rad(math.random(-60, 60))),
					Transparency = 1,
				}):Play()
				task.wait(1)
				t:Destroy()
			end)
		end
	else
		for _, t in falling do
			t:Destroy()
		end
	end
	-- ახალი მანათობელი კიდე
	local T = ctx.T
	local n = maxV - minV + 1
	local cx = ((minV + maxV) / 2 - 4.5) * T
	local half = n * T / 2
	local glow = Color3.fromRGB(60, 60, 60)
	for _, def in {
		{ Vector3.new(n * T + 0.4, 0.2, 0.2), CFrame.new(cx, 0.1, -cx + half) },
		{ Vector3.new(n * T + 0.4, 0.2, 0.2), CFrame.new(cx, 0.1, -cx - half) },
		{ Vector3.new(0.2, 0.2, n * T + 0.4), CFrame.new(cx + half, 0.1, -cx) },
		{ Vector3.new(0.2, 0.2, n * T + 0.4), CFrame.new(cx - half, 0.1, -cx) },
	} do
		part(frameFolder, "CollapseEdge", def[1], ctx.BoardCF * def[2], glow, M.SmoothPlastic)
	end
end

---------------------------------------------------------------------------
-- 🔄 ზუსტი სინქრონიზაცია სერვერის მდგომარეობასთან
---------------------------------------------------------------------------
local function sync(state)
	latestState = state
	applyBounds(state.Min, state.Max, false)

	local seen = {}
	for _, p in state.Pieces do
		seen[p.Id] = true
		local entry = pieces[p.Id]
		if entry and (entry.Kind ~= p.Kind or entry.Stack ~= p.Stack or entry.Side ~= p.Side) then
			destroyPiece(p.Id)
			entry = nil
		end
		if not entry then
			entry = createPiece(p)
		end
		if entry.X ~= p.X or entry.Y ~= p.Y then
			entry.X, entry.Y = p.X, p.Y
			entry.Model:PivotTo(pieceCF(p.X, p.Y, p.Side))
		end
		entry.HP = p.HP
		setShield(entry, p.HP > 1 and p.Stack == 1)
		setFrozen(entry, p.Frozen == true)
	end
	for id in pieces do
		if not seen[id] then
			destroyPiece(id)
		end
	end

	local tileSeen = {}
	for _, t in state.Tiles do
		local i = idxOf(t.X, t.Y)
		tileSeen[i] = true
		local s = specials[i]
		if not s or s.Type ~= t.Type then
			createSpecial(i, t.Type, t.Active)
		elseif s.Active ~= t.Active then
			BoardRenderer.SetSpecialActive(i, t.Active)
		end
	end
	for i, s in specials do
		if not tileSeen[i] and s.Type ~= "Crown" then
			removeSpecial(i)
		end
	end
	local gooSeen = {}
	for _, g in state.Goo do
		local i = idxOf(g.X, g.Y)
		gooSeen[i] = true
		setGoo(i, true)
	end
	for i in goo do
		if not gooSeen[i] then
			setGoo(i, false)
		end
	end
	syncBench(state.Bench)
end

---------------------------------------------------------------------------
-- 🎬 მოვლენების ანიმაციები
---------------------------------------------------------------------------
local Play = {}

local function entryPos(entry): Vector3
	return entry.Model:GetPivot().Position
end

function Play.Move(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	lastFromPos = from.Position
	if entry.Kind == "Knight" then
		moveModel(entry.Model, from, to, 0.4, 1.5)
	else
		local dist = (to.Position - from.Position).Magnitude
		liftGlide(entry.Model, from, to, math.clamp(0.2 + dist * 0.022, 0.24, 0.48), if entry.Side == "Checkers" then 0.3 else 0.55)
	end
	settle(entry.Model, to)
	SoundController.Play(if entry.Side == "Checkers" then "Land" else "Move", to.Position)
end

function Play.Jump(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	lastFromPos = from.Position
	moveModel(entry.Model, from, to, 0.34, 1.2)
	settle(entry.Model, to)
	SoundController.Play("Land", to.Position)
end

-- 💥 BONK ეფექტი თავდამსხმელის არჩეული სტილით
local function bonkFx(pos: Vector3, attackerSide: string)
	local style = ctx.Bonk and ctx.Bonk[attackerSide] or "Stars"
	if style == "Stars" then
		return -- 🎯 სტანდარტული: სუფთა დაცემა, ეფექტების გარეშე
	end
	local p = pos + Vector3.new(0, 1, 0)
	if style == "Confetti" then -- 💥 Sparks
		EffectsController.Shards(p)
		EffectsController.FloatText(pos, "BONK!", "Pink", 6)
	elseif style == "Bubbles" then -- 💨 Smoke
		EffectsController.Burst(p, "Poof", 1.4)
		EffectsController.FloatText(pos, "BONK!", "Cyan", 6)
	elseif style == "Rainbow" then -- 💫 Shockwave
		EffectsController.Burst(p, "Swirl", 1.5)
		EffectsController.FloatText(pos, "BONK!", "Purple", 6)
	elseif style == "Fireworks" then
		EffectsController.Burst(p + Vector3.new(0, 2, 0), "Stars", 1.6)
		EffectsController.Burst(p + Vector3.new(0, 2, 0), "Swirl", 1.4)
		EffectsController.FloatText(pos, "KABOOM!", "Red", 6.5)
	elseif style == "GoldenBonk" then
		EffectsController.Burst(p, "Stars", 1.5)
		EffectsController.Beam(pos, Color3.fromRGB(205, 205, 205), 8)
		EffectsController.FloatText(pos, "GOLDEN BONK!", "Gold", 7)
	else
		EffectsController.Burst(p, "Stars")
		EffectsController.FloatText(pos, "BONK!", "Gold", 6)
	end
end

function Play.Bonk(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	bonkFx(pos, if e.Side == "Chess" then "Checkers" else "Chess")
	SoundController.Play("Bonk", pos)
	CameraController.Shake(0.12)
	if e.Layer then
		rebuildPiece(e.PieceId, nil, 1)
		return
	end
	pieces[e.PieceId] = nil
	local flat = if lastFromPos then (pos - lastFromPos) * Vector3.new(1, 0, 1) else Vector3.zero
	if flat.Magnitude < 0.05 then
		flat = (pos - ctx.BoardCF.Position) * Vector3.new(1, 0, 1)
	end
	if flat.Magnitude < 0.05 then
		flat = Vector3.new(0, 0, 1)
	end
	local model = entry.Model
	task.spawn(function()
		topple(model, flat.Unit, 0.26)
		fadeOut(model, 0.28)
		model:Destroy()
	end)
	task.wait(0.18)
end

function Play.ShieldCrack(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	EffectsController.Shards(pos)
	EffectsController.FloatText(pos, "CRACK!", "Cyan", 5.5)
	SoundController.Play("Crack", pos)
	entry.HP = e.HP
	setShield(entry, false)
	task.wait(0.15)
end

function Play.Shield(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	entry.HP = e.HP
	setShield(entry, entry.Stack == 1)
	local pos = entryPos(entry)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Sparkle")
	EffectsController.FloatText(pos, "SHIELD!", "Blue", 5)
	if entry.Bubble then
		local size = entry.Bubble.Size
		entry.Bubble.Size = size * 0.3
		TweenService:Create(entry.Bubble, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = size }):Play()
	end
	task.wait(0.25)
end

function Play.Squeeze(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	EffectsController.FloatText(pos, "SURROUNDED", "Red", 4.2, 0.9)
	SoundController.Play("Squish", pos)
	pop(entry.Model, 0.85, 0.2)
end

function Play.SwarmStrike(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else BoardRenderer.TilePosition(idxOf(e.X, e.Y))
	EffectsController.FloatText(pos, "SWARM STRIKE!", "Red", 7)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Bees", 1.2)
	SoundController.Play("Boing", pos)
	CameraController.Shake(0.8)
	task.wait(0.2)
end

function Play.Bounce(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local home = entry.Model:GetPivot()
	local tx, ty = xyOf(e.Target)
	local target = pieceCF(tx, ty, entry.Side)
	local mid = home:Lerp(target, 0.65)
	moveModel(entry.Model, home, mid, 0.22, 0.8)
	EffectsController.FloatText(mid.Position, "BLOCKED!", "Blue", 5.5)
	SoundController.Play("Boing", mid.Position)
	moveModel(entry.Model, mid, home, 0.25, 1.2)
end

-- 🚀 გარღვევა: ქვა დაფის კიდიდან გადის და ქრება
function Play.Breakthrough(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	pieces[e.PieceId] = nil
	local model = entry.Model
	local from = model:GetPivot()
	-- გასვლის მიმართულება: ჭადრაკის მხარე (−Y დაფაზე = +Z ლოკალურად)
	local out = ctx.BoardCF:VectorToWorldSpace(Vector3.new(0, 0, 1)) * (ctx.T * 1.6)
	SoundController.Jingle("Crown")
	task.spawn(function()
		liftGlide(model, from, from + out, 0.45, 1.2)
		fadeOut(model, 0.3)
		model:Destroy()
	end)
	task.wait(0.35)
end

function Play.Combo(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else ctx.BoardCF.Position
	EffectsController.FloatText(pos + Vector3.new(0, 1, 0), "×" .. e.Count, "Gold", 4.5, 0.9)
	SoundController.Jingle("Combo")
end

function Play.Crown(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	SoundController.Jingle("Crown")
	local fresh = rebuildPiece(e.PieceId, "Dame", entry.Stack)
	if fresh then
		local cf = fresh.Model:GetPivot()
		moveModel(fresh.Model, cf + Vector3.new(0, 1.4, 0), cf, 0.3, 0)
		settle(fresh.Model, cf)
	end
	EffectsController.FloatText(pos, "KING", "Gold", 4.2, 0.9)
end

function Play.Promote(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	SoundController.Jingle("Crown")
	local fresh = rebuildPiece(e.PieceId, e.Kind, 1)
	if fresh then
		local cf = fresh.Model:GetPivot()
		moveModel(fresh.Model, cf + Vector3.new(0, 1.4, 0), cf, 0.3, 0)
		settle(fresh.Model, cf)
	end
	EffectsController.FloatText(pos, string.upper(e.Kind), "Gold", 4.2, 0.9)
end

function Play.Teleport(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local fromPos = entryPos(entry)
	EffectsController.Burst(fromPos + Vector3.new(0, 0.8, 0), "Swirl")
	SoundController.Play("Teleport", fromPos)
	local base = entry.Model:GetScale()
	animate(0.18, function(a)
		entry.Model:ScaleTo(math.max(0.05, base * (1 - a)))
	end)
	local x, y = xyOf(e.To)
	entry.X, entry.Y = x, y
	entry.Model:PivotTo(pieceCF(x, y, entry.Side))
	EffectsController.Burst(entryPos(entry) + Vector3.new(0, 0.8, 0), "Swirl")
	SoundController.Play("Teleport", entryPos(entry), 1.6)
	animate(0.22, function(a)
		entry.Model:ScaleTo(math.max(0.05, base * easeOut(a)))
	end)
end

function Play.Slide(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	SoundController.Play("Slide", from.Position)
	EffectsController.Burst(from.Position, "Ice", 0.6)
	moveModel(entry.Model, from, to, 0.25, 0)
	EffectsController.FloatText(to.Position, "SLIDE!", "Cyan", 4.5)
end

function Play.Crystal(e)
	local pos = BoardRenderer.TilePosition(e.Tile)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Energy", 1.2)
	EffectsController.FloatText(pos, "+" .. BalanceConfig.CrystalEnergy .. " ⚡", "Cyan", 4.5)
	SoundController.Jingle("Crystal")
	BoardRenderer.SetSpecialActive(e.Tile, false)
end

function Play.Mystery(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else ctx.BoardCF.Position
	local names = { Energy = "+3 ⚡ ENERGY!", Shield = "FREE SHIELD!", Teleport = "TELEPORT!", Confetti = "🎉 CONFETTI!" }
	EffectsController.FloatText(pos, "❓ " .. (names[e.Effect] or tostring(e.Effect)), "Pink", 6.5, 1.6)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Sparkle", 1.2)
	if e.Effect == "Confetti" then
		EffectsController.Confetti(pos + Vector3.new(0, 1, 0), 30)
	end
	for i, s in specials do
		if s.Type == "Mystery" and entry and i == idxOf(entry.X, entry.Y) then
			BoardRenderer.SetSpecialActive(i, false)
		end
	end
end

function Play.Freeze(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	setFrozen(entry, true)
	local pos = entryPos(entry)
	EffectsController.Burst(pos + Vector3.new(0, 0.8, 0), "Ice", 1.2)
	EffectsController.FloatText(pos, "FROZEN!", "Cyan", 5.5)
	SoundController.Play("Freeze", pos)
	task.wait(0.2)
end

function Play.Goo(e)
	setGoo(e.Tile, true)
	local pos = BoardRenderer.TilePosition(e.Tile)
	EffectsController.Burst(pos + Vector3.new(0, 0.5, 0), "Goo", 1)
	SoundController.Play("Goo", pos)
	if goo[e.Tile] then
		local size = goo[e.Tile].Size
		goo[e.Tile].Size = size * 0.2
		TweenService:Create(goo[e.Tile], TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = size }):Play()
	end
	task.wait(0.25)
end

function Play.GooGone(e)
	setGoo(e.Tile, false)
end

function Play.Stuck(e)
	local entry = pieces[e.PieceId]
	if entry then
		EffectsController.FloatText(entryPos(entry), "TRAPPED!", "Purple", 5)
		SoundController.Play("Goo", entryPos(entry))
	end
end

function Play.Spawn(e)
	local x, y = xyOf(e.To)
	local p = { Id = e.PieceId, Kind = e.Kind, Stack = 1, Side = e.Side, X = x, Y = y, HP = 1 }
	destroyPiece(e.PieceId)
	local entry = createPiece(p)
	local to = pieceCF(x, y, e.Side)
	local from = to + Vector3.new(0, 9, 0)
	local color = if e.Side == "Chess" then Color3.fromRGB(156, 156, 156) else Color3.fromRGB(135, 135, 135)
	EffectsController.Beam(to.Position, color, 12)
	entry.Model:PivotTo(from)
	moveModel(entry.Model, from, to, 0.45, 0)
	EffectsController.Burst(to.Position + Vector3.new(0, 0.5, 0), "Energy", 0.9)
	EffectsController.FloatText(to.Position, if e.Balloon then "RESPAWN!" else "REINFORCEMENTS!", if e.Side == "Chess" then "Blue" else "Red", 6)
	SoundController.Play("Land", to.Position)
end

function Play.Stack(e)
	local top = pieces[e.Removed]
	local base = pieces[e.PieceId]
	if top and base then
		local to = base.Model:GetPivot() * CFrame.new(0, 0.45, 0)
		moveModel(top.Model, top.Model:GetPivot(), to, 0.35, 1.2)
		destroyPiece(e.Removed)
		local fresh = rebuildPiece(e.PieceId, nil, 2)
		if fresh then
			pop(fresh.Model, 0.7, 0.2)
			EffectsController.FloatText(entryPos(fresh), "TOWER!", "Red", 5.5)
		end
		SoundController.Play("Land", to.Position)
	end
end

function Play.Swap(e)
	local a, b = pieces[e.A], pieces[e.B]
	if not a or not b then
		return
	end
	local ax, ay = xyOf(e.BFrom)
	local bx, by = xyOf(e.AFrom)
	local aTo, bTo = pieceCF(ax, ay, a.Side), pieceCF(bx, by, b.Side)
	local aFrom, bFrom = a.Model:GetPivot(), b.Model:GetPivot()
	a.X, a.Y, b.X, b.Y = ax, ay, bx, by
	SoundController.Play("Teleport", aFrom.Position, 1.3)
	parallel({
		function()
			moveModel(a.Model, aFrom, aTo, 0.45, 2.2)
		end,
		function()
			moveModel(b.Model, bFrom, bTo, 0.45, 1.2)
		end,
	})
	EffectsController.FloatText(aTo.Position, "SWAP!", "Purple", 5)
end

function Play.Ability(e)
	SoundController.Jingle("Ultimate")
	task.wait(0.1)
end

function Play.CollapseWarning(e)
	local level = e.Level
	local minV, maxV = 1 + level, SIZE - level
	local list = {}
	for i in tiles do
		local x, y = xyOf(i)
		if x < minV or x > maxV or y < minV or y > maxV then
			table.insert(list, { Idx = i, Kind = "Warning" })
		end
	end
	BoardRenderer.SetLayer("Collapse", list)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "⚠️ EDGE COLLAPSES SOON!", "Red", 9, 1.8)
end

function Play.Collapse(e)
	BoardRenderer.SetLayer("Collapse", nil)
	SoundController.Play("Collapse", ctx.BoardCF.Position)
	CameraController.Shake(2.5)
	applyBounds(e.Min, e.Max, true)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "💥 BOARD COLLAPSE!", "Red", 10, 1.8)
	task.wait(0.6)
end

function Play.FloatAway(e)
	-- 💥 Collapse: ფიგურა სიცარიელეში ვარდება და ქრება
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	pieces[e.PieceId] = nil
	local model = entry.Model
	local base = model:GetPivot()
	EffectsController.FloatText(base.Position, "OUT!", "Red", 5)
	EffectsController.Burst(base.Position + Vector3.new(0, 0.8, 0), "Swirl", 0.7)
	local flat = (base.Position - ctx.BoardCF.Position) * Vector3.new(1, 0, 1)
	local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)
	task.spawn(function()
		animate(1.1, function(a)
			if model.Parent then
				model:PivotTo((base + dir * a * 3 + Vector3.new(0, -a * a * 18, 0)) * CFrame.Angles(a * 1.8, 0, a * 0.9))
			end
		end)
		model:Destroy()
	end)
	task.wait(0.06)
end

function Play.GameOver(e)
	local winner = e.Winner
	task.spawn(function()
		if winner == "Draw" then
			return
		end
		local style = ctx and ctx.Dance and ctx.Dance[winner] or "Spin"
		local dancers = {}
		for _, entry in pieces do
			if entry.Side == winner and entry.Model.Parent then
				table.insert(dancers, entry)
			end
		end
		table.sort(dancers, function(a, b)
			return a.X + a.Y * 10 < b.X + b.Y * 10
		end)
		if style == "Spin" then
			-- 🎯 სტანდარტული: მშვიდი „ტალღა“ — ფიგურები რიგრიგობით იწევა და ჯდება
			local jobs = {}
			for i, entry in dancers do
				local m = entry.Model
				table.insert(jobs, function()
					task.wait(i * 0.045)
					if m.Parent then
						local base = m:GetPivot()
						liftGlide(m, base, base, 0.45, 0.9)
						settle(m, base)
					end
				end)
			end
			parallel(jobs)
			return
		end
		for round = 1, 3 do
			local jobs = {}
			for i, entry in dancers do
				local m = entry.Model
				table.insert(jobs, function()
					if not m.Parent then
						return
					end
					local base = m:GetPivot()
					if style == "Bounce" then
						task.wait(math.random() * 0.1)
						moveModel(m, base, base, 0.3, 2.2)
						moveModel(m, base, base, 0.25, 1)
					elseif style == "Moonwalk" then
						local back = base * CFrame.new(0, 0, 0.8)
						moveModel(m, base, back, 0.35, 0.2)
						moveModel(m, back, base, 0.35, 0.2, 1)
					elseif style == "Conga" then
						task.wait(i * 0.07)
						moveModel(m, base, base * CFrame.new(0.5, 0, 0), 0.2, 1)
						moveModel(m, base * CFrame.new(0.5, 0, 0), base, 0.2, 1)
					else
						task.wait(math.random() * 0.15)
						moveModel(m, base, base, 0.45, 1.6, if round == 2 then 1 else 0)
					end
				end)
			end
			parallel(jobs)
		end
	end)
end

-- 💡 Hint (საუკეთესო სვლის მინიშნება)
function Play.Hint(e)
	local list = {}
	if e.From then
		table.insert(list, { Idx = e.From, Kind = "From" })
	end
	if e.To then
		table.insert(list, { Idx = e.To, Kind = "Select" })
	end
	if e.Target then
		table.insert(list, { Idx = e.Target, Kind = "Ability" })
	end
	BoardRenderer.SetLayer("Hint", list)
	local where = e.To or e.Target or e.From
	if where then
		EffectsController.FloatText(BoardRenderer.TilePosition(where), if e.ActionType == "Ability" then ("💡 Use " .. tostring(e.Id)) elseif e.ActionType == "EndTurn" then "💡 End your turn" else "💡 HINT", "Gold", 5, 2)
	end
	task.delay(8, function()
		if ctx then
			BoardRenderer.SetLayer("Hint", nil)
		end
	end)
end

function Play.Undo(e)
	BoardRenderer.SetLayer("LastMove", nil)
	BoardRenderer.SetLayer("Hint", nil)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "↩️ UNDO!", "Blue", 7)
	SoundController.Play("Teleport", ctx.BoardCF.Position, 0.8)
end

local function reorder(events)
	-- ჯერ თავდამსხმელი მოძრაობს, მერე მსხვერპლი „BONK“-დება
	local list = table.clone(events)
	local i = 1
	while i < #list do
		local a, b = list[i], list[i + 1]
		if (a.Type == "Bonk" or a.Type == "ShieldCrack") and ((b.Type == "Move" and b.Capture) or b.Type == "Bounce") then
			list[i], list[i + 1] = b, a
			i += 2
		else
			i += 1
		end
	end
	return list
end

local function playEvents(payload)
	local events = reorder(payload.Events or {})
	local i = 1
	local lastFrom, lastTo = nil, nil
	while i <= #events do
		local e = events[i]
		if e.Type == "Move" and e.Rainbow then
			local batch = {}
			while i <= #events and events[i].Type == "Move" and events[i].Rainbow do
				local ev = events[i]
				table.insert(batch, function()
					Play.Move(ev)
				end)
				i += 1
			end
			parallel(batch)
		else
			local handler = Play[e.Type]
			if handler then
				local ok, err = pcall(handler, e)
				if not ok then
					warn("[BoardRenderer] " .. e.Type .. ": " .. tostring(err))
				end
			end
			if e.Type == "Move" or e.Type == "Jump" then
				lastFrom = lastFrom or e.From
				lastTo = e.To
			end
			BoardRenderer.EventPlayed:Fire(e, payload)
			i += 1
		end
	end
	if lastTo then
		BoardRenderer.SetLayer("LastMove", { { Idx = lastFrom, Kind = "LastMove" }, { Idx = lastTo, Kind = "LastMove" } })
	end
end

local function pump()
	if pumping then
		return
	end
	pumping = true
	while #queue > 0 and ctx do
		local item = table.remove(queue, 1)
		if item.Kind == "Events" then
			playEvents(item.Payload)
		else
			sync(item.State)
			if #queue == 0 then
				-- რიგი ცარიელია → შეყვანა (დაწკაპუნება) უკვე შეიძლება
				pumping = false
				BoardRenderer.StateApplied:Fire(item.State)
				return
			end
			BoardRenderer.StateApplied:Fire(item.State)
		end
	end
	pumping = false
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function BoardRenderer.Init() end

function BoardRenderer.Start(data, boardThemeId: string?)
	BoardRenderer.Stop()
	ctx = {
		MatchId = data.MatchId,
		BoardCF = data.BoardCFrame,
		T = data.TileSize or 2,
		Theme = BoardThemes.Get(boardThemeId or (data.Cosmetics and data.Cosmetics.YourBoard)),
		Skins = {
			Chess = data.Cosmetics and data.Cosmetics.Chess or "Classic",
			Checkers = data.Cosmetics and data.Cosmetics.Checkers or "Classic",
		},
		YourSide = data.YourSide,
		TableModel = findTableModel(data.TableId),
		Bonk = data.Cosmetics and data.Cosmetics.Bonk or { Chess = "Stars", Checkers = "Stars" },
		Dance = data.Cosmetics and data.Cosmetics.Dance or { Chess = "Spin", Checkers = "Spin" },
	}
	root = Instance.new("Folder")
	root.Name = "CvCBoard"
	tilesFolder = Instance.new("Folder")
	tilesFolder.Name = "Tiles"
	tilesFolder.Parent = root
	frameFolder = Instance.new("Folder")
	frameFolder.Name = "Frame"
	frameFolder.Parent = root
	specialsFolder = Instance.new("Folder")
	specialsFolder.Name = "Specials"
	specialsFolder.Parent = root
	markersFolder = Instance.new("Folder")
	markersFolder.Name = "Markers"
	markersFolder.Parent = root
	piecesFolder = Instance.new("Folder")
	piecesFolder.Name = "Pieces"
	piecesFolder.Parent = root
	benchFolder = Instance.new("Folder")
	benchFolder.Name = "Bench"
	benchFolder.Parent = root
	root.Parent = workspace

	currentMin, currentMax = 1, SIZE
	benchSignature = ""
	setDecorHidden(true)
	buildBoard()
	if BalanceConfig.MagicTilesEnabled ~= false then
		for _, c in { { 4, 4 }, { 5, 4 }, { 4, 5 }, { 5, 5 } } do
			createSpecial(idxOf(c[1], c[2]), "Crown", true)
		end
	end
	sync(data.State)
	BoardRenderer.Active = true

	renderConn = RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for _, a in animated do
			if a.Part.Parent then
				a.Part.CFrame = a.Base * CFrame.new(0, math.sin(t * 2 + a.Phase) * 0.15, 0) * CFrame.Angles(0, t * 1.5 + a.Phase, 0)
					* (if a.Part.Name == "Gem" then CFrame.Angles(math.rad(45), 0, math.rad(45)) else CFrame.identity)
			end
		end
	end)
	BoardRenderer.StateApplied:Fire(data.State)
end

function BoardRenderer.Stop()
	BoardRenderer.Active = false
	table.clear(queue)
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	setDecorHidden(false)
	if root then
		root:Destroy()
		root = nil
	end
	table.clear(tiles)
	table.clear(pieces)
	table.clear(specials)
	table.clear(goo)
	table.clear(layers)
	table.clear(animated)
	latestState = nil
	ctx = nil
end

function BoardRenderer.Enqueue(payload)
	if not ctx or payload.MatchId ~= ctx.MatchId then
		return
	end
	table.insert(queue, { Kind = "Events", Payload = payload })
	task.spawn(pump)
end

function BoardRenderer.EnqueueState(matchId: number, state)
	if not ctx or matchId ~= ctx.MatchId then
		return
	end
	table.insert(queue, { Kind = "State", State = state })
	task.spawn(pump)
end

function BoardRenderer.IsBusy(): boolean
	return pumping or #queue > 0
end

function BoardRenderer.GetState()
	return latestState
end

function BoardRenderer.GetContext()
	return ctx
end

-- ეკრანის წერტილი → უჯრის ინდექსი (ან nil)
-- 🖱️ ეკრანის წერტილი → უჯრა. აბრუნებს: (ფიგურის უჯრა ან სიბრტყის უჯრა, სიბრტყის უჯრა)
function BoardRenderer.SquaresAt(screenPos: Vector2): (number?, number?)
	if not ctx or not root then
		return nil, nil
	end
	local function toIdx(point: Vector3): number?
		local lp = ctx.BoardCF:PointToObjectSpace(point)
		local x = math.floor(lp.X / ctx.T + 4) + 1
		local y = math.floor(-lp.Z / ctx.T + 4) + 1
		if x < currentMin or x > currentMax or y < currentMin or y > currentMax then
			return nil
		end
		return idxOf(x, y)
	end
	local cam = workspace.CurrentCamera
	-- ⚠️ InputObject.Position არ შეიცავს ზედა ზოლს (GUI inset) → ScreenPointToRay (და არა ViewportPointToRay), თორემ კლიკი ქვემოთ „სცდება“
	local ray = cam:ScreenPointToRay(screenPos.X, screenPos.Y)
	-- 1) დაფის სიბრტყე (უჯრების ზედაპირი)
	local planeIdx = nil
	local n = ctx.BoardCF.UpVector
	local denom = ray.Direction:Dot(n)
	if math.abs(denom) > 1e-4 then
		local t = (ctx.BoardCF.Position + n * 0.14 - ray.Origin):Dot(n) / denom
		if t > 0 then
			planeIdx = toIdx(ray.Origin + ray.Direction * t)
		end
	end
	-- 2) ფიგურა, რომელსაც მაუსი ეხება
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { piecesFolder }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		while model and model.Parent ~= piecesFolder do
			model = model:FindFirstAncestorOfClass("Model")
		end
		if model then
			local pieceIdx = toIdx(model:GetPivot().Position)
			if pieceIdx then
				return pieceIdx, planeIdx
			end
		end
	end
	return planeIdx, planeIdx
end

function BoardRenderer.SquareAt(screenPos: Vector2): number?
	local a = BoardRenderer.SquaresAt(screenPos)
	return a
end

return BoardRenderer
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "CameraController", "ModuleScript", [=[
--[[
	CameraController — Chess VS Checkers!
	• ლობი: ჩვეულებრივი Roblox კამერა
	• მატჩი: ფიქსირებული, მშვიდი ხედი ზემოდან (შენი მხრიდან).
	  ავტომატურად ერგება ეკრანის ზომას — დაფა ყოველთვის მთლიანად ჩანს, HUD-ს არ ეფარება.
	  ბრუნვა / ზუმი / რყევა არ არის — მხოლოდ მაუსის კლიკით თამაში.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local CameraController = {}

local mode = "Lobby" -- "Lobby" | "Intro" | "Board"
local boardCF: CFrame = CFrame.new()
local sideSign = 1 -- Chess = +1 (ქვემოთ, +Z), Checkers = -1
local introToken = 0
local renderConn = nil

local PITCH = math.rad(56) -- დახრა: ფიგურების ფორმა კარგად ჩანს და ყველა უჯრა ადვილად დასაწკაპუნებელია
local HALF = 9.3 -- დაფის ნახევარი + ჩარჩო (სტადი)
local PIECE_TOP = 3.8 -- ყველაზე მაღალი ფიგურა
local TOP_UI = 104 -- ზედა პანელების სიმაღლე (პიქსელი)
local BOTTOM_UI = 80 -- ქვედა ღილაკის სიმაღლე (პიქსელი)

CameraController.ReducedMotion = false

local function camera(): Camera
	return workspace.CurrentCamera
end

-- 📐 ზუსტი მორგება: ვეძებთ უმცირეს მანძილს, რომლითაც დაფის ყველა კუთხე (ფიგურების სიმაღლითაც)
-- ეკრანის თავისუფალ ზონაში ჩანს (ზედა/ქვედა პანელებს არ ეფარება)
local cache = { Key = "", CF = CFrame.new() }

local function boardViewCFrame(): CFrame
	local cam = camera()
	local vp = cam.ViewportSize
	local w, h = math.max(vp.X, 1), math.max(vp.Y, 1)
	local key = string.format("%d|%d|%.2f|%d|%s", w, h, cam.FieldOfView, sideSign, tostring(boardCF))
	if cache.Key == key then
		return cache.CF
	end
	local tanV = math.tan(math.rad(cam.FieldOfView) / 2)
	local aspect = w / h
	local inset = game:GetService("GuiService"):GetGuiInset().Y -- Roblox-ის ზედა ზოლი
	local topLimit = 1 - 2 * math.min(TOP_UI + inset, h * 0.3) / h
	local bottomLimit = -1 + 2 * math.min(BOTTOM_UI, h * 0.2) / h
	local xLimit = 0.96

	local rot = boardCF * CFrame.Angles(0, if sideSign > 0 then 0 else math.pi, 0)
	local back = rot:VectorToWorldSpace(Vector3.new(0, math.sin(PITCH), math.cos(PITCH)))
	local points = {}
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			for _, y in { 0, PIECE_TOP } do
				table.insert(points, rot:PointToWorldSpace(Vector3.new(sx * HALF, y, sz * HALF)))
			end
		end
	end
	-- ფოკუსი: ზონის ცენტრი (ზედა და ქვედა პანელები სხვადასხვა სიმაღლისაა)
	local focusBase = boardCF.Position + Vector3.new(0, 0.8, 0)

	local function fits(d: number, focus: Vector3): (boolean, number, number)
		local cf = CFrame.lookAt(focus + back * d, focus)
		local minY, maxY = math.huge, -math.huge
		for _, p in points do
			local lp = cf:PointToObjectSpace(p)
			local z = -lp.Z
			if z <= 0.5 then
				return false, 0, 0
			end
			local nx = lp.X / (z * tanV * aspect)
			local ny = lp.Y / (z * tanV)
			if math.abs(nx) > xLimit then
				return false, 0, 0
			end
			minY = math.min(minY, ny)
			maxY = math.max(maxY, ny)
		end
		return minY >= bottomLimit and maxY <= topLimit, minY, maxY
	end

	local focus = focusBase
	local lo, hi = 6, 160
	for _ = 1, 2 do
		lo, hi = 6, 160
		for _ = 1, 24 do
			local mid = (lo + hi) / 2
			if fits(mid, focus) then
				hi = mid
			else
				lo = mid
			end
		end
		-- ვერტიკალური ცენტრირება: დაფის პროექცია ზონის შუაში
		local _, minY, maxY = fits(hi, focus)
		local wantMid = (topLimit + bottomLimit) / 2
		local haveMid = (minY + maxY) / 2
		local worldPerNdc = hi * tanV -- სიბრტყეზე ~ერთეული NDC
		focus = focus + rot.LookVector * ((wantMid - haveMid) * worldPerNdc * -1 / math.sin(PITCH))
	end
	local d = hi * 1.03
	local result = CFrame.lookAt(focus + back * d, focus)
	cache.Key = key
	cache.CF = result
	return result
end

-- 👤 საკუთარი პერსონაჟი მატჩის დროს უხილავია (დაფას არ ეფარება)
local function setCharacterHidden(hidden: boolean)
	local char = player.Character
	if not char then
		return
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

local function step()
	if mode ~= "Board" then
		return
	end
	camera().CFrame = boardViewCFrame()
	-- ⚡ პერსონაჟის დამალვა წამში ერთხელ (არა ყოველ კადრზე)
	local now = os.clock()
	if now - (CameraController._lastHide or 0) > 1 then
		CameraController._lastHide = now
		setCharacterHidden(true)
	end
end

local function ensureRender()
	if renderConn then
		return
	end
	renderConn = RunService.RenderStepped:Connect(step)
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function CameraController.Init() end

-- ძველი ღილაკებისთვის (ბრუნვა აღარ არის)
function CameraController.Rotate(_delta: number) end
function CameraController.ResetView() end

function CameraController.GetMode(): string
	return mode
end

function CameraController.SetBoard(cf: CFrame, side: string)
	boardCF = cf
	sideSign = if side == "Checkers" then -1 else 1
end

-- 🎬 მოკლე, რბილი შემოსვლა: ზემოდან ეშვება შენს ხედზე (1 წამი)
function CameraController.PlayIntro(cf: CFrame, side: string, duration: number)
	CameraController.SetBoard(cf, side)
	introToken += 1
	local token = introToken
	local cam = camera()
	mode = "Intro"
	cam.CameraType = Enum.CameraType.Scriptable
	local target = boardViewCFrame()
	local start = CFrame.lookAt(cf.Position + Vector3.new(0, 42, 0) + target.LookVector * -6, cf.Position)
	cam.CFrame = start
	local value = Instance.new("CFrameValue")
	value.Value = start
	local conn = value.Changed:Connect(function(v)
		if token == introToken then
			cam.CFrame = v
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(math.clamp(duration * 0.4, 0.6, 1.4), Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Value = target })
	tween:Play()
	task.spawn(function()
		tween.Completed:Wait()
		conn:Disconnect()
		value:Destroy()
		if token == introToken then
			CameraController.SetBoardView(cf, side)
		end
	end)
end

function CameraController.SetBoardView(cf: CFrame, side: string)
	introToken += 1
	CameraController.SetBoard(cf, side)
	mode = "Board"
	camera().CameraType = Enum.CameraType.Scriptable
	ensureRender()
end

function CameraController.Shake(_power: number?) end

function CameraController.Reset()
	introToken += 1
	mode = "Lobby"
	CameraController._lastHide = 0
	setCharacterHidden(false)
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	local cam = camera()
	cam.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

return CameraController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "EffectsController", "ModuleScript", [=[
--[[
	EffectsController — Chess VS Checkers!
	ვიზუალური ეფექტები (მხოლოდ კლიენტზე):
	  • FloatText  — „BONK!“, „CRACK!“, „CRUSHED!“ ამომხტარი ტექსტი
	  • Burst      — ნაწილაკების აფეთქება: Stars, Sparkle, Poof, Energy, Swirl, Bees
	  • Confetti   — ფერადი ქაღალდები (ფიზიკით ხტუნავენ დაფაზე)
	  • Shards     — ფარის მინის ნამსხვრევები
	  • Beam       — სინათლის სვეტი (King Me!, Promotion)
	  • Fireworks  — ფეიერვერკი გამარჯვებისას
]]

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local EffectsController = {}
EffectsController.ShowTexts = false
EffectsController.Enabled = true

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

local OUTLINE = Color3.fromRGB(21, 21, 21)
local CONFETTI_COLORS = {
	Color3.fromRGB(207, 207, 207), Color3.fromRGB(125, 125, 125), Color3.fromRGB(145, 145, 145),
	Color3.fromRGB(159, 159, 159), Color3.fromRGB(137, 137, 137), Color3.fromRGB(160, 160, 160),
}

local GRADIENTS = {
	Gold = { Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168) },
	Red = { Color3.fromRGB(240, 240, 240), Color3.fromRGB(117, 117, 117) },
	Blue = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(155, 155, 155) },
	Green = { Color3.fromRGB(241, 241, 241), Color3.fromRGB(148, 148, 148) },
	Purple = { Color3.fromRGB(230, 230, 230), Color3.fromRGB(121, 121, 121) },
	Cyan = { Color3.fromRGB(248, 248, 248), Color3.fromRGB(170, 170, 170) },
	Pink = { Color3.fromRGB(239, 239, 239), Color3.fromRGB(151, 151, 151) },
}

local folder: Folder

local function holder(position: Vector3, lifetime: number): Part
	local p = Instance.new("Part")
	p.Name = "FX"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.5, 0.5, 0.5)
	p.Position = position
	p.Parent = folder
	Debris:AddItem(p, lifetime)
	return p
end

function EffectsController.Init()
	folder = workspace:FindFirstChild("CvCEffects") or Instance.new("Folder")
	folder.Name = "CvCEffects"
	folder.Parent = workspace
end

---------------------------------------------------------------------------
-- ტექსტი
---------------------------------------------------------------------------
function EffectsController.FloatText(position: Vector3, text: string, gradient: string?, size: number?, duration: number?)
	if not EffectsController.ShowTexts then
		return -- ✂️ წარწერები დაფაზე გამორთულია: თამაშს ხელს არ უშლის
	end
	if not EffectsController.Enabled then
		return
	end
	duration = duration or 1.2
	local p = holder(position, duration + 0.2)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(size or 6, (size or 6) * 0.35)
	bb.StudsOffset = Vector3.new(0, 2, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = p
	bb.Parent = p
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Rotation = math.random(-8, 8)
	label.Parent = bb
	local g = Instance.new("UIGradient")
	local c = GRADIENTS[gradient or "Gold"] or GRADIENTS.Gold
	g.Color = ColorSequence.new(c[1], c[2])
	g.Rotation = 90
	g.Parent = label
	local s = Instance.new("UIStroke")
	s.Color = OUTLINE
	s.Thickness = 3
	s.Parent = label
	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = label
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(bb, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 5, 0) }):Play()
	task.delay(duration * 0.6, function()
		TweenService:Create(label, TweenInfo.new(duration * 0.4), { TextTransparency = 1 }):Play()
		TweenService:Create(s, TweenInfo.new(duration * 0.4), { Transparency = 1 }):Play()
	end)
end

---------------------------------------------------------------------------
-- ნაწილაკები
---------------------------------------------------------------------------
local PRESETS = {
	Stars = { Texture = SPARKLE, Colors = { Color3.fromRGB(233, 233, 233), Color3.fromRGB(186, 186, 186) }, Count = 26, Speed = { 8, 16 }, Size = 0.9, Life = { 0.5, 0.9 }, Gravity = -20 },
	Sparkle = { Texture = SPARKLE, Colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(203, 203, 203) }, Count = 20, Speed = { 3, 7 }, Size = 0.6, Life = { 0.6, 1.1 }, Gravity = 2 },
	Poof = { Texture = SMOKE, Colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(218, 218, 218) }, Count = 14, Speed = { 3, 6 }, Size = 2.2, Life = { 0.5, 0.8 }, Gravity = 0 },
	Energy = { Texture = SPARKLE, Colors = { Color3.fromRGB(218, 218, 218), Color3.fromRGB(164, 164, 164) }, Count = 30, Speed = { 2, 5 }, Size = 0.7, Life = { 0.8, 1.2 }, Gravity = 10 },
	Swirl = { Texture = SPARKLE, Colors = { Color3.fromRGB(195, 195, 195), Color3.fromRGB(106, 106, 106) }, Count = 30, Speed = { 4, 8 }, Size = 0.8, Life = { 0.5, 0.9 }, Gravity = 0 },
	Bees = { Texture = SPARKLE, Colors = { Color3.fromRGB(210, 210, 210), Color3.fromRGB(155, 155, 155) }, Count = 34, Speed = { 10, 18 }, Size = 0.7, Life = { 0.4, 0.7 }, Gravity = 0 },
	Fire = { Texture = FIRE, Colors = { Color3.fromRGB(203, 203, 203), Color3.fromRGB(128, 128, 128) }, Count = 18, Speed = { 4, 8 }, Size = 1.4, Life = { 0.4, 0.7 }, Gravity = 8 },
	Goo = { Texture = SMOKE, Colors = { Color3.fromRGB(219, 219, 219), Color3.fromRGB(164, 164, 164) }, Count = 16, Speed = { 3, 6 }, Size = 1.2, Life = { 0.5, 0.9 }, Gravity = -15 },
	Ice = { Texture = SPARKLE, Colors = { Color3.fromRGB(245, 245, 245), Color3.fromRGB(200, 200, 200) }, Count = 24, Speed = { 3, 7 }, Size = 0.7, Life = { 0.6, 1 }, Gravity = -5 },
	Bubbles = { Texture = SPARKLE, Colors = { Color3.fromRGB(230, 230, 230), Color3.fromRGB(182, 182, 182) }, Count = 22, Speed = { 2, 5 }, Size = 1.4, Life = { 0.9, 1.5 }, Gravity = 6 },
	Rainbow = {
		Texture = SPARKLE,
		Sequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(118, 118, 118)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(181, 181, 181)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(224, 224, 224)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(158, 158, 158)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(135, 135, 135)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(127, 127, 127)),
		}),
		Colors = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
		Count = 36,
		Speed = { 8, 15 },
		Size = 0.9,
		Life = { 0.6, 1 },
		Gravity = -10,
	},
}

function EffectsController.Burst(position: Vector3, kind: string, scale: number?)
	if not EffectsController.Enabled then
		return
	end
	local preset = PRESETS[kind] or PRESETS.Stars
	scale = scale or 1
	local p = holder(position, preset.Life[2] + 0.5)
	local e = Instance.new("ParticleEmitter")
	e.Texture = preset.Texture
	e.Color = preset.Sequence or ColorSequence.new(preset.Colors[1], preset.Colors[2])
	e.LightEmission = 0.8
	e.LightInfluence = 0
	e.Rate = 0
	e.Lifetime = NumberRange.new(preset.Life[1], preset.Life[2])
	e.Speed = NumberRange.new(preset.Speed[1] * scale, preset.Speed[2] * scale)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, preset.Gravity, 0)
	e.Drag = 2
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-200, 200)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, preset.Size * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0, 1)
	e.Parent = p
	e:Emit(math.floor(preset.Count * scale))
end

-- 🎉 ფერადი კონფეტი (ფიზიკით)
function EffectsController.Confetti(position: Vector3, count: number?, power: number?)
	if not EffectsController.Enabled then
		return
	end
	power = power or 1
	for i = 1, count or 24 do
		local c = Instance.new("Part")
		c.Name = "Confetti"
		c.Size = Vector3.new(0.35, 0.05, 0.22)
		c.Color = CONFETTI_COLORS[(i % #CONFETTI_COLORS) + 1]
		c.Material = Enum.Material.SmoothPlastic
		c.CanQuery = false
		c.CanTouch = false
		c.CanCollide = true
		c.Massless = true
		c.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		c.Parent = folder
		local dir = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5).Unit
		c.AssemblyLinearVelocity = dir * math.random(6, 14) * power + Vector3.new(0, math.random(16, 26) * power, 0)
		c.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), math.random(-20, 20), math.random(-20, 20))
		Debris:AddItem(c, 3 + math.random())
	end
end

-- 🛡️ მინის ნამსხვრევები
function EffectsController.Shards(position: Vector3, color: Color3?)
	if not EffectsController.Enabled then
		return
	end
	for _ = 1, 12 do
		local s = Instance.new("Part")
		s.Name = "Shard"
		s.Size = Vector3.new(0.3, 0.3, 0.06)
		s.Color = color or Color3.fromRGB(194, 194, 194)
		s.Material = Enum.Material.SmoothPlastic
		s.Transparency = 0.2
		s.CanQuery = false
		s.CanTouch = false
		s.CanCollide = false
		s.CFrame = CFrame.new(position + Vector3.new(0, 1.2, 0)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		s.Parent = folder
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5).Unit
		s.AssemblyLinearVelocity = dir * math.random(10, 18)
		s.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), 0)
		TweenService:Create(s, TweenInfo.new(0.8), { Transparency = 1 }):Play()
		Debris:AddItem(s, 0.9)
	end
end

-- ✨ სინათლის სვეტი
function EffectsController.Beam(position: Vector3, color: Color3, height: number?)
	if not EffectsController.Enabled then
		return
	end
	height = height or 14
	local b = Instance.new("Part")
	b.Name = "Beam"
	b.Shape = Enum.PartType.Cylinder
	b.Size = Vector3.new(height, 1.6, 1.6)
	b.CFrame = CFrame.new(position + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	b.Material = Enum.Material.SmoothPlastic
	b.Color = color
	b.Transparency = 0.25
	b.Anchored = true
	b.CanCollide = false
	b.CanQuery = false
	b.CanTouch = false
	b.Parent = folder
	TweenService:Create(b, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
		Size = Vector3.new(height, 0.1, 0.1),
	}):Play()
	Debris:AddItem(b, 1)
end

-- 🎆 ფეიერვერკი
function EffectsController.Fireworks(center: Vector3, count: number?)
	if not EffectsController.Enabled then
		return
	end
	task.spawn(function()
		for i = 1, count or 6 do
			local pos = center + Vector3.new(math.random(-10, 10), 10 + math.random(0, 8), math.random(-10, 10))
			EffectsController.Burst(pos, if i % 2 == 0 then "Stars" else "Swirl", 1.6)
			EffectsController.Burst(pos, "Sparkle", 1.4)
			task.wait(0.25 + math.random() * 0.2)
		end
	end)
end

return EffectsController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "InputController", "ModuleScript", [=[
--[[
	InputController — Chess VS Checkers!
	მაუსით / თითით თამაში:
	  1. დააჭირე შენს ფიგურას → გამოჩნდება მონიშვნები:
	     🟢 სვლა · 🔴 BONK · 🔵 ფარის გატეხვა
	  2. დააჭირე მონიშნულ უჯრას → სვლა იგზავნება სერვერზე (სერვერი ამოწმებს)
	  3. უნარის ბარათი → მონიშნე სამიზნე (💜) — ან ჯერ ფიგურა (💙), მერე ადგილი
	  ჯაჭვის დროს ფიგურა ავტომატურად არჩეულია. Esc / მარჯვენა ღილაკი = გაუქმება.

	ლეგალურ სვლებს კლიენტიც ითვლის იმავე RulesEngine-ით, რომელსაც სერვერი იყენებს.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RulesEngine = require(Shared.Rules.RulesEngine)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local Signal = require(Shared.Util.Signal)

local Controllers = script.Parent
local BoardRenderer = require(Controllers.BoardRenderer)
local SoundController = require(Controllers.SoundController)

local InputController = {}
InputController.ModeChanged = Signal.new() -- (mode, abilityId)
InputController.Message = Signal.new() -- (text, kind)
-- MatchHUD აყენებს: function(callback(kind))
InputController.OnPromotion = nil

local REASONS = {
	Energy = "Not enough ⚡ energy!",
	UltLimit = "Ultimate already used (max 2 per match, 1 per turn)!",
	QuickUsed = "You already used a Quick ability this turn!",
	MaxUses = "No uses left for this ability!",
	AfterMove = "Abilities can only be used at the start of your turn!",
	NotYourTurn = "Wait for your turn!",
	Active = "Already active!",
	NotEquipped = "This ability isn't equipped.",
}

local side: string? = nil
local active = false
local localState = nil
local legal = {}
local selected: number? = nil
local mode = "Idle" -- "Idle" | "Piece" | "AbilityTarget" | "AbilityFrom" | "AbilityTo"
local abilityId: string? = nil
local abilityActions = {}
local abilityFrom: number? = nil
local pending = false
local pendingSince = 0
local hoverIdx: number? = nil

local function remote()
	return Shared:WaitForChild("Remotes"):WaitForChild("MatchAction")
end

local function myTurn(): boolean
	if not active or not localState or pending then
		return false
	end
	if BoardRenderer.IsBusy() then
		return false
	end
	return localState.Turn == side and localState.Winner == nil
end

local function setMode(m: string, id: string?)
	mode = m
	abilityId = id
	InputController.ModeChanged:Fire(m, id)
end

local function clearSelection()
	selected = nil
	abilityFrom = nil
	abilityActions = {}
	setMode("Idle", nil)
	BoardRenderer.SetLayer("Interaction", nil)
end

local function movesFrom(i: number)
	local list = {}
	for _, a in legal do
		if a.Type == "Move" and a.From == i then
			table.insert(list, a)
		end
	end
	return list
end

local function moveKind(a): string
	if a.Over or a.Capture then
		local victim = a.Capture and localState.Pieces[a.Capture]
		if victim and victim.HP > 1 then
			return "Shield"
		end
		return "Capture"
	end
	return "Move"
end

local function showPiece(i: number)
	local list = { { Idx = i, Kind = "Select" } }
	for _, a in movesFrom(i) do
		table.insert(list, { Idx = a.To, Kind = moveKind(a) })
	end
	BoardRenderer.SetLayer("Interaction", list)
end

local function send(action)
	pending = true
	pendingSince = os.clock()
	BoardRenderer.SetLayer("Interaction", nil)
	remote():FireServer(action)
	selected = nil
	abilityFrom = nil
	setMode("Idle", nil)
end

local function sendMove(a)
	if a.Promotion and InputController.OnPromotion then
		InputController.OnPromotion(function(kind)
			send({ Type = "Move", From = a.From, To = a.To, Promote = kind })
		end)
		return
	end
	send({ Type = "Move", From = a.From, To = a.To })
end

local function selectPiece(i: number): boolean
	if #movesFrom(i) == 0 then
		return false
	end
	selected = i
	setMode("Piece", nil)
	SoundController.Play("Select")
	showPiece(i)
	return true
end

-- ჯაჭვის დროს: ფიგურა ავტომატურად არჩეულია
local function autoSelectChain()
	if localState and localState.Chain and myTurn() then
		local p = localState.Pieces[localState.Chain.PieceId]
		if p then
			selectPiece(RulesEngine.BoardState.Idx(p.X, p.Y))
		end
	end
end

---------------------------------------------------------------------------
-- უნარები
---------------------------------------------------------------------------
local function showAbility()
	local list = {}
	if mode == "AbilityTarget" then
		for _, a in abilityActions do
			table.insert(list, { Idx = a.Target, Kind = "Ability" })
		end
	elseif mode == "AbilityFrom" then
		local seen = {}
		for _, a in abilityActions do
			if not seen[a.From] then
				seen[a.From] = true
				table.insert(list, { Idx = a.From, Kind = "From" })
			end
		end
	elseif mode == "AbilityTo" then
		table.insert(list, { Idx = abilityFrom, Kind = "Select" })
		for _, a in abilityActions do
			if a.From == abilityFrom then
				table.insert(list, { Idx = a.To, Kind = "Ability" })
			end
		end
	end
	BoardRenderer.SetLayer("Interaction", list)
end

function InputController.StartAbility(id: string)
	if not active or not localState then
		return
	end
	if mode ~= "Idle" and mode ~= "Piece" and abilityId == id then
		clearSelection()
		return
	end
	if not myTurn() then
		InputController.Message:Fire(REASONS.NotYourTurn, "Error")
		return
	end
	local ok, reason = RulesEngine.CanUseAbility(localState, side, id)
	if not ok then
		InputController.Message:Fire(REASONS[reason] or "Can't use that now!", "Error")
		SoundController.Play("Error")
		return
	end
	local actions = RulesEngine.GetAbilityActions(localState, side, id)
	if #actions == 0 then
		InputController.Message:Fire("No valid targets right now!", "Error")
		SoundController.Play("Error")
		return
	end
	local first = actions[1]
	if not first.Target and not first.From then
		send({ Type = "Ability", Id = id })
		return
	end
	selected = nil
	abilityActions = actions
	abilityFrom = nil
	SoundController.Play("Select", nil, 1.2)
	if first.Target then
		setMode("AbilityTarget", id)
	else
		setMode("AbilityFrom", id)
	end
	showAbility()
	local def = AbilityConfig.Abilities[id]
	InputController.Message:Fire(def.Icon .. " " .. def.Name .. ": choose a target (Esc to cancel)", "Info")
end

function InputController.CancelAbility()
	if mode == "AbilityTarget" or mode == "AbilityFrom" or mode == "AbilityTo" then
		clearSelection()
		autoSelectChain()
	end
end

function InputController.EndTurn()
	if myTurn() and localState and (localState.Phase == "Chain" or localState.Phase == "Extra") then
		send({ Type = "EndTurn" })
	end
end

---------------------------------------------------------------------------
-- დაწკაპუნება
---------------------------------------------------------------------------
local dragFrom: number? = nil

-- მაუსის ქვეშ მხოლოდ „საინტერესო“ უჯრა ნათდება: შენი ფიგურა, რომელსაც სვლა აქვს, ან სვლის ადგილი
local function isHoverable(i: number): boolean
	if #movesFrom(i) > 0 then
		return true
	end
	if selected then
		for _, a in movesFrom(selected) do
			if a.To == i then
				return true
			end
		end
	end
	for _, a in abilityActions do
		if a.Target == i or a.From == i or a.To == i then
			return true
		end
	end
	return false
end

-- 🖱️ რომელ უჯრას გულისხმობს მოთამაშე: თუ მაღალი ფიგურა ფარავს უჯრას, რომელზეც შეიძლება სვლა — ვირჩევთ იმ უჯრას
local function pickSquare(screenPos: Vector2): number?
	local pieceIdx, planeIdx = BoardRenderer.SquaresAt(screenPos)
	if pieceIdx ~= planeIdx and planeIdx then
		local function isTarget(i)
			if mode == "AbilityTarget" then
				for _, a in abilityActions do
					if a.Target == i then
						return true
					end
				end
			elseif mode == "AbilityTo" then
				for _, a in abilityActions do
					if a.From == abilityFrom and a.To == i then
						return true
					end
				end
			elseif selected then
				for _, a in movesFrom(selected) do
					if a.To == i then
						return true
					end
				end
			end
			return false
		end
		if isTarget(planeIdx) and not (pieceIdx and isTarget(pieceIdx)) then
			return planeIdx
		end
	end
	return pieceIdx
end

local function onClick(screenPos: Vector2)
	if not active then
		return
	end
	if not myTurn() then
		if localState and not localState.Winner and localState.Turn ~= side and not BoardRenderer.IsBusy() then
			InputController.Message:Fire(REASONS.NotYourTurn, "Info")
		end
		return
	end
	local i = pickSquare(screenPos)
	if not i then
		if mode == "Piece" and not (localState and localState.Chain) then
			clearSelection()
		end
		return
	end

	if mode == "AbilityTarget" then
		for _, a in abilityActions do
			if a.Target == i then
				send({ Type = "Ability", Id = abilityId, Target = i })
				return
			end
		end
		SoundController.Play("Error")
		return
	elseif mode == "AbilityFrom" or mode == "AbilityTo" then
		if mode == "AbilityTo" then
			for _, a in abilityActions do
				if a.From == abilityFrom and a.To == i then
					send({ Type = "Ability", Id = abilityId, From = a.From, To = a.To })
					return
				end
			end
		end
		for _, a in abilityActions do
			if a.From == i then
				abilityFrom = i
				mode = "AbilityTo"
				SoundController.Play("Select")
				showAbility()
				return
			end
		end
		SoundController.Play("Error")
		return
	end

	if selected then
		for _, a in movesFrom(selected) do
			if a.To == i then
				sendMove(a)
				return
			end
		end
		if i == selected and not (localState and localState.Chain) then
			clearSelection() -- იგივე ფიგურაზე მეორე კლიკი = გაუქმება
			return
		end
	end
	if not selectPiece(i) then
		local p = localState and RulesEngine.BoardState.PieceAt(localState, RulesEngine.BoardState.XY(i))
		if p and p.Side == side then
			SoundController.Play("Error")
			InputController.Message:Fire("That piece can't move right now", "Info")
		end
		if localState.Chain then
			autoSelectChain()
		else
			clearSelection()
		end
	end
end

---------------------------------------------------------------------------
-- საჯარო
---------------------------------------------------------------------------
function InputController.Init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if not active then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape or input.UserInputType == Enum.UserInputType.MouseButton2 then
			if mode ~= "Idle" then
				InputController.CancelAbility()
				if mode == "Piece" and not (localState and localState.Chain) then
					clearSelection()
				end
			end
			return
		end
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			onClick(Vector2.new(input.Position.X, input.Position.Y))
			dragFrom = if mode == "Piece" then selected else nil
		end
	end)

	-- ✋ გადათრევა: ფიგურას დააჭირე, გადაიტანე და გაუშვი სასურველ უჯრაზე
	UserInputService.InputEnded:Connect(function(input)
		if not active or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local from = dragFrom
		dragFrom = nil
		if not from or selected ~= from or mode ~= "Piece" or not myTurn() then
			return
		end
		local i = pickSquare(Vector2.new(input.Position.X, input.Position.Y))
		if i and i ~= from then
			for _, a in movesFrom(from) do
				if a.To == i then
					sendMove(a)
					return
				end
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not active or input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local i = if myTurn() then pickSquare(Vector2.new(input.Position.X, input.Position.Y)) else nil
		if i and not isHoverable(i) then
			i = nil
		end
		if i ~= hoverIdx then
			hoverIdx = i
			BoardRenderer.SetLayer("Hover", if i then { { Idx = i, Kind = "Hover" } } else nil)
		end
	end)

	BoardRenderer.StateApplied:Connect(function(state)
		InputController.Refresh(state)
	end)

	-- თუ სერვერმა არ უპასუხა 4 წამში — ვხსნით ბლოკს
	task.spawn(function()
		while true do
			task.wait(1)
			if pending and os.clock() - pendingSince > 4 then
				pending = false
			end
		end
	end)
end

function InputController.Begin(yourSide: string)
	side = yourSide
	active = yourSide == "Chess" or yourSide == "Checkers"
	pending = false
	clearSelection()
end

function InputController.End()
	active = false
	localState = nil
	legal = {}
	pending = false
	hoverIdx = nil
	clearSelection()
end

function InputController.Refresh(serialized)
	if not side then
		return
	end
	localState = RulesEngine.Deserialize(serialized)
	pending = false
	legal = if active and localState.Turn == side and not localState.Winner then RulesEngine.GetLegalActions(localState) else {}
	clearSelection()
	BoardRenderer.SetLayer("Hover", nil)
	hoverIdx = nil
	if localState.Chain then
		-- ანიმაციების დასრულებას ველოდებით, მერე ავტომატურად ვირჩევთ ჯაჭვის ფიგურას
		local token = localState
		task.spawn(function()
			local t0 = os.clock()
			while BoardRenderer.IsBusy() and os.clock() - t0 < 3 do
				task.wait(0.05)
			end
			if localState == token and mode == "Idle" then
				autoSelectChain()
			end
		end)
	end
end

function InputController.GetLocalState()
	return localState
end

function InputController.IsMyTurn(): boolean
	return myTurn()
end

function InputController.GetMode(): (string, string?)
	return mode, abilityId
end

return InputController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "LobbyController", "ModuleScript", [=[
--[[
	LobbyController — Chess VS Checkers!
	• დეკორაციების ანიმაცია (CollectionService თეგები): "Spin" (ტრიალი), "Bob" (ზემოთ-ქვემოთ), "JumpPad" (ახტომა)
	• ProximityPrompt-ები: ⚡ Quick Match პორტალი, 🤖 ბოტის კარები, 🛒 მაღაზია, 🎟️ Codes, 🎁 Daily
	• Expert კარის ბოქლომი ქრება, როცა OMEGA გაიხსნება
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Client = script.Parent.Parent
local UI = Client:WaitForChild("UI")
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local PlayMenu = require(UI.PlayMenu)

local player = Players.LocalPlayer

local LobbyController = {}

local spinners = {} -- [inst] = { Base = CFrame, Speed = deg/s }
local bobbers = {} -- [inst] = { Base = CFrame, Height, Speed, Phase }
local padCooldown = 0

local function pivotOf(inst: Instance): CFrame?
	if inst:IsA("Model") then
		return inst:GetPivot()
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end
	return nil
end

local function setPivot(inst: Instance, cf: CFrame)
	if inst:IsA("Model") then
		inst:PivotTo(cf)
	elseif inst:IsA("BasePart") then
		inst.CFrame = cf
	end
end

local function addSpin(inst: Instance)
	local base = pivotOf(inst)
	if base then
		spinners[inst] = { Base = base, Speed = inst:GetAttribute("SpinSpeed") or 30 }
	end
end

local function addBob(inst: Instance)
	local base = pivotOf(inst)
	if base then
		bobbers[inst] = {
			Base = base,
			Height = inst:GetAttribute("BobHeight") or 1,
			Speed = inst:GetAttribute("BobSpeed") or 1,
			Phase = math.random() * math.pi * 2,
		}
	end
end

local function onPrompt(prompt: ProximityPrompt)
	local action = prompt:GetAttribute("Action")
	if action == "QuickMatch" then
		PlayMenu.Open("Quick")
	elseif action == "BotDoor" then
		PlayMenu.Open("Bot", { Level = prompt:GetAttribute("Level") })
	elseif action == "VIPLounge" then
		if player:GetAttribute("Pass_VIP") then
			UIKit.Remote("LobbyAction"):FireServer({ Action = "VIPLounge" })
		else
			local ok, ShopUI = pcall(require, UI:FindFirstChild("ShopUI"))
			if ok and ShopUI then
				ShopUI.PromptPass("VIP")
			end
		end
	elseif action == "LeaveLounge" then
		UIKit.Remote("LobbyAction"):FireServer({ Action = "LeaveLounge" })
	elseif action == "Shop" or action == "Codes" or action == "Daily" then
		local map = { Shop = "ShopUI", Codes = "CodesUI", Daily = "DailyRewardUI" }
		local module = UI:FindFirstChild(map[action])
		local opened = false
		if module then
			local ok, ui = pcall(require, module)
			if ok and type(ui) == "table" and type(ui.Open) == "function" then
				ui.Open()
				opened = true
			end
		end
		if not opened then
			Notifications.Toast("🚧 Coming in the next update!", "Info", 2.5)
		end
	end
end

local function setupJumpPad(pad: BasePart)
	pad.Touched:Connect(function(hit)
		local char = player.Character
		if not char or not hit:IsDescendantOf(char) then
			return
		end
		if os.clock() - padCooldown < 0.8 then
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		padCooldown = os.clock()
		local power = pad:GetAttribute("Power") or 90
		local push = pad:GetAttribute("Push") or 20
		local dir = Vector3.new(pad:GetAttribute("DirX") or 0, 0, pad:GetAttribute("DirZ") or 0)
		root.AssemblyLinearVelocity = dir * push + Vector3.new(0, power, 0)
		UIKit.PlaySound("JumpPad")
	end)
end

local function updateExpertLock()
	local lobby = workspace:FindFirstChild("Lobby")
	local arena = lobby and lobby:FindFirstChild("BotArena")
	local door = arena and arena:FindFirstChild("DoorExpert")
	local lock = door and door:FindFirstChild("Lock")
	if lock then
		local unlocked = player:GetAttribute("ExpertUnlocked") == true
		for _, p in lock:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if unlocked then 1 else 0
			end
		end
		for _, p in lock:GetChildren() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if unlocked then 1 else 0
			end
		end
	end
end

function LobbyController.Init()
	for _, inst in CollectionService:GetTagged("Spin") do
		addSpin(inst)
	end
	for _, inst in CollectionService:GetTagged("Bob") do
		addBob(inst)
	end
	for _, pad in CollectionService:GetTagged("JumpPad") do
		if pad:IsA("BasePart") then
			setupJumpPad(pad)
		end
	end
	CollectionService:GetInstanceAddedSignal("Spin"):Connect(function(inst)
		task.wait(0.1)
		addSpin(inst)
	end)
	CollectionService:GetInstanceAddedSignal("Bob"):Connect(function(inst)
		task.wait(0.1)
		addBob(inst)
	end)
	CollectionService:GetInstanceRemovedSignal("Spin"):Connect(function(inst)
		spinners[inst] = nil
	end)
	CollectionService:GetInstanceRemovedSignal("Bob"):Connect(function(inst)
		bobbers[inst] = nil
	end)
	CollectionService:GetInstanceAddedSignal("JumpPad"):Connect(function(pad)
		if pad:IsA("BasePart") then
			setupJumpPad(pad)
		end
	end)

	ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
		if who == player then
			onPrompt(prompt)
		end
	end)

	player:GetAttributeChangedSignal("ExpertUnlocked"):Connect(updateExpertLock)
	task.delay(2, updateExpertLock)
end

function LobbyController.Start()
	local t = 0
	RunService.RenderStepped:Connect(function(dt)
		t += dt
		-- ⚡ შორს მყოფ ობიექტებს არ ვამოძრავებთ (FPS-ისთვის — გრაფიკა მაღალ ხარისხზე რჩება)
		local camPos = workspace.CurrentCamera.CFrame.Position
		local function far(base: CFrame): boolean
			return (base.Position - camPos).Magnitude > 160
		end
		for inst, s in spinners do
			if not inst.Parent then
				spinners[inst] = nil
				continue
			end
			if far(s.Base) then
				continue
			end
			if not bobbers[inst] then
				setPivot(inst, s.Base * CFrame.Angles(0, math.rad(s.Speed * t), 0))
			end
		end
		for inst, b in bobbers do
			if not inst.Parent then
				bobbers[inst] = nil
				continue
			end
			if far(b.Base) then
				continue
			end
			local offset = Vector3.new(0, math.sin(t * b.Speed * math.pi + b.Phase) * b.Height, 0)
			local spin = spinners[inst]
			local rot = if spin then CFrame.Angles(0, math.rad(spin.Speed * t), 0) else CFrame.identity
			setPivot(inst, (b.Base + offset) * rot)
		end
	end)
end

return LobbyController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "ProfileController", "ModuleScript", [=[
--[[
	ProfileController — Chess VS Checkers!
	კლიენტზე მოთამაშის პროფილი (Coins, Gems, დონე, ნივთები, დავალებები...).
	სერვერი აგზავნის ProfileUpdated-ს ყოველ ცვლილებაზე → Changed სიგნალი → UI ახლდება.
	ასევე: Faction War-ის ანგარიში და ღია Party-ების სია.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Signal = require(Shared.Util.Signal)

local ProfileController = {}
ProfileController.Data = nil
ProfileController.Changed = Signal.new() -- (data, previous)
ProfileController.Faction = nil
ProfileController.FactionChanged = Signal.new()
ProfileController.Parties = {}
ProfileController.PartiesChanged = Signal.new()

local function remote(name: string)
	return Shared:WaitForChild("Remotes"):WaitForChild(name)
end

local function set(data)
	if type(data) ~= "table" then
		return
	end
	local previous = ProfileController.Data
	ProfileController.Data = data
	ProfileController.Changed:Fire(data, previous)
end

function ProfileController.Init()
	remote("ProfileUpdated").OnClientEvent:Connect(set)
	remote("FactionStatus").OnClientEvent:Connect(function(status)
		ProfileController.Faction = status
		ProfileController.FactionChanged:Fire(status)
	end)
	remote("PartyList").OnClientEvent:Connect(function(payload)
		ProfileController.Parties = payload and payload.Parties or {}
		ProfileController.PartiesChanged:Fire(ProfileController.Parties)
	end)
	task.spawn(function()
		local ok, data = pcall(function()
			return remote("GetProfile"):InvokeServer()
		end)
		if ok and data and not ProfileController.Data then
			set(data)
		end
	end)
end

function ProfileController.Get()
	return ProfileController.Data
end

-- მოუწოდებს fn-ს ახლავე (თუ მონაცემი უკვე არის) და ყოველ ცვლილებაზე
function ProfileController.Observe(fn)
	if ProfileController.Data then
		task.spawn(fn, ProfileController.Data)
	end
	return ProfileController.Changed:Connect(fn)
end

function ProfileController.Owns(category: string, id: string): boolean
	local d = ProfileController.Data
	return d ~= nil and d.Owned[category] ~= nil and d.Owned[category][id] == true
end

function ProfileController.HasPass(key: string): boolean
	local d = ProfileController.Data
	return d ~= nil and d.Passes ~= nil and d.Passes[key] == true
end

function ProfileController.Invoke(name: string, payload)
	local ok, result = pcall(function()
		return remote(name):InvokeServer(payload)
	end)
	if ok then
		return result
	end
	return { Ok = false, Message = "Connection problem — try again." }
end

return ProfileController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "Controllers"}, "SoundController", "ModuleScript", [=[
--[[
	SoundController — Chess VS Checkers!
	• Play(name, position?, pitch?) — ეფექტი ერთი „Sound Sprite“ ფაილიდან (PlaybackRegion)
	   position-ით = 3D ხმა დაფაზე
	• Jingle(name) — მოკლე მელოდია (J_Victory, J_Crown ...)
	• ლობის მუსიკა; მატჩის დროს უფრო ჩუმად
	ID-ები: ReplicatedStorage → Shared → Config → SoundConfig (SpriteId, MusicId)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SoundConfig = require(Shared.Config.SoundConfig)

local SoundController = {}
SoundController.Volume = 1

local folder: Folder
local music: Sound? = nil
local enabled = false
local spriteId = ""
local musicId = ""

-- 🔎 Studio-ში შემოტანილი (Asset Manager → გადათრეული) ხმების ავტომატური პოვნა სახელით
local function findImported(keys)
	for _, container in { SoundService, game:GetService("ReplicatedStorage"), workspace } do
		for _, d in container:GetDescendants() do
			if d:IsA("Sound") and d.SoundId ~= "" and not d:IsDescendantOf(folder) then
				local name = string.lower((string.gsub(d.Name, "[%s%-]", "_")))
				for _, k in keys do
					if string.find(name, k, 1, true) then
						d.Playing = false
						return d.SoundId
					end
				end
			end
		end
	end
	return ""
end
local lastPlayed = {}

local function makeSound(name: string, parent: Instance, pitch: number?)
	local region = SoundConfig.Sprite[name]
	if not region then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = spriteId
	s.Volume = (SoundConfig.Volumes[name] or 0.5) * SoundController.Volume
	s.PlaybackSpeed = (pitch or 1) * (if string.sub(name, 1, 2) == "J_" then 1 else (0.97 + math.random() * 0.06))
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(region.Start, region.Start + region.Length)
	s.RollOffMinDistance = 40
	s.RollOffMaxDistance = 250
	s.Parent = parent
	return s, region.Length
end

function SoundController.Init()
	folder = Instance.new("Folder")
	folder.Name = "CvCSounds"
	folder.Parent = SoundService
	task.spawn(function()
		-- ჯერ SoundConfig-ის ID, თუ ცარიელია — ვეძებთ Studio-ში შემოტანილ "CvC_SFX" / "CvC_Music" ხმებს (10 წამამდე)
		local t0 = os.clock()
		repeat
			spriteId = if SoundConfig.SpriteId ~= "" then SoundConfig.SpriteId else findImported({ "cvc_sfx", "cvcsfx" })
			musicId = if SoundConfig.MusicId ~= "" then SoundConfig.MusicId else findImported({ "cvc_music", "cvcmusic" })
			if spriteId == "" or musicId == "" then
				task.wait(1)
			end
		until (spriteId ~= "" and musicId ~= "") or os.clock() - t0 > 10
		SoundController.StartAudio()
	end)
end

function SoundController.StartAudio()
	enabled = spriteId ~= ""
	if not enabled then
		warn("[Sounds] No sound file found → effects are muted. Import Assets/Audio/CvC_SFX.wav into Studio (see Docs/08_Sounds_Upload.md).")
	else
		task.spawn(function()
			local probe = Instance.new("Sound")
			probe.SoundId = spriteId
			pcall(function()
				ContentProvider:PreloadAsync({ probe })
			end)
		end)
	end
	if musicId ~= "" and not music then
		music = Instance.new("Sound")
		music.Name = "LobbyMusic"
		music.SoundId = musicId
		music.Volume = SoundConfig.MusicVolume
		music.Looped = true
		music.Parent = SoundService
		music:Play()
		if SoundController.RefreshMusic then
			SoundController.RefreshMusic()
		end
	end
end

function SoundController.Play(name: string, position: Vector3?, pitch: number?)
	if not enabled or not folder or SoundController.Volume <= 0 then
		return
	end
	-- ერთი და იგივე ხმა ძალიან ხშირად არ ჟღერდეს (ყურს არ აწუხებს)
	local now = os.clock()
	if lastPlayed[name] and now - lastPlayed[name] < 0.05 then
		return
	end
	lastPlayed[name] = now
	if position then
		local holder = Instance.new("Part")
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(0.2, 0.2, 0.2)
		holder.Position = position
		holder.Parent = workspace
		local s, length = makeSound(name, holder, pitch)
		if s then
			s:Play()
			Debris:AddItem(holder, length / s.PlaybackSpeed + 0.5)
		else
			holder:Destroy()
		end
	else
		local s, length = makeSound(name, folder, pitch)
		if s then
			s:Play()
			Debris:AddItem(s, length / s.PlaybackSpeed + 0.5)
		end
	end
end

function SoundController.Jingle(name: string)
	SoundController.Play("J_" .. name)
end

local musicLevel, ducked = 0.5, false
local function applyMusic()
	if music then
		music.Volume = SoundConfig.MusicVolume * 2 * musicLevel * (if ducked then 0.35 else 1)
	end
end

function SoundController.SetMusicVolume(v: number)
	musicLevel = v
	applyMusic()
end

function SoundController.SetMusicDucked(on: boolean)
	ducked = on
	applyMusic()
end

SoundController.RefreshMusic = applyMusic

return SoundController
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "AdminUI", "ModuleScript", [=[
--[[
	AdminUI — Chess VS Checkers!
	🛠️ ადმინ პანელი (ჩანს მხოლოდ თამაშის შემქმნელს / ადმინებს).
	მოთამაშის სახელი → Game Pass-ის მიცემა ან წართმევა (ერთი ან ყველა).
	სერვერი ყველაფერს თავად ამოწმებს — ჩვეულებრივ მოთამაშეს ამის გამოყენება არ შეუძლია.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GamePassConfig = require(Shared.Config.GamePassConfig)

local UI = script.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)

local AdminUI = {}

local win
local box: TextBox
local resultLabel: TextLabel
local revokeMode = false
local modeButton

local ORDER = { "VIP", "DoubleCoins", "EmoteParty", "RoyalSkins", "PartyHost" }

local function send(passKey: string)
	local name = box.Text
	if name == "" then
		resultLabel.Text = "Type a player's username first."
		return
	end
	resultLabel.Text = "⏳ ..."
	local ok, r = pcall(function()
		return UIKit.Remote("AdminAction"):InvokeServer({ Action = if revokeMode then "Revoke" else "Grant", Target = name, Pass = passKey })
	end)
	if not ok or type(r) ~= "table" then
		resultLabel.Text = "Connection problem — try again."
		return
	end
	resultLabel.Text = r.Message or ""
	resultLabel.TextColor3 = if r.Ok then UIKit.Colors.Green else UIKit.Colors.Danger
	if r.Ok then
		Notifications.Toast(r.Message, "Success", 3)
	end
end

-- 📐 ზუსტი განლაგება (Content = 530 × 360):
--   6–28 წარწერა · 30–76 სახელის ველი · 88–130 რეჟიმი + ME · 144–246 პასები (3 სვეტი × 2 რიგი) · 260–330 შედეგი
local function build()
	win = UIKit.Window("Admin", "🛠️ ADMIN", Vector2.new(560, 410), "Purple")
	win.Frame.Position = UDim2.fromScale(0.5, 0.56) -- ზედა ზოლს (მონეტები / დონე) არ ეფარება
	local c = win.Content
	UIKit.Label({ Text = "Player username", Size = UDim2.fromOffset(530, 22), Position = UDim2.fromOffset(0, 6), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = c })
	local field = UIKit.Panel({ Size = UDim2.fromOffset(530, 46), Position = UDim2.fromOffset(0, 30), AnchorPoint = Vector2.zero, Gradient = false, Color = Color3.fromRGB(16, 16, 16), Parent = c })
	box = UIKit.New("TextBox", {
		Size = UDim2.new(1, -24, 1, -12),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Font = UIKit.Theme.Fonts.Bold,
		PlaceholderText = "type a username…",
		PlaceholderColor3 = Color3.fromRGB(110, 110, 110),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Parent = field,
	})

	modeButton = UIKit.Button({
		Text = "MODE: ✅ GIVE",
		Size = UDim2.fromOffset(350, 42),
		Position = UDim2.fromOffset(0, 88),
		Gradient = "Green",
		MaxTextSize = 20,
		OnClick = function()
			revokeMode = not revokeMode
			modeButton.Label.Text = if revokeMode then "MODE: 🗑️ REMOVE" else "MODE: ✅ GIVE"
		end,
		Parent = c,
	})
	UIKit.Button({
		Text = "👤 ME",
		Size = UDim2.fromOffset(166, 42),
		Position = UDim2.fromOffset(364, 88),
		Gradient = "Panel",
		MaxTextSize = 20,
		OnClick = function()
			box.Text = Players.LocalPlayer.Name
		end,
		Parent = c,
	})

	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(530, 102), Position = UDim2.fromOffset(0, 144), Parent = c })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(170, 46),
		CellPadding = UDim2.fromOffset(10, 10),
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	local short = { VIP = "👑 VIP", DoubleCoins = "💰 x2 Coins", EmoteParty = "🎉 Emotes", RoyalSkins = "💎 Royal Skins", PartyHost = "🎊 Party Host" }
	for i, key in ORDER do
		if type(GamePassConfig[key]) == "table" then
			UIKit.Button({
				Text = short[key] or key,
				Size = UDim2.fromOffset(170, 46),
				Gradient = "Panel",
				LayoutOrder = i,
				MaxTextSize = 18,
				OnClick = function()
					send(key)
				end,
				Parent = grid,
			})
		end
	end
	UIKit.Button({
		Text = "⭐ ALL",
		Size = UDim2.fromOffset(170, 46),
		Gradient = "Gold",
		TextColor = Color3.fromRGB(30, 24, 20),
		LayoutOrder = 99,
		MaxTextSize = 20,
		OnClick = function()
			send("ALL")
		end,
		Parent = grid,
	})

	resultLabel = UIKit.Label({
		Text = "Pick a mode, type a username, then press a pass. Saved forever.",
		Size = UDim2.fromOffset(530, 60),
		Position = UDim2.fromOffset(0, 262),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		MaxTextSize = 17,
		Parent = c,
	})
end

function AdminUI.Init()
	if not win then
		build()
	end
end

function AdminUI.Open()
	if not Players.LocalPlayer:GetAttribute("IsAdmin") then
		return
	end
	if not win then
		build()
	end
	win.Open()
end

return AdminUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "CodesUI", "ModuleScript", [=[
--[[
	CodesUI — Chess VS Checkers!
	🎟️ პრომო კოდის შეყვანა → REDEEM.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local CodesUI = {}

local win
local box: TextBox
local resultLabel: TextLabel

local function redeem()
	local code = box.Text
	if code == "" then
		return
	end
	local r = ProfileController.Invoke("RedeemCode", code)
	resultLabel.Text = r.Message or ""
	resultLabel.TextColor3 = if r.Ok then UIKit.Colors.Green else Color3.fromRGB(220, 110, 110)
	if r.Ok then
		Notifications.Toast(r.Message, "Reward", 4)
		box.Text = ""
	end
end

function CodesUI.Init()
	win = UIKit.Window("Codes", "🎟️ CODES", Vector2.new(560, 330), "Purple")
	UIKit.Label({ Text = "Enter a code for FREE rewards! 🎁", Size = UDim2.new(1, 0, 0, 32), Position = UDim2.fromOffset(0, 16), MaxTextSize = 24, Parent = win.Content })
	local frame = UIKit.Panel({ Size = UDim2.new(1, -60, 0, 60), Position = UDim2.new(0.5, 0, 0, 66), AnchorPoint = Vector2.new(0.5, 0), Gradient = false, Color = Color3.fromRGB(16, 16, 16), Parent = win.Content })
	box = UIKit.New("TextBox", {
		Size = UDim2.new(1, -24, 1, -12),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Font = UIKit.Theme.Fonts.Title,
		PlaceholderText = "TYPE CODE HERE",
		PlaceholderColor3 = Color3.fromRGB(123, 123, 123),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		ClearTextOnFocus = false,
		Parent = frame,
	})
	box.FocusLost:Connect(function(enter)
		if enter then
			redeem()
		end
	end)
	UIKit.Button({ Text = "✅ REDEEM", Size = UDim2.fromOffset(240, 58), Position = UDim2.new(0.5, 0, 0, 146), AnchorPoint = Vector2.new(0.5, 0), Gradient = "Green", MaxTextSize = 26, OnClick = redeem, Parent = win.Content })
	resultLabel = UIKit.Label({ Text = "💡 New codes come with every update — join our Roblox group!", Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 216), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = win.Content })
end

function CodesUI.Open()
	win.Open()
end

return CodesUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "DailyRewardUI", "ModuleScript", [=[
--[[
	DailyRewardUI — Chess VS Checkers!
	🎁 7 დღის კალენდარი. დღევანდელი ჯილდო ბზინავს → CLAIM. 👑 VIP-ს დამატებითი ბონუსი.
	თუ ჯილდო ხელმისაწვდომია, ფანჯარა თამაშში შესვლისას ავტომატურად იხსნება.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))
local EffectsController = require(Client:WaitForChild("Controllers"):WaitForChild("EffectsController"))

local DailyRewardUI = {}

local win
local grid: Frame
local claimButton
local info: TextLabel
local autoOpened = false

local function render()
	local data = ProfileController.Get()
	if not data or not data.Daily then
		return
	end
	local d = data.Daily
	for _, c in grid:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	for i, reward in d.Rewards do
		local isToday = i == d.Index
		local claimed = (i < d.Index) or (isToday and not d.CanClaim)
		local tile = UIKit.Panel({
			Name = "Day" .. i,
			Size = UDim2.fromOffset(110, 150),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if i == 7 then "Purple" elseif isToday and d.CanClaim then "Gold" else "Panel",
			StrokeColor = if isToday then Color3.new(1, 1, 1) else UIKit.Colors.Stroke,
			StrokeThickness = if isToday then 5 else 2,
			LayoutOrder = i,
			Parent = grid,
		})
		UIKit.Label({ Text = "DAY " .. i, Size = UDim2.new(1, -10, 0, 24), Position = UDim2.fromOffset(5, 8), MaxTextSize = 20, Parent = tile })
		UIKit.Label({ Text = if reward.Gems then "💎" else "💰", Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, 36), Stroke = false, Parent = tile })
		UIKit.Label({ Text = if reward.Gems then ("+" .. reward.Gems) else ("+" .. reward.Coins), Size = UDim2.new(1, -10, 0, 28), Position = UDim2.fromOffset(5, 92), Gradient = "Gold", MaxTextSize = 24, Parent = tile })
		if claimed then
			local done = UIKit.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 4, Parent = tile })
			UIKit.Corner(done)
			UIKit.Label({ Text = "✅", Size = UDim2.fromScale(0.6, 0.4), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, ZIndex = 5, Parent = done })
		end
	end
	claimButton:SetEnabled(d.CanClaim)
	claimButton:SetText(if d.CanClaim then "🎁 CLAIM DAY " .. d.Index else "⏰ Come back tomorrow!")
	local vip = if ProfileController.HasPass("VIP") then string.format("   👑 VIP bonus: +%d 💰 +%d 💎", d.VIPBonus.Coins, d.VIPBonus.Gems) else "   👑 VIP gets +50 💰 +1 💎 every day!"
	info.Text = "🔥 Streak: " .. d.Streak .. " day(s) — don't miss a day or it resets!" .. vip
end

function DailyRewardUI.Init()
	win = UIKit.Window("Daily", "🎁 DAILY REWARDS", Vector2.new(900, 380), "Gold")
	grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 160), Position = UDim2.fromOffset(0, 10), Parent = win.Content })
	UIKit.List(grid, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	info = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 180), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = win.Content })
	claimButton = UIKit.Button({
		Text = "🎁 CLAIM",
		Size = UDim2.fromOffset(320, 62),
		Position = UDim2.new(0.5, 0, 1, -10),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 28,
		OnClick = function()
			local r = ProfileController.Invoke("ClaimDaily")
			Notifications.Toast(r.Message or "", if r.Ok then "Reward" else "Error", 4)
			if r.Ok then
				local cam = workspace.CurrentCamera
				EffectsController.Confetti(cam.CFrame.Position + cam.CFrame.LookVector * 12, 30)
			end
		end,
		Parent = win.Content,
	})
	win.OnOpen = render
	ProfileController.Changed:Connect(function(data)
		if win.IsOpen() then
			render()
		end
		if not autoOpened and data.Daily and data.Daily.CanClaim and data.TutorialDone then
			autoOpened = true
			task.delay(2, function()
				DailyRewardUI.Open()
			end)
		end
	end)
end

function DailyRewardUI.Open()
	win.Open()
end

return DailyRewardUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "FactionUI", "ModuleScript", [=[
--[[
	FactionUI — Chess VS Checkers!
	⚔️ Faction War: ყოველკვირეული ბრძოლა — Team Chess vs Team Checkers.
	აირჩიე გუნდი (კვირაში ერთხელ) → შენი ყოველი მოგება ითვლება გუნდისთვის → გამარჯვებულებს 5 💎 + ტიტული.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local FactionUI = {}

local win
local scoreLabel: TextLabel
local barChess: Frame
local barCheckers: Frame
local teamLabel: TextLabel
local endsLabel: TextLabel
local chooseRow: Frame

local function render()
	local data = ProfileController.Get()
	local status = ProfileController.Faction
	local chess = (status and status.Chess) or (data and data.Faction and data.Faction.Totals.Chess) or 0
	local checkers = (status and status.Checkers) or (data and data.Faction and data.Faction.Totals.Checkers) or 0
	local total = math.max(1, chess + checkers)
	scoreLabel.Text = string.format("👑 %d   VS   %d ", chess, checkers)
	barChess.Size = UDim2.fromScale(math.max(0.02, chess / total), 1)
	barCheckers.Size = UDim2.fromScale(math.max(0.02, checkers / total), 1)
	local endsIn = (status and status.EndsIn) or (data and data.Faction and data.Faction.EndsIn) or 0
	endsLabel.Text = string.format("⏰ Ends in %dd %dh · Winners get %d 💎 + ⚔️ Faction Champion title", endsIn // 86400, (endsIn % 86400) // 3600, data and data.Faction and data.Faction.Reward or 5)
	local team = data and data.Faction and data.Faction.Team or ""
	chooseRow.Visible = team == ""
	teamLabel.Text = if team == "Chess" then "You fight for 👑 TEAM CHESS! Win matches to help!"
		elseif team == "Checkers" then "You fight for TEAM CHECKERS! Win matches to help!"
		else "Pick your team for this week:"
end

local function choose(team: string)
	local r = ProfileController.Invoke("ChooseFaction", team)
	Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 3)
end

function FactionUI.Init()
	win = UIKit.Window("Faction", "⚔️ FACTION WAR", Vector2.new(760, 460), "Danger")
	UIKit.Label({ Text = "Which is better — CHESS or CHECKERS? Prove it! 💥", Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 12), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 22, Parent = win.Content })
	scoreLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 50), Gradient = "Gold", StrokeThickness = 4, Parent = win.Content })
	local bar = UIKit.New("Frame", { Size = UDim2.new(1, -60, 0, 30), Position = UDim2.fromOffset(30, 116), BackgroundTransparency = 1, ClipsDescendants = true, Parent = win.Content })
	UIKit.Corner(bar, UDim.new(1, 0))
	UIKit.List(bar, 0, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left)
	barChess = UIKit.New("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 1, Parent = bar })
	UIKit.Gradient(barChess, "Chess", 0)
	barCheckers = UIKit.New("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 2, Parent = bar })
	UIKit.Gradient(barCheckers, "Checkers", 180)
	endsLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 156), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = win.Content })
	teamLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 196), MaxTextSize = 24, Parent = win.Content })
	chooseRow = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 120), Position = UDim2.fromOffset(0, 240), Parent = win.Content })
	UIKit.List(chooseRow, 20, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	UIKit.Button({ Text = "👑 TEAM CHESS", Size = UDim2.fromOffset(300, 96), Gradient = "Chess", LayoutOrder = 1, MaxTextSize = 30, OnClick = function()
		choose("Chess")
	end, Parent = chooseRow })
	UIKit.Button({ Text = "TEAM CHECKERS", Size = UDim2.fromOffset(300, 96), Gradient = "Checkers", LayoutOrder = 2, MaxTextSize = 30, OnClick = function()
		choose("Checkers")
	end, Parent = chooseRow })
	win.OnOpen = render
	ProfileController.Changed:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
	ProfileController.FactionChanged:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
end

function FactionUI.Open()
	win.Open()
end

return FactionUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "HUD", "ModuleScript", [=[
--[[
	HUD — Chess VS Checkers!
	ლობის მთავარი ეკრანი:
	  • ზედა ზოლი: 💰 Coins · 💎 Gems · ⭐ დონე + XP ზოლი · 🏆 Trophies + რანგი
	  • მარცხენა მენიუ: 🛒 SHOP · 🎒 ITEMS · 📜 QUESTS · 🎁 DAILY · 🎟️ CODES · ⚔️ FACTION · ⚙️ SETTINGS
	  • 👑 VIP ჩატის ტეგი
	მატჩის დროს იმალება.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared.Util.Format)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local PlayMenu = require(UI.PlayMenu)
local ShopUI = require(UI.ShopUI)
local InventoryUI = require(UI.InventoryUI)
local QuestsUI = require(UI.QuestsUI)
local DailyRewardUI = require(UI.DailyRewardUI)
local CodesUI = require(UI.CodesUI)
local SettingsUI = require(UI.SettingsUI)
local FactionUI = require(UI.FactionUI)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local HUD = {}

local screen: ScreenGui
local topBar: Frame
local menu: Frame
local player = game:GetService("Players").LocalPlayer
local coinsLabel: TextLabel
local gemsLabel: TextLabel
local levelLabel: TextLabel
local xpFill: Frame
local trophyLabel: TextLabel
local badges = {}
local lastCoins, lastGems = nil, nil

local function pill(name: string, width: number, gradient: string, order: number)
	local p = UIKit.Panel({
		Name = name,
		Size = UDim2.fromOffset(width, 50),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = gradient,
		StrokeColor = UIKit.Colors.Outline,
		StrokeThickness = 3,
		Corner = UDim.new(1, 0),
		LayoutOrder = order,
		Parent = topBar,
	})
	local label = UIKit.Label({ Name = "Value", Text = "…", Size = UDim2.new(1, -60, 1, -10), Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 26, Parent = p })
	return p, label
end

local function plus(parent: Instance, onClick)
	UIKit.Button({
		Text = "+",
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.new(1, -7, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Green",
		Corner = UDim.new(1, 0),
		MaxTextSize = 24,
		OnClick = onClick,
		Parent = parent,
	})
end

local function bump(label: TextLabel)
	local s = label:FindFirstChild("Bump") or UIKit.New("UIScale", { Name = "Bump", Parent = label })
	s.Scale = 1.25
	TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function menuButton(id: string, icon: string, text: string, gradient: string, order: number, onClick)
	local holder = UIKit.New("Frame", { Name = id, BackgroundTransparency = 1, Size = UDim2.fromOffset(92, 84), LayoutOrder = order, Parent = menu })
	local b = UIKit.Button({
		Name = "Button",
		Text = icon,
		Size = UDim2.fromOffset(76, 62),
		Position = UDim2.fromOffset(8, 0),
		Gradient = gradient,
		Corner = UDim.new(0, 16),
		MaxTextSize = 36,
		OnClick = onClick,
		Parent = holder,
	})
	UIKit.Label({ Text = text, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 64), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, Parent = holder })
	local badge = UIKit.New("Frame", {
		Name = "Badge",
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.fromOffset(70, -6),
		BackgroundColor3 = UIKit.Colors.Danger,
		Visible = false,
		ZIndex = 5,
		Parent = holder,
	})
	UIKit.Corner(badge, UDim.new(1, 0))
	UIKit.Stroke(badge, Color3.new(1, 1, 1), 2)
	local badgeText = UIKit.Label({ Text = "!", Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, ZIndex = 6, MaxTextSize = 16, Parent = badge })
	badges[id] = { Frame = badge, Text = badgeText }
	return b
end

local function setBadge(id: string, value)
	local b = badges[id]
	if not b then
		return
	end
	if value and value ~= 0 and value ~= false then
		b.Frame.Visible = true
		b.Text.Text = if type(value) == "number" then tostring(value) else "!"
		if not b.Pulsing then
			b.Pulsing = true
			local s = UIKit.New("UIScale", { Parent = b.Frame })
			TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.2 }):Play()
		end
	else
		b.Frame.Visible = false
	end
end

local function update(data)
	if lastCoins and data.Coins > lastCoins then
		bump(coinsLabel)
	end
	if lastGems and data.Gems > lastGems then
		bump(gemsLabel)
	end
	lastCoins, lastGems = data.Coins, data.Gems
	coinsLabel.Text = "💰 " .. Format.Commas(data.Coins)
	gemsLabel.Text = "💎 " .. Format.Commas(data.Gems)
	levelLabel.Text = "⭐ Lv " .. data.Level
	TweenService:Create(xpFill, TweenInfo.new(0.4), { Size = UDim2.fromScale(math.clamp(data.XP / math.max(1, data.XPNeeded), 0, 1), 1) }):Play()
	trophyLabel.Text = "🏆 " .. Format.Commas(data.Trophies) -- რანგის მედალი (🥉) მოხსნილია
	setBadge("Quests", data.Quests and data.Quests.Claimable or 0)
	setBadge("Daily", data.Daily and data.Daily.CanClaim)
	setBadge("Faction", data.Faction and data.Faction.CanChoose)
end

function HUD.Init()
	screen = UIKit.GetScreen("HUD", 5)
	-- 🏷️ ვერსია (ქვედა მარცხენა კუთხე) — ინსტალაციის შესამოწმებლად
	local GameConfigV = require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig)
	local ver = Instance.new("TextLabel")
	ver.Name = "Version"
	ver.BackgroundTransparency = 1
	ver.AnchorPoint = Vector2.new(0, 1)
	ver.Position = UDim2.new(0, 8, 1, -4)
	ver.Size = UDim2.fromOffset(160, 16)
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = 12
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextColor3 = Color3.fromRGB(184, 176, 164)
	ver.TextTransparency = 0.3
	ver.Text = "v" .. GameConfigV.Version
	ver.ZIndex = 50
	ver.Parent = screen

	topBar = UIKit.New("Frame", { Name = "TopBar", BackgroundTransparency = 1, Size = UDim2.new(1, -400, 0, 56), Position = UDim2.new(0.5, 0, 0, 10), AnchorPoint = Vector2.new(0.5, 0), Parent = screen })
	UIKit.List(topBar, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local coinsPill
	coinsPill, coinsLabel = pill("Coins", 190, "Gold", 1)
	plus(coinsPill, function()
		ShopUI.Open("Passes")
	end)
	local gemsPill
	gemsPill, gemsLabel = pill("Gems", 160, "Purple", 2)
	plus(gemsPill, function()
		ShopUI.Open("Passes")
	end)
	local levelPill
	levelPill, levelLabel = pill("Level", 170, "Chess", 3)
	levelLabel.Size = UDim2.new(1, -24, 0, 26)
	levelLabel.Position = UDim2.new(0, 14, 0, 4)
	levelLabel.AnchorPoint = Vector2.zero
	local xpBack = UIKit.New("Frame", { Size = UDim2.new(1, -28, 0, 9), Position = UDim2.new(0, 14, 1, -15), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = levelPill })
	UIKit.Corner(xpBack, UDim.new(1, 0))
	xpFill = UIKit.New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = xpBack })
	UIKit.Corner(xpFill, UDim.new(1, 0))
	UIKit.Gradient(xpFill, "Green", 0)
	local _, t = pill("Trophies", 180, "Checkers", 4)
	trophyLabel = t

	-- 🧭 მენიუ: 3 სვეტი × 4 რიგი (ყველა ღილაკი ჩანს ნებისმიერ ეკრანზე)
	menu = UIKit.New("Frame", { Name = "Menu", BackgroundTransparency = 1, Size = UDim2.fromOffset(292, 372), Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = screen })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(92, 86),
		CellPadding = UDim2.fromOffset(6, 6),
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = menu,
	})
	menuButton("Shop", "🛒", "SHOP", "Gold", 1, function()
		ShopUI.Open()
	end)
	menuButton("Items", "🎒", "ITEMS", "Purple", 2, function()
		InventoryUI.Open()
	end)
	menuButton("Quests", "📜", "QUESTS", "Green", 3, function()
		QuestsUI.Open()
	end)
	menuButton("Daily", "🎁", "DAILY", "Checkers", 4, function()
		DailyRewardUI.Open()
	end)
	menuButton("Codes", "🔑", "CODES", "Chess", 5, function()
		CodesUI.Open()
	end)
	menuButton("Faction", "⚔️", "FACTION", "Danger", 6, function()
		FactionUI.Open()
	end)
	-- 🎯 პროგრესი: Season Pass, მიღწევები, რეიტინგი, პროფილი
	local ProgressUI = require(UI.ProgressUI)
	menuButton("Season", "🎟️", "PASS", "Gold", 10, function()
		ProgressUI.Open("Season")
	end)
	menuButton("Achievements", "🏅", "AWARDS", "Green", 11, function()
		ProgressUI.Open("Achievements")
	end)
	menuButton("Ranked", "🏆", "RANKED", "Checkers", 12, function()
		ProgressUI.Open("Ranked")
	end)
	menuButton("Profile", "👤", "PROFILE", "Chess", 13, function()
		ProgressUI.Open("Profile")
	end)
	menuButton("Settings", "⚙️", "SETTINGS", "Panel", 20, function()
		SettingsUI.Open()
	end)
	-- 🛠️ ადმინ პანელი (მხოლოდ შემქმნელს / ადმინებს ჩანს)
	menuButton("Admin", "🛠️", "ADMIN", "Purple", 99, function()
		require(UI.AdminUI).Open()
	end)
	local adminHolder = menu:FindFirstChild("Admin")
	local function refreshAdmin()
		if adminHolder then
			adminHolder.Visible = player:GetAttribute("IsAdmin") == true
		end
	end
	refreshAdmin()
	player:GetAttributeChangedSignal("IsAdmin"):Connect(refreshAdmin)

	ProfileController.Observe(update)

	PlayMenu.InMatchChanged:Connect(function(inMatch)
		screen.Enabled = not inMatch
		if inMatch then
			UIKit.CloseAllWindows()
		end
	end)

	-- 👑 VIP ჩატის ტეგი (ახალი TextChatService)
	pcall(function()
		TextChatService.OnIncomingMessage = function(message: TextChatMessage)
			local props = Instance.new("TextChatMessageProperties")
			local source = message.TextSource
			if source then
				local p = Players:GetPlayerByUserId(source.UserId)
				if p and p:GetAttribute("Pass_VIP") then
					props.PrefixText = "<font color='#E6E6E6'>[👑 VIP]</font> " .. message.PrefixText
				end
			end
			return props
		end
	end)
end

return HUD
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "InventoryUI", "ModuleScript", [=[
--[[
	InventoryUI — Chess VS Checkers!
	🎒 შენი ნივთები: სკინების / დაფის / ეფექტის / ცეკვის / ტიტულის აღჭურვა,
	⚡ Loadout — რომელი 3 უნარი + 1 Ultimate წაიღო მატჩში (ჭადრაკისა და შაშისთვის).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ShopUI = require(UI.ShopUI)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local InventoryUI = {}

local win
local tabs
local scroll: ScrollingFrame
local loadoutFrame: Frame
local currentTab = "ChessSkins"
local draft = nil -- { Chess = {...}, Checkers = {...} }

local TAB_DEFS = {
	{ Id = "ChessSkins", Text = "👑 Chess Skins" },
	{ Id = "CheckerSkins", Text = "Checker Skins" },
	{ Id = "Boards", Text = "🟫 Boards" },
	{ Id = "BonkEffects", Text = "💥 Bonk FX" },
	{ Id = "Dances", Text = "💃 Dances" },
	{ Id = "Titles", Text = "🏷️ Titles" },
	{ Id = "Emotes", Text = "😀 Emotes" },
}

---------------------------------------------------------------------------
-- ⚡ Loadout რედაქტორი
---------------------------------------------------------------------------
local function ensureDraft()
	local data = ProfileController.Get()
	if not data then
		return
	end
	draft = draft or {
		Chess = table.clone(data.Loadout.Chess),
		Checkers = table.clone(data.Loadout.Checkers),
	}
end

local function toggle(side: string, id: string)
	local def = AbilityConfig.Abilities[id]
	local l = draft[side]
	if def.Ultimate then
		l[4] = id
	else
		local index = table.find({ l[1], l[2], l[3] }, id)
		if index then
			Notifications.Toast("Pick another ability to replace it — you need 3!", "Info", 2)
			return
		end
		-- ძველი ყველაზე პირველი გადის, ახალი ბოლოში
		l[1], l[2], l[3] = l[2], l[3], id
	end
end

local function renderLoadout()
	loadoutFrame:ClearAllChildren()
	ensureDraft()
	if not draft then
		return
	end
	UIKit.List(loadoutFrame, 14, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	for i, side in { "Chess", "Checkers" } do
		local col = UIKit.Panel({
			Name = side,
			Size = UDim2.fromOffset(440, 470),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = { UIKit.Colors[side]:Lerp(Color3.new(0, 0, 0), 0.55), UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.7) },
			StrokeColor = UIKit.Colors[side],
			LayoutOrder = i,
			Parent = loadoutFrame,
		})
		UIKit.Label({ Text = (if side == "Chess" then "👑 CHESS" else "CHECKERS") .. " LOADOUT", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 8), MaxTextSize = 26, Parent = col })
		UIKit.Label({ Text = "Pick 3 abilities + 1 ⭐ Ultimate. Click to equip.", Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 42), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 15, Parent = col })
		local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -130), Position = UDim2.fromOffset(10, 68), Parent = col })
		UIKit.List(list, 6)
		local order = 0
		for _, ult in { false, true } do
			for id, def in AbilityConfig.Abilities do
				if def.Side == side and def.Ultimate == ult then
					order += 1
					local owned = ProfileController.Owns("Abilities", id)
					local equipped = table.find(draft[side], id) ~= nil
					local b = UIKit.Button({
						Name = id,
						Text = string.format("%s %s  ⚡%d%s%s", def.Icon, def.Name, def.Cost, if ult then "  ⭐ULT" else "", if equipped then "  ✅" elseif not owned then "  🔒" else ""),
						Size = UDim2.new(1, 0, 0, 40),
						Gradient = if equipped then (if ult then "Gold" else "Green") else "Panel",
						LayoutOrder = order,
						MaxTextSize = 17,
						OnClick = function()
							if not owned then
								Notifications.Toast("🔒 Unlock it in 🛒 Shop → ⚡ Abilities (or reach level " .. def.Unlock.Level .. ")", "Info", 3)
								return
							end
							toggle(side, id)
							renderLoadout()
						end,
						Parent = list,
					})
					if not owned then
						b.Instance.BackgroundTransparency = 0.4
					end
				end
			end
		end
		UIKit.Button({
			Text = "💾 SAVE",
			Size = UDim2.new(1, -40, 0, 48),
			Position = UDim2.new(0, 20, 1, -58),
			Gradient = "Green",
			MaxTextSize = 22,
			OnClick = function()
				local r = ProfileController.Invoke("SetLoadout", { Side = side, Loadout = draft[side] })
				Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 2.5)
			end,
			Parent = col,
		})
	end
end

---------------------------------------------------------------------------
-- ნივთები
---------------------------------------------------------------------------
local function render()
	if not win or not win.IsOpen() then
		return
	end
	table.clear(ShopUI.Spinners)
	for _, c in scroll:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	scroll.Visible = currentTab ~= "Loadout"
	loadoutFrame.Visible = currentTab == "Loadout"
	if currentTab == "Loadout" then
		renderLoadout()
		return
	end
	local count = 0
	for i, item in ShopCatalog.Items[currentTab] or {} do
		if ProfileController.Owns(currentTab, item.Id) then
			count += 1
			ShopUI.BuildCard(scroll, currentTab, item, "Inventory", i)
		elseif currentTab == "Titles" and item.Unlock then
			count += 1
			ShopUI.BuildCard(scroll, currentTab, item, "Shop", 100 + i)
		end
	end
	if count == 0 then
		UIKit.Label({ Text = "Nothing here yet — visit the 🛒 Shop!", Size = UDim2.fromOffset(500, 40), Font = UIKit.Theme.Fonts.Bold, Parent = scroll })
	end
end

function InventoryUI.Init()
	win = UIKit.Window("Inventory", "🎒 MY ITEMS", Vector2.new(960, 600), "Purple")
	tabs = UIKit.Tabs(win.Content, TAB_DEFS, function(id)
		currentTab = id
		render()
	end, 150)
	scroll = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -62), UDim2.fromOffset(0, 60))
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(176, 232),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = scroll,
	})
	UIKit.Padding(scroll, 6)
	loadoutFrame = UIKit.New("Frame", { Name = "Loadout", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -62), Position = UDim2.fromOffset(0, 60), Visible = false, Parent = win.Content })

	win.OnOpen = function()
		draft = nil
		tabs.Select(currentTab)
	end
	ProfileController.Changed:Connect(function()
		if win.IsOpen() and currentTab ~= "Loadout" then
			render()
		end
	end)
	RunService.RenderStepped:Connect(function()
		if not win.IsOpen() then
			return
		end
		local angle = os.clock() * 0.8
		for _, s in ShopUI.Spinners do
			if s.Model.Parent then
				s.Model:PivotTo(s.Base * CFrame.Angles(0, angle, 0))
			end
		end
	end)
end

function InventoryUI.Open(tab: string?)
	if tab then
		currentTab = tab
	end
	win.Open()
end

return InventoryUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "MatchHUD", "ModuleScript", [=[
--[[
	MatchHUD — Chess VS Checkers!  (ეტაპი 3)
	მატჩის ეკრანი და მატჩის „ტვინი“ კლიენტზე:
	  • იღებს სერვერის მოვლენებს → BoardRenderer (3D ანიმაციები) → InputController (დაწკაპუნება)
	  • VS ეკრანი, მოთამაშეების ბარათები (Army HP, ⚡ ენერგია), ვისი სვლაა, ⏱️ ტაიმერი, რაუნდი, Collapse-ის ათვლა
	  • ⚡ უნარების ბარათები (1–4 ღილაკები), ✋ END TURN (Space), პაიკის გარდაქმნის არჩევანი
	  • ⚠️ „KING IN DANGER!“, მოვლენების ჟურნალი, ემოციები, ❓ წესები, კამერის ბრუნვა (Q / E), 🏳️ დანებება
	  • შედეგი → ResultsUI
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local PieceConfig = require(Shared.Config.PieceConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local RulesEngine = require(Shared.Rules.RulesEngine)
local MoveGenerator = require(Shared.Rules.MoveGenerator)

local Client = script.Parent.Parent
local UI = script.Parent
local Controllers = Client:WaitForChild("Controllers")
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local PlayMenu = require(UI.PlayMenu)
local ResultsUI = require(UI.ResultsUI)
local CameraController = require(Controllers:WaitForChild("CameraController"))
local BoardRenderer = require(Controllers:WaitForChild("BoardRenderer"))
local InputController = require(Controllers:WaitForChild("InputController"))
local SoundController = require(Controllers:WaitForChild("SoundController"))
local SettingsUI = require(UI.SettingsUI)
local ProfileController = require(Controllers:WaitForChild("ProfileController"))
local ShopCatalog = require(Shared.Config.ShopCatalog)

local player = Players.LocalPlayer

local MatchHUD = {}
MatchHUD.Current = nil

local screen: ScreenGui
local root: Frame
local vsFrame: Frame
local cards = {}
local turnLabel: TextLabel
local timerLabel: TextLabel
local timerFill: Frame
local roundLabel: TextLabel
local logFrame: Frame
local abilityBar: Frame
local abilityCards = {}
local endTurnButton
local autoButton, resignButton, stopButton
local emoteRow: Frame
local emotePopup: Frame
local hintButton, undoButton
local confirmFrame: Frame
local promoFrame: Frame
local helpFrame: Frame
local dangerLabel: TextLabel
local hintLabel: TextLabel
local lastTick = 0

local SIDES = { "Chess", "Checkers" }

---------------------------------------------------------------------------
-- მოვლენების ტექსტი (ჟურნალისთვის)
---------------------------------------------------------------------------
local function kindName(kind: string?): string
	local k = kind and PieceConfig.Kinds[kind]
	return k and k.DisplayName or (kind or "piece")
end

local function describe(e): string?
	local t = e.Type
	if t == "Bonk" then
		return "💥 BONK! " .. kindName(e.Kind) .. (if e.Layer then " (tower layer)" else "")
	elseif t == "ShieldCrack" then
		return "🛡️ CRACK! A shield broke"
	elseif t == "Squeeze" then
		return "⚔️ CRUSH! Trapped between two checkers"
	elseif t == "SwarmStrike" then
		return "🐝 SWARM STRIKE! The swarm hit back"
	elseif t == "Bounce" then
		return "🛡️ BLOCKED! The attack bounced off"
	elseif t == "Combo" then
		return if e.Count >= 4 then ("🔥 MEGA COMBO x" .. e.Count .. "!!!") elseif e.Count == 3 then "⚡ COMBO x3!!" else "✨ COMBO x2!"
	elseif t == "Crown" then
		return "👑 KING ME! A new Dame"
	elseif t == "Promote" then
		return "🌟 Pawn promoted to " .. kindName(e.Kind)
	elseif t == "Ability" then
		local def = AbilityConfig.Abilities[e.Id]
		return if def then def.Icon .. " " .. def.Name .. "!" else nil
	elseif t == "Crystal" then
		return "⚡ Energy Crystal +" .. BalanceConfig.CrystalEnergy
	elseif t == "Mystery" then
		return "❓ Mystery Box: " .. tostring(e.Effect)
	elseif t == "CollapseWarning" then
		return "⚠️ The edge collapses in " .. tostring(e.InRounds) .. " rounds!"
	elseif t == "Collapse" then
		return "💥 BOARD COLLAPSE!"
	elseif t == "FloatAway" then
		return "💥 " .. kindName(e.Kind) .. " fell into the void"
	elseif t == "Freeze" then
		return "❄️ Frozen!"
	elseif t == "Stuck" then
		return "🕸️ Trapped!"
	elseif t == "Spawn" then
		return if e.Side == "Checkers" then "♻️ A checker respawned!" else "♟️ Reinforcements!"
	elseif t == "Stack" then
		return "🏰 Tower built!"
	end
	return nil
end

local function addLog(text: string, side: string?)
	local color = if side == "Chess" then UIKit.Colors.Chess elseif side == "Checkers" then UIKit.Colors.Checkers else UIKit.Colors.Gold
	local row = UIKit.Panel({
		Name = "Log",
		Size = UDim2.new(1, 0, 0, 30),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = color,
		StrokeThickness = 2,
		Parent = logFrame,
	})
	row.LayoutOrder = -math.floor(os.clock() * 1000)
	UIKit.Label({
		Text = text,
		Size = UDim2.new(1, -14, 1, -8),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 16,
		Parent = row,
	})
	local rows = {}
	for _, c in logFrame:GetChildren() do
		if c:IsA("Frame") then
			table.insert(rows, c)
		end
	end
	table.sort(rows, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 5, #rows do
		rows[i]:Destroy()
	end
end

local function hint(text: string, kind: string?)
	hintLabel.Text = text
	hintLabel.TextColor3 = if kind == "Error" then Color3.fromRGB(220, 110, 110) else Color3.new(1, 1, 1)
	hintLabel.Visible = true
	local stamp = os.clock()
	hintLabel:SetAttribute("Stamp", stamp)
	task.delay(2.6, function()
		if hintLabel:GetAttribute("Stamp") == stamp then
			hintLabel.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- მოთამაშის ბარათი
---------------------------------------------------------------------------
local function buildCard(side: string)
	local isChess = side == "Chess"
	local card = UIKit.Panel({
		Name = side .. "Card",
		Size = UDim2.fromOffset(320, 78),
		Position = if isChess then UDim2.new(0, 14, 0, 14) else UDim2.new(1, -14, 0, 14),
		AnchorPoint = if isChess then Vector2.new(0, 0) else Vector2.new(1, 0),
		Gradient = { UIKit.Colors[side]:Lerp(Color3.new(0, 0, 0), 0.35), UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.5) },
		StrokeColor = UIKit.Colors[side],
		Parent = root,
	})
	local avatar = UIKit.New("ImageLabel", {
		Name = "Avatar",
		-- ბარათის სიმაღლე 78 → ხატულა 58 და ზუსტად შუაში (ქვემოთ აღარ გადადის)
		Size = UDim2.fromOffset(58, 58),
		Position = if isChess then UDim2.fromOffset(12, 10) else UDim2.new(1, -70, 0, 10),
		BackgroundColor3 = UIKit.Colors.Panel,
		Parent = card,
	})
	UIKit.Corner(avatar, UDim.new(1, 0))
	UIKit.Stroke(avatar, Color3.new(1, 1, 1), 2)
	local emoji = UIKit.Label({ Name = "Emoji", Text = "", Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, Parent = avatar })
	local textX = if isChess then 90 else 12
	local align = if isChess then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
	local name = UIKit.Label({ Name = "Name", Text = "", Size = UDim2.new(1, -104, 0, 24), Position = UDim2.fromOffset(textX, 8), XAlign = align, MaxTextSize = 22, Parent = card })
	UIKit.Label({
		Text = GameConfig.Sides[side].Emoji .. " " .. GameConfig.Sides[side].Name,
		Size = UDim2.new(1, -104, 0, 15),
		Position = UDim2.fromOffset(textX, 32),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		XAlign = align,
		MaxTextSize = 13,
		Parent = card,
	})
	local hpBack = UIKit.New("Frame", { Size = UDim2.new(1, -104, 0, 16), Position = UDim2.fromOffset(textX, 50), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = card })
	UIKit.Corner(hpBack, UDim.new(1, 0))
	local hpFill = UIKit.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = if isChess then Vector2.zero else Vector2.new(1, 0),
		Position = if isChess then UDim2.new() else UDim2.fromScale(1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = hpBack,
	})
	UIKit.Corner(hpFill, UDim.new(1, 0))
	UIKit.Gradient(hpFill, "Green", 0)
	local hpText = UIKit.Label({ Text = "", Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 13, ZIndex = 2, Parent = hpBack })
	local energy = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -104, 0, 14), Position = UDim2.fromOffset(textX, 70), Visible = false, Parent = card })
	UIKit.List(energy, 3, Enum.FillDirection.Horizontal, if isChess then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local pips = {}
	for i = 1, BalanceConfig.MaxEnergy do
		local pip = UIKit.New("Frame", { Size = UDim2.fromOffset(19, 12), BackgroundColor3 = Color3.fromRGB(43, 43, 43), LayoutOrder = if isChess then i else -i, Parent = energy })
		UIKit.Corner(pip, UDim.new(0, 4))
		pips[i] = pip
	end
	local bubble = UIKit.Label({
		Text = "",
		Size = UDim2.fromOffset(64, 64),
		Position = if isChess then UDim2.new(1, 8, 0.5, 0) else UDim2.new(0, -8, 0.5, 0),
		AnchorPoint = if isChess then Vector2.new(0, 0.5) else Vector2.new(1, 0.5),
		Stroke = false,
		Parent = card,
	})
	bubble.Visible = false
	-- ⏱️ საათი (დარჩენილი დრო მთელ მატჩზე)
	local clock = UIKit.Label({
		Name = "Clock",
		Visible = false, -- დრო ჩანს მხოლოდ ზედა ცენტრალურ პანელზე (ბარათზე სახელს ფარავდა)
		Text = "",
		Size = UDim2.fromOffset(84, 26),
		Position = if isChess then UDim2.new(1, -10, 0, 8) else UDim2.new(0, 10, 0, 8),
		AnchorPoint = if isChess then Vector2.new(1, 0) else Vector2.new(0, 0),
		Font = UIKit.Theme.Fonts.Black,
		XAlign = if isChess then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
		MaxTextSize = 22,
		Parent = card,
	})
	clock.Visible = false -- დრო მხოლოდ ზედა ცენტრალურ პანელზე
	cards[side] = { Frame = card, Avatar = avatar, Emoji = emoji, Name = name, HPFill = hpFill, HPText = hpText, Pips = pips, Bubble = bubble, LastHP = nil, Clock = clock }
end

local function setCard(side: string, info)
	local c = cards[side]
	if info.IsBot then
		c.Avatar.Image = ""
		c.Emoji.Text = info.Emoji or "🤖"
		c.Name.Text = info.Name
	else
		-- სურათი თუ ვერ ჩაიტვირთა (მაგ. Studio-ს სატესტო მოთამაშე) → სახელის პირველი ასო
		c.Emoji.Text = string.upper(string.sub(info.Name or "?", 1, 1))
		c.Avatar.Image = ""
		c.Name.Text = info.Name .. (if info.UserId == player.UserId then " (You)" else "")
		task.spawn(function()
			local img = UIKit.Headshot(info.UserId)
			c.Avatar.Image = img
			if img ~= "" then
				c.Emoji.Text = ""
			end
		end)
	end
	c.LastHP = nil
	c.StartHP = nil
end

local function updateCards(state)
	for _, side in SIDES do
		local c = cards[side]
		local hp = state.ArmyHP[side]
		c.StartHP = c.StartHP or math.max(hp, 1)
		if BalanceConfig.BreakthroughEnabled then
			-- 🎯 მიზნის პროგრესი: ჭადრაკი — აყვანილი შაშები, შაში — გარღვევები
			local esc = state.Breakthroughs or 0
			local startCheckers = (state.StartHP and state.StartHP.Checkers) or 24
			local progress, goal, label
			if side == "Chess" then
				progress = math.max(0, startCheckers - (state.ArmyHP.Checkers or 0) - esc)
				goal = if (BalanceConfig.ChessCaptureGoal or 0) > 0 then BalanceConfig.ChessCaptureGoal else startCheckers
				label = "captured"
			else
				progress = esc
				goal = BalanceConfig.BreakthroughGoal
				label = "broke through"
			end
			TweenService:Create(c.HPFill, TweenInfo.new(0.3), { Size = UDim2.fromScale(math.clamp(progress / math.max(1, goal), 0, 1), 1) }):Play()
			c.HPText.Text = string.format("%d / %d %s", progress, goal, label)
			hp = -progress -- „დარტყმის“ ანიმაცია, როცა მოწინააღმდეგე მიზანს უახლოვდება
		else
			TweenService:Create(c.HPFill, TweenInfo.new(0.3), { Size = UDim2.fromScale(math.clamp(hp / c.StartHP, 0, 1), 1) }):Play()
			c.HPText.Text = hp .. (if hp == 1 then " piece left" else " pieces left")
		end
		if c.LastHP and hp < c.LastHP then
			local f = c.Frame
			local base = f.Position
			task.spawn(function()
				for i = 1, 6 do
					f.Position = base + UDim2.fromOffset(if i % 2 == 0 then 6 else -6, 0)
					task.wait(0.03)
				end
				f.Position = base
			end)
		end
		c.LastHP = hp
		for i, pip in c.Pips do
			pip.BackgroundColor3 = if i <= state.Energy[side] then UIKit.Colors.Energy else Color3.fromRGB(43, 43, 43)
		end
		local stroke = c.Frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Thickness = if state.Turn == side then 5 else 2
			stroke.Color = if state.Turn == side then Color3.new(1, 1, 1) else UIKit.Colors[side]
		end
	end
end

---------------------------------------------------------------------------
-- ⚡ უნარების ბარათები
---------------------------------------------------------------------------
local function buildAbilityBar(loadout, side: string)
	for _, c in abilityBar:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	table.clear(abilityCards)
	for i, id in loadout do
		local def = AbilityConfig.Abilities[id]
		local color = if def.Ultimate then UIKit.Colors.Gold else UIKit.Colors[side]
		local card = UIKit.New("TextButton", {
			Name = id,
			Size = UDim2.fromOffset(230, 56),
			BackgroundColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			Parent = abilityBar,
		})
		UIKit.Corner(card)
		local grad = UIKit.Gradient(card, side)
		local stroke = UIKit.Stroke(card, UIKit.Colors.Outline, 3)
		local scale = UIKit.New("UIScale", { Parent = card })
		-- ⭐ კომპაქტური ღილაკი: [ხატულა] სახელი / „ONCE PER MATCH · key 1“
		UIKit.Label({ Text = def.Icon, Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(6, 6), Stroke = false, Parent = card })
		UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -62, 0, 26), Position = UDim2.fromOffset(54, 5), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = card })
		local sub = UIKit.Label({ Text = "ONCE PER MATCH  ·  key " .. i, Size = UDim2.new(1, -62, 0, 16), Position = UDim2.fromOffset(54, 33), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 12, ZIndex = 6, Parent = card })
		local cost = UIKit.Label({ Text = "", Size = UDim2.fromOffset(1, 1), Parent = card })
		local uses = UIKit.Label({ Text = "", Size = UDim2.fromOffset(1, 1), Parent = card })
		cost.Visible = false
		uses.Visible = false
		local dim = UIKit.New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 5, Visible = false, Parent = card })
		UIKit.Corner(dim)

		card.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.07 }):Play()
			hint(def.Icon .. " " .. def.Name .. ": " .. def.Description, "Info")
		end)
		card.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		card.Activated:Connect(function()
			UIKit.PlaySound("UIClick")
			InputController.StartAbility(id)
		end)
		abilityCards[id] = { Card = card, Stroke = stroke, Dim = dim, Uses = uses, Cost = cost, Def = def, Grad = grad, Color = color, Sub = sub, Key = i }
	end
end

local function updateAbilities()
	local cur = MatchHUD.Current
	local state = InputController.GetLocalState()
	if not cur or not state or cur.YourSide == "Spectator" then
		return
	end
	local side = cur.YourSide
	local mode, activeId = InputController.GetMode()
	local myTurn = InputController.IsMyTurn()
	for id, c in abilityCards do
		local ok = myTurn and RulesEngine.CanUseAbility(state, side, id)
		-- ⭐ გამოყენების შემდეგ: სამუდამოდ ჩაქრალი + „USED“
		local used = (state.Stats[side].Abilities or 0) >= 1
		c.Dim.Visible = not ok or used
		c.Dim.BackgroundTransparency = if used then 0.3 else 0.45
		if c.Sub then
			c.Sub.Text = if used then "✔ USED" else ("ONCE PER MATCH  ·  key " .. (c.Key or 1))
		end
		local def = c.Def
		if def.Ultimate then
			c.Uses.Text = string.format("%d/%d", BalanceConfig.UltimateMaxUses - (state.UltUses[side] or 0), BalanceConfig.UltimateMaxUses)
		elseif def.MaxUses then
			c.Uses.Text = string.format("%d/%d", def.MaxUses - (state.AbilityUses[side][id] or 0), def.MaxUses)
		else
			c.Uses.Text = ""
		end
		c.Cost.TextColor3 = if state.Energy[side] >= def.Cost then UIKit.Colors.Energy else Color3.fromRGB(220, 110, 110)
		local isActive = activeId == id and mode ~= "Idle" and mode ~= "Piece"
		c.Stroke.Color = if isActive then Color3.new(1, 1, 1) elseif ok then UIKit.Colors.Gold else UIKit.Colors.Outline
		c.Stroke.Thickness = if isActive then 5 elseif ok then 3 else 2
	end
end

---------------------------------------------------------------------------
-- სვლის მდგომარეობის განახლება
---------------------------------------------------------------------------
local function updateTurn(state)
	local cur = MatchHUD.Current
	if not cur then
		return
	end
	local side = cur.YourSide
	local myTurn = state.Turn == side and not state.Winner
	if side == "Spectator" then
		turnLabel.Text = GameConfig.Sides[state.Turn].Emoji .. " " .. GameConfig.Sides[state.Turn].Short .. "'s turn"
	elseif myTurn then
		if state.Phase == "Chain" then
			turnLabel.Text = if state.Chain and state.Chain.Kind == "Storm" then "🌪️ Move the Queen again!" else "🔥 Keep the combo going!"
		elseif state.Phase == "Extra" then
			turnLabel.Text = "➕ Extra move!"
		else
			turnLabel.Text = "🟢 YOUR TURN!"
		end
	else
		turnLabel.Text = "⏳ Opponent's turn…"
	end

	local collapseText = ""
	if state.CollapseEnabled then
		local nextRound = if state.CollapseLevel == 0 then state.Collapse1Round elseif state.CollapseLevel == 1 then state.Collapse2Round else nil
		if nextRound and nextRound - state.Round <= 4 then
			collapseText = string.format("   💥 Collapse in %d!", nextRound - state.Round)
		end
	end
	roundLabel.Text = if BalanceConfig.FinalRound < 1000 then (string.format("Round %d / %d", state.Round, state.FinalRound or BalanceConfig.FinalRound) .. collapseText) else ""
	roundLabel.TextColor3 = if collapseText ~= "" then Color3.fromRGB(220, 110, 110) else UIKit.Colors.TextDim

	endTurnButton.Instance.Visible = myTurn and (state.Phase == "Chain" or state.Phase == "Extra")
	endTurnButton:SetText(if state.Phase == "Chain" and state.Chain and state.Chain.Kind == "Hop" then "✋ END COMBO" else "✋ END TURN")

	-- ⚠️ მეფე საფრთხეშია
	local danger = false
	local local_ = InputController.GetLocalState()
	if local_ and side == "Chess" and SettingsUI.Current.Assist then
		local king = RulesEngine.BoardState.FindKing(local_)
		if king and MoveGenerator.CheckerThreatsOn(local_, king) > 0 then
			danger = true
			BoardRenderer.SetLayer("Danger", { { Idx = RulesEngine.BoardState.Idx(king.X, king.Y), Kind = "Danger" } })
		end
	end
	if not danger then
		BoardRenderer.SetLayer("Danger", nil)
	end
	dangerLabel.Visible = danger

	autoButton.Instance.Visible = GameConfig.DebugAutoMove and side ~= "Spectator"
	autoButton:SetEnabled(myTurn)
	updateAbilities()
end

---------------------------------------------------------------------------
-- VS ეკრანი
---------------------------------------------------------------------------
local vsHide: (() -> ())? = nil
local waitLabel: TextLabel

local function playVS(data)
	vsFrame:ClearAllChildren()
	vsFrame.Visible = true
	vsFrame.BackgroundTransparency = 0.35
	for i, side in SIDES do
		local info = data.Players[side]
		local left = i == 1
		local half = UIKit.New("Frame", {
			Name = side,
			Size = UDim2.fromScale(0.5, 1),
			Position = if left then UDim2.fromScale(-0.5, 0) else UDim2.fromScale(1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = vsFrame,
		})
		UIKit.Gradient(half, { UIKit.Colors[side], UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.4) }, if left then 0 else 180)
		local img = UIKit.New("ImageLabel", {
			Size = UDim2.fromOffset(180, 180),
			Position = UDim2.fromScale(0.5, 0.3),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = UIKit.Colors.Panel,
			Parent = half,
		})
		UIKit.Corner(img, UDim.new(1, 0))
		UIKit.Stroke(img, Color3.new(1, 1, 1), 5)
		if info.IsBot then
			UIKit.Label({ Text = info.Emoji, Size = UDim2.fromScale(0.75, 0.75), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, Parent = img })
		else
			local initial = UIKit.Label({ Text = string.upper(string.sub(info.Name or "?", 1, 1)), Size = UDim2.fromScale(0.7, 0.7), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = img })
			task.spawn(function()
				img.Image = UIKit.Headshot(info.UserId)
				if img.Image ~= "" then
					initial.Visible = false
				end
			end)
		end
		UIKit.Label({ Text = info.Name, Size = UDim2.new(0.8, 0, 0, 50), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), StrokeThickness = 3, Parent = half })
		UIKit.Label({
			Text = GameConfig.Sides[side].Emoji .. " " .. string.upper(GameConfig.Sides[side].Name),
			Size = UDim2.new(0.7, 0, 0, 30),
			Position = UDim2.fromScale(0.5, 0.57),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			Parent = half,
		})
		TweenService:Create(half, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromScale(if left then 0 else 0.5, 0) }):Play()
	end
	-- 📜 მთავარი წესები მატჩის დაწყებამდე (მარტივი ინგლისურით)
	local you = data.YourSide
	-- ⭐ შენი შემთხვევითი სპეციალური ტაქტიკა
	local specialLine = ""
	local myLoadout = data.State and data.State.Loadouts and data.State.Loadouts[you]
	local special = myLoadout and AbilityConfig.Abilities[myLoadout[1]]
	if special then
		specialLine = "<b>" .. special.Icon .. " Your special (once): " .. special.Name .. "</b> — " .. special.Description
	end
	local minutes = math.max(1, math.floor((data.TurnTime or 300) / 60 + 0.5))
	local rules = UIKit.Panel({
		Name = "Rules",
		Size = UDim2.fromOffset(660, 300),
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeColor = UIKit.Colors.Gold,
		ZIndex = 6,
		Parent = vsFrame,
	})
	UIKit.Label({
		Text = if you == "Chess" then "YOU PLAY WHITE (CHESS)" elseif you == "Checkers" then "YOU PLAY BLACK (CHECKERS)" else "HOW TO WIN",
		Size = UDim2.new(1, -30, 0, 34),
		Position = UDim2.fromOffset(15, 10),
		Gradient = "Gold",
		MaxTextSize = 28,
		ZIndex = 7,
		Parent = rules,
	})
	UIKit.Label({
		Text = table.concat({
			"<b>Chess goal:</b> capture <b>ALL</b> the checkers.",
			"<b>Checkers goal:</b> get <b>one disc</b> to the last row — or capture the <b>KING</b>.",
			"Checkers move <b>2 discs</b> per turn and capture by <b>jumping</b>.",
			"<b>⏱️ Chess " .. minutes .. " min · Checkers " .. (minutes + 1) .. " min, +3 sec every move</b> — run out of time and you lose!",
			specialLine,
		}, "\n"),
		Rich = true,
		Size = UDim2.new(1, -40, 0, 172),
		Position = UDim2.fromOffset(20, 48),
		Font = UIKit.Theme.Fonts.Body,
		YAlign = Enum.TextYAlignment.Top,
		MaxTextSize = 21,
		ZIndex = 7,
		Parent = rules,
	})

	local vs = UIKit.Label({ Text = "VS", Size = UDim2.fromOffset(220, 160), Position = UDim2.fromScale(0.5, 0.4), AnchorPoint = Vector2.new(0.5, 0.5), Gradient = "Gold", StrokeThickness = 6, ZIndex = 5, Parent = vsFrame })
	task.delay(0.35, function()
		UIKit.Show(vs, 2.5)
		UIKit.PlaySound("MatchFound")
	end)
	-- ✅ READY / ↩️ LOBBY (მატჩი იწყება, როცა ორივე მზადაა)
	local readyBtn
	readyBtn = UIKit.Button({
		Name = "Ready",
		Text = "✅ READY",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, -8, 1, -14),
		AnchorPoint = Vector2.new(1, 1),
		Gradient = "Chess",
		MaxTextSize = 24,
		ZIndex = 7,
		Visible = you == "Chess" or you == "Checkers",
		OnClick = function()
			UIKit.Remote("MatchAction"):FireServer({ Type = "Ready" })
			readyBtn.Instance.Visible = false
			waitLabel.Visible = true
		end,
		Parent = rules,
	})
	UIKit.Button({
		Name = "Back",
		Text = "↩️ BACK TO LOBBY",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, 8, 1, -14),
		AnchorPoint = Vector2.new(0, 1),
		Gradient = "Panel",
		MaxTextSize = 20,
		ZIndex = 7,
		OnClick = function()
			UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
		end,
		Parent = rules,
	})
	waitLabel = UIKit.Label({
		Text = "⏳ Waiting for opponent…",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, -8, 1, -14),
		AnchorPoint = Vector2.new(1, 1),
		MaxTextSize = 20,
		ZIndex = 7,
		Parent = rules,
	})
	waitLabel.Visible = false
	vsHide = function()
		vsHide = nil
		for _, c in vsFrame:GetChildren() do
			if c:IsA("Frame") and c.Name ~= "Rules" then
				TweenService:Create(c, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(if c.Name == "Chess" then -0.5 else 1, 0) }):Play()
			end
		end
		UIKit.Hide(vs)
		rules.Visible = false
		TweenService:Create(vsFrame, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		task.delay(0.4, function()
			vsFrame.Visible = false
		end)
	end
end

---------------------------------------------------------------------------
-- სერვერის მოვლენები
---------------------------------------------------------------------------
local function setPlayerList(on: boolean)
	pcall(function()
		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, on)
	end)
end

local function finish()
	setPlayerList(true)
	MatchHUD.Current = nil
	root.Visible = false
	confirmFrame.Visible = false
	promoFrame.Visible = false
	helpFrame.Visible = false
	ResultsUI.Hide()
	BoardRenderer.Stop()
	InputController.End()
	CameraController.Reset()
	SoundController.SetMusicDucked(false)
	PlayMenu.SetInMatch(false)
end

local function leaveToLobby()
	local cur = MatchHUD.Current
	if cur and cur.YourSide == "Spectator" then
		UIKit.Remote("Spectate"):FireServer({ Stop = true })
	else
		UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
	end
	finish()
end

local function onStarted(data)
	if MatchHUD.Current then
		BoardRenderer.Stop()
		InputController.End()
		ResultsUI.Hide()
	end
	MatchHUD.Current = {
		MatchId = data.MatchId,
		YourSide = data.YourSide,
		Players = data.Players,
		Deadline = data.Deadline,
		Mode = data.Mode,
		BotLevel = data.BotLevel,
		BoardCFrame = data.BoardCFrame,
	}
	PlayMenu.SetInMatch(true)
	SoundController.SetMusicDucked(true)
	for _, c in logFrame:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for _, side in SIDES do
		setCard(side, data.Players[side])
	end
	local spectator = data.YourSide == "Spectator"
	abilityBar.Visible = not spectator
	if not spectator then
		buildAbilityBar(data.State.Loadouts[data.YourSide], data.YourSide)
	end
	resignButton.Instance.Visible = not spectator
	stopButton.Instance.Visible = spectator
	emoteRow.Visible = not spectator
	turnLabel.Text = "Get ready…"
	root.Visible = true

	setPlayerList(false) -- Roblox-ის მოთამაშეების სია (ზედა მარჯვენა) მატჩში არ ფარავს ბარათს
	InputController.Begin(data.YourSide)
	BoardRenderer.Start(data)
	MatchHUD.RefreshBoosters()

	local viewSide = if spectator then "Chess" else data.YourSide
	if (data.IntroSeconds or 0) > 0 then
		playVS(data)
		CameraController.PlayIntro(data.BoardCFrame, viewSide, data.IntroSeconds)
	else
		CameraController.SetBoardView(data.BoardCFrame, viewSide)
	end
	if not spectator then
		addLog("You play " .. GameConfig.Sides[data.YourSide].Emoji .. " " .. GameConfig.Sides[data.YourSide].Name .. "!", data.YourSide)
	end
end

local function onState(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId then
		return
	end
	if vsHide then
		vsHide() -- მატჩი დაიწყო → წესების ეკრანი იხურება
	end
	cur.Deadline = payload.Deadline
	cur.TurnTime = payload.TurnTime
	cur.Clock = payload.Clock
	cur.ClockSide = payload.ClockSide
	cur.ClockServerTime = payload.ServerTime
	BoardRenderer.EnqueueState(payload.MatchId, payload.State)
end

local function onEvent(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId then
		return
	end
	BoardRenderer.Enqueue(payload)
end

local function onEnded(data)
	local cur = MatchHUD.Current
	if not cur then
		return
	end
	if data.YourResult == "Stopped" or data.YourResult == "Cancelled" then
		if vsHide then
			vsHide()
		end
		vsFrame.Visible = false
		finish()
		return
	end
	if data.MatchId ~= cur.MatchId then
		return
	end
	cur.Ended = true
	MatchHUD.RefreshBoosters()
	emotePopup.Visible = false
	endTurnButton.Instance.Visible = false
	autoButton.Instance.Visible = false
	resignButton.Instance.Visible = false
	abilityBar.Visible = false
	dangerLabel.Visible = false
	local id = cur.MatchId
	task.spawn(function()
		local t0 = os.clock()
		while BoardRenderer.IsBusy() and os.clock() - t0 < 4 do
			task.wait(0.1)
		end
		task.wait(1.2)
		if not MatchHUD.Current or MatchHUD.Current.MatchId ~= id then
			return
		end
		local options = { OnLobby = leaveToLobby }
		if cur.Mode == "Bot" and cur.BotLevel then
			options.OnPlayAgain = function()
				UIKit.Remote("BotMatchRequest"):FireServer({ Level = cur.BotLevel, Side = cur.YourSide, FromQueue = false })
			end
			options.PlayAgainText = "🔁 REMATCH"
		elseif cur.Mode == "Quick" then
			options.OnPlayAgain = function()
				UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
				finish()
				UIKit.Remote("QueueRequest"):FireServer({ Action = "Join", Side = "Any" })
			end
			options.PlayAgainText = "⚡ FIND NEW MATCH"
		end
		ResultsUI.Show(data, options)
	end)
	task.delay((data.ResultsSeconds or 8) + 2.5, function()
		if MatchHUD.Current and MatchHUD.Current.MatchId == id then
			finish()
		end
	end)
end

local function onEmote(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId or not payload.Side then
		return
	end
	local c = cards[payload.Side]
	if not c then
		return
	end
	c.Bubble.Text = ShopCatalog.EmoteEmoji(payload.Emote)
	c.Bubble.Visible = true
	UIKit.Show(c.Bubble, 0.3)
	task.delay(2, function()
		c.Bubble.Visible = false
	end)
end

local function onEventPlayed(e, payload)
	local text = describe(e)
	if text then
		addLog(text, if e.Type == "Ability" then e.Side else payload.Side)
	end
	if e.Type == "Combo" and e.Count >= 3 then
		Notifications.Banner(if e.Count >= 4 then "MEGA COMBO!!!" else "COMBO x3!!", "Checkers", 1.2)
	elseif e.Type == "Collapse" then
		Notifications.Banner("BOARD COLLAPSE!", "Danger", 1.6)
	elseif e.Type == "Ability" and AbilityConfig.Abilities[e.Id] and AbilityConfig.Abilities[e.Id].Ultimate then
		local def = AbilityConfig.Abilities[e.Id]
		Notifications.Banner(def.Icon .. " " .. string.upper(def.Name), e.Side, 1.4)
	elseif e.Type == "TurnStart" then
		local cur = MatchHUD.Current
		if cur and e.Side == cur.YourSide then
			SoundController.Jingle("YourTurn")
			Notifications.Banner("YOUR TURN!", cur.YourSide, 1)
		end
	end
end

---------------------------------------------------------------------------
-- აწყობა
---------------------------------------------------------------------------
local function buildPromotion()
	promoFrame = UIKit.Panel({ Name = "Promotion", Size = UDim2.fromOffset(560, 230), StrokeColor = UIKit.Colors.Gold, Visible = false, ZIndex = 60, Parent = screen })
	UIKit.Label({ Text = "🌟 Promote your Pawn!", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 14), Gradient = "Gold", ZIndex = 61, Parent = promoFrame })
	local row = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -30, 0, 120), Position = UDim2.fromOffset(15, 80), ZIndex = 61, Parent = promoFrame })
	UIKit.List(row, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local icons = { Queen = "👑", Rook = "🏰", Bishop = "⛪", Knight = "🐴" } -- ♕♖♗♘ Roblox-ის შრიფტში არ ჩანს
	for i, kind in BalanceConfig.PromotionChoices do
		UIKit.Button({
			Name = kind,
			Text = icons[kind] .. "\n" .. kind,
			Size = UDim2.fromOffset(118, 110),
			Gradient = if kind == "Queen" then "Gold" else "Chess",
			LayoutOrder = i,
			ZIndex = 62,
			MaxTextSize = 28,
			OnClick = function()
				promoFrame.Visible = false
				local cb = promoFrame:GetAttribute("Waiting") and MatchHUD._promoCallback
				MatchHUD._promoCallback = nil
				promoFrame:SetAttribute("Waiting", false)
				if cb then
					cb(kind)
				end
			end,
			Parent = row,
		})
	end
	InputController.OnPromotion = function(callback)
		MatchHUD._promoCallback = callback
		promoFrame:SetAttribute("Waiting", true)
		UIKit.Show(promoFrame)
	end
end

local function buildHelp()
	helpFrame = UIKit.Panel({ Name = "Help", Size = UDim2.fromOffset(700, 500), StrokeColor = UIKit.Colors.Gold, Visible = false, ZIndex = 70, Parent = screen })
	UIKit.Label({ Text = "❓ HOW TO PLAY", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 12), Gradient = "Gold", ZIndex = 71, Parent = helpFrame })
	UIKit.CloseButton(helpFrame, function()
		UIKit.Hide(helpFrame)
	end)
	local text = table.concat({
		"<b>🖱️ Click your piece</b> → dark dot = move  ·  red frame = capture",
		"",
		"<b>WHITE (Chess)</b> — 16 pieces, normal chess moves (castling too). Win by capturing <b>ALL</b> the checkers.",
		"<b>BLACK (Checkers)</b> — 24 discs. Win by getting <b>one disc to the last row</b> — or by capturing the <b>King</b>.",
		"",
		"<b>Checkers</b> step diagonally (forward or back) and capture by <b>jumping</b>. Keep jumping for a combo!",
		"<b>Two moves:</b> Checkers move 2 discs every turn.",
		"",
		"<b>⭐ Special (once per match):</b> you get 1 random special out of 5. Press it (or key 1) to use it.",
		"<b>⏱️ Chess 3 min · Checkers 4 min</b>, +3 sec every move — if your time runs out, you lose.",
	}, "\n")
	UIKit.Label({
		Text = text,
		Rich = true,
		Size = UDim2.new(1, -40, 1, -90),
		Position = UDim2.fromOffset(20, 72),
		Font = UIKit.Theme.Fonts.Body,
		XAlign = Enum.TextXAlignment.Left,
		YAlign = Enum.TextYAlignment.Top,
		MaxTextSize = 19,
		ZIndex = 71,
		Parent = helpFrame,
	})
end

function MatchHUD.RefreshEmotes()
	local grid = emotePopup and emotePopup:FindFirstChild("Grid")
	if not grid then
		return
	end
	for _, c in grid:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	for i, item in ShopCatalog.Items.Emotes do
		if ProfileController.Owns("Emotes", item.Id) then
			UIKit.Button({ Name = item.Id, Text = item.Emoji, Size = UDim2.fromOffset(72, 56), Gradient = "Panel", LayoutOrder = i, ZIndex = 22, MaxTextSize = 30, OnClick = function()
				UIKit.Remote("PlayEmote"):FireServer(item.Id)
				UIKit.Hide(emotePopup)
			end, Parent = grid })
		end
	end
end

function MatchHUD.RefreshBoosters()
	local cur = MatchHUD.Current
	local data = ProfileController.Get()
	local show = cur ~= nil and not cur.Ended and cur.Mode == "Bot" and cur.YourSide ~= "Spectator"
	hintButton.Instance.Visible = show
	undoButton.Instance.Visible = show
	if data then
		hintButton:SetText("💡 HINT x" .. (data.Boosters.Hint or 0))
		undoButton:SetText("↩️ UNDO x" .. (data.Boosters.Undo or 0))
	end
end

function MatchHUD.Init()
	screen = UIKit.GetScreen("MatchHUD", 20)
	root = UIKit.New("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = screen })

	buildCard("Chess")
	buildCard("Checkers")

	local center = UIKit.Panel({ Name = "TurnPanel", Size = UDim2.fromOffset(260, 86), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0), StrokeColor = UIKit.Colors.Gold, Parent = root })
	turnLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 6), MaxTextSize = 22, Parent = center })
	timerLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 36), MaxTextSize = 18, Parent = center })
	local timerBack = UIKit.New("Frame", { Size = UDim2.new(1, -30, 0, 6), Position = UDim2.fromOffset(15, 58), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = center })
	UIKit.Corner(timerBack, UDim.new(1, 0))
	timerFill = UIKit.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = timerBack })
	UIKit.Corner(timerFill, UDim.new(1, 0))
	UIKit.Gradient(timerFill, "Gold", 0)
	roundLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 68), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 14, Parent = center })

	dangerLabel = UIKit.Label({ Text = "⚠️ KING IN DANGER", Size = UDim2.fromOffset(260, 26), Position = UDim2.new(0.5, 0, 0, 104), AnchorPoint = Vector2.new(0.5, 0), Gradient = "Danger", StrokeThickness = 3, Parent = root })
	dangerLabel.Visible = false

	logFrame = UIKit.New("Frame", { Name = "Log", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 150), Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Parent = root })
	UIKit.List(logFrame, 5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom)

	abilityBar = UIKit.New("Frame", { Name = "Abilities", BackgroundTransparency = 1, Size = UDim2.fromOffset(520, 60), Position = UDim2.new(0.5, 0, 1, -12), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
	UIKit.List(abilityBar, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom)

	hintLabel = UIKit.Label({ Text = "", Size = UDim2.fromOffset(600, 24), Position = UDim2.new(0.5, 0, 1, -132), AnchorPoint = Vector2.new(0.5, 1), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 20, Parent = root })
	hintLabel.Visible = false

	endTurnButton = UIKit.Button({
		Name = "EndTurn",
		Text = "✋ END TURN",
		Size = UDim2.fromOffset(200, 44),
		Position = UDim2.new(0.5, 0, 1, -80),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Danger",
		Visible = false,
		MaxTextSize = 26,
		OnClick = function()
			InputController.EndTurn()
		end,
		Parent = root,
	})

	local buttons = UIKit.New("Frame", { Name = "Buttons", BackgroundTransparency = 1, Size = UDim2.fromOffset(210, 300), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), Parent = root })
	UIKit.List(buttons, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	UIKit.Button({ Name = "Help", Text = "❓ RULES", Size = UDim2.fromOffset(140, 38), Gradient = "Panel", LayoutOrder = 2, MaxTextSize = 17, OnClick = function()
		UIKit.Show(helpFrame)
	end, Parent = buttons })
	autoButton = UIKit.Button({ Name = "Auto", Text = "🤖 AUTO MOVE", Size = UDim2.fromOffset(200, 44), Gradient = "Green", LayoutOrder = 3, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Auto" })
	end, Parent = buttons })
	resignButton = UIKit.Button({ Name = "Resign", Text = "🏳️ RESIGN", Size = UDim2.fromOffset(140, 38), Gradient = "Panel", LayoutOrder = 4, MaxTextSize = 17, OnClick = function()
		UIKit.Show(confirmFrame)
	end, Parent = buttons })
	stopButton = UIKit.Button({ Name = "StopWatching", Text = "👀 STOP WATCHING", Size = UDim2.fromOffset(200, 44), Gradient = "Purple", LayoutOrder = 5, Visible = false, MaxTextSize = 18, OnClick = function()
		UIKit.Remote("Spectate"):FireServer({ Stop = true })
	end, Parent = buttons })

	emoteRow = UIKit.New("Frame", { Name = "Emotes", BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 50), Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Parent = root })
	UIKit.List(emoteRow, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	UIKit.Button({ Name = "Emotes", Text = "😀", Size = UDim2.fromOffset(52, 44), Gradient = "Panel", LayoutOrder = 1, MaxTextSize = 24, OnClick = function()
		if emotePopup.Visible then
			UIKit.Hide(emotePopup)
		else
			MatchHUD.RefreshEmotes()
			UIKit.Show(emotePopup)
		end
	end, Parent = emoteRow })
	emotePopup = UIKit.Panel({ Name = "EmotePopup", Size = UDim2.fromOffset(330, 200), Position = UDim2.new(0, 14, 1, -70), AnchorPoint = Vector2.new(0, 1), StrokeColor = UIKit.Colors.Purple, Visible = false, ZIndex = 20, Parent = root })
	local emoteGrid = UIKit.New("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), ZIndex = 21, Parent = emotePopup })
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(72, 56), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = emoteGrid })

	hintButton = UIKit.Button({ Name = "Hint", Text = "💡 HINT", Size = UDim2.fromOffset(200, 44), Gradient = "Gold", LayoutOrder = 0, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Hint" })
	end, Parent = buttons })
	undoButton = UIKit.Button({ Name = "Undo", Text = "↩️ UNDO", Size = UDim2.fromOffset(200, 44), Gradient = "Chess", LayoutOrder = 0, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Undo" })
	end, Parent = buttons })
	ProfileController.Changed:Connect(function()
		MatchHUD.RefreshBoosters()
	end)

	vsFrame = UIKit.New("Frame", { Name = "VS", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, ZIndex = 30, Parent = screen })

	confirmFrame = UIKit.Panel({ Name = "ConfirmResign", Size = UDim2.fromOffset(440, 200), StrokeColor = UIKit.Colors.Danger, Visible = false, ZIndex = 50, Parent = screen })
	UIKit.Label({ Text = "Resign this match?", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 20), ZIndex = 51, Parent = confirmFrame })
	UIKit.Button({ Text = "YES, RESIGN", Size = UDim2.fromOffset(190, 56), Position = UDim2.new(0.5, -8, 1, -24), AnchorPoint = Vector2.new(1, 1), Gradient = "Danger", ZIndex = 51, OnClick = function()
		confirmFrame.Visible = false
		UIKit.Remote("MatchAction"):FireServer({ Type = "Resign" })
	end, Parent = confirmFrame })
	UIKit.Button({ Text = "KEEP PLAYING", Size = UDim2.fromOffset(190, 56), Position = UDim2.new(0.5, 8, 1, -24), AnchorPoint = Vector2.new(0, 1), Gradient = "Green", ZIndex = 51, OnClick = function()
		UIKit.Hide(confirmFrame)
	end, Parent = confirmFrame })

	buildPromotion()
	buildHelp()

	UIKit.Remote("MatchStarted").OnClientEvent:Connect(onStarted)
	UIKit.Remote("MatchState").OnClientEvent:Connect(onState)
	UIKit.Remote("MatchEvent").OnClientEvent:Connect(onEvent)
	UIKit.Remote("MatchEnded").OnClientEvent:Connect(onEnded)
	UIKit.Remote("PlayEmote").OnClientEvent:Connect(onEmote)

	BoardRenderer.StateApplied:Connect(function(state)
		if MatchHUD.Current then
			updateCards(state)
			-- InputController.Refresh უკვე გაეშვა (იმავე სიგნალით) — ვაახლებთ ტექსტს / ღილაკებს
			task.defer(updateTurn, state)
		end
	end)
	BoardRenderer.EventPlayed:Connect(onEventPlayed)
	InputController.ModeChanged:Connect(updateAbilities)
	InputController.Message:Connect(function(text, kind)
		hint(text, kind)
	end)

	-- ⌨️ კლავიატურა
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not MatchHUD.Current or MatchHUD.Current.Ended then
			return
		end
		local cur = MatchHUD.Current
		local key = input.KeyCode
		if key == Enum.KeyCode.Space then
			InputController.EndTurn()
		elseif cur.YourSide ~= "Spectator" then
			local map = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
			local n = map[key]
			local state = InputController.GetLocalState()
			if n and state then
				local id = state.Loadouts[cur.YourSide][n]
				if id then
					InputController.StartAbility(id)
				end
			end
		end
	end)
end

function MatchHUD.Start()
	RunService.Heartbeat:Connect(function()
		local cur = MatchHUD.Current
		if not cur or cur.Ended then
			return
		end
		local function fmt(sec: number): string
			sec = math.max(0, math.ceil(sec))
			return string.format("%d:%02d", sec // 60, sec % 60)
		end
		-- ⏱️ ორივე მოთამაშის საათი ბარათებზე
		if cur.Clock then
			local serverNow = workspace:GetServerTimeNow()
			for _, sd in SIDES do
				local left = cur.Clock[sd] or 0
				if sd == cur.ClockSide and cur.ClockServerTime then
					left -= serverNow - cur.ClockServerTime
				end
				local c = cards[sd]
				if c and c.Clock then
					c.Clock.Text = "⏱️ " .. fmt(left)
					c.Clock.TextColor3 = if left <= 20 then UIKit.Colors.Danger elseif sd == cur.ClockSide then Color3.new(1, 1, 1) else UIKit.Colors.TextDim
				end
			end
		end
		if cur.Deadline then
			local left = math.max(0, cur.Deadline - workspace:GetServerTimeNow())
			timerLabel.Text = "⏱️ " .. fmt(left)
			timerLabel.TextColor3 = if left <= 20 then UIKit.Colors.Danger else Color3.new(1, 1, 1)
			local total = cur.TurnTime or 300
			timerFill.Size = UDim2.fromScale(math.clamp(left / math.max(1, total), 0, 1), 1)
			local whole = math.ceil(left)
			if left <= 10 and left > 0 and whole ~= lastTick and InputController.IsMyTurn() then
				lastTick = whole
				SoundController.Play("Tick")
			end
		elseif cur.ClockSide and cards[cur.ClockSide] and cards[cur.ClockSide].Clock.Text ~= "" then
			timerLabel.Text = cards[cur.ClockSide].Clock.Text
			timerLabel.TextColor3 = Color3.new(1, 1, 1)
		else
			timerLabel.Text = "⏱️ ∞"
			timerFill.Size = UDim2.fromScale(1, 1)
		end
	end)
end

return MatchHUD
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "Notifications", "ModuleScript", [=[
--[[
	Notifications — Chess VS Checkers!
	• Toast-ები (მარჯვნივ ზემოთ): ინფორმაცია / შეცდომა / წარმატება
	• Banner (ეკრანის ცენტრში დიდი ტექსტი): „YOUR TURN!“, „VICTORY!“, „MEGA COMBO!!!“
]]

local TweenService = game:GetService("TweenService")

local UI = script.Parent
local UIKit = require(UI.UIKit)

local Notifications = {}

local screen: ScreenGui
local toastHolder: Frame
local bannerHolder: Frame

local KIND = {
	Info = { Icon = "💬", Color = UIKit.Colors.Chess },
	Success = { Icon = "✅", Color = UIKit.Colors.Green },
	Error = { Icon = "⛔", Color = UIKit.Colors.Danger },
	Warning = { Icon = "⚠️", Color = UIKit.Colors.Gold },
	Reward = { Icon = "🎁", Color = UIKit.Colors.Gold },
}

function Notifications.Init()
	screen = UIKit.GetScreen("Notifications", 50)

	toastHolder = UIKit.New("Frame", {
		Name = "Toasts",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 360, 1, -120),
		Position = UDim2.new(1, -16, 0, 90),
		AnchorPoint = Vector2.new(1, 0),
		Parent = screen,
	})
	UIKit.List(toastHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right)

	bannerHolder = UIKit.New("Frame", {
		Name = "Banner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 150),
		Position = UDim2.fromScale(0.5, 0.36),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = screen,
	})

	UIKit.Remote("Notify").OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then
			Notifications.Toast(payload.Text, payload.Kind, payload.Duration)
		end
	end)
end

function Notifications.Toast(text: string, kind: string?, duration: number?)
	local k = KIND[kind or "Info"] or KIND.Info
	local toast = UIKit.Panel({
		Name = "Toast",
		Size = UDim2.fromOffset(340, 58),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = k.Color,
		StrokeThickness = 3,
		Parent = toastHolder,
	})
	toast.LayoutOrder = math.floor(os.clock() * 100)
	UIKit.Label({
		Text = k.Icon,
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Stroke = false,
		Parent = toast,
	})
	UIKit.Label({
		Text = text,
		Size = UDim2.new(1, -66, 1, -12),
		Position = UDim2.new(0, 56, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 20,
		Parent = toast,
	})
	UIKit.Show(toast, 0.5)
	UIKit.PlaySound("Notify")
	task.delay(duration or 3, function()
		if toast.Parent then
			local t = TweenService:Create(toast, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
			t:Play()
			UIKit.Hide(toast)
			task.wait(0.3)
			toast:Destroy()
		end
	end)
end

-- დიდი ტექსტი ეკრანის ცენტრში
function Notifications.Banner(text: string, gradient: string?, duration: number?, subtitle: string?)
	bannerHolder:ClearAllChildren()
	local holder = UIKit.New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = bannerHolder,
	})
	local title = UIKit.Label({
		Text = text,
		Size = UDim2.new(0.8, 0, 0, 96),
		Position = UDim2.fromScale(0.5, 0.35),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Gradient = gradient or "Gold",
		StrokeThickness = 4,
		Parent = holder,
	})
	if subtitle then
		UIKit.Label({
			Text = subtitle,
			Size = UDim2.new(0.7, 0, 0, 36),
			Position = UDim2.fromScale(0.5, 0.85),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			StrokeThickness = 2,
			Parent = holder,
		})
	end
	UIKit.Show(holder, 0.3)
	local rot = TweenService:Create(title, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = -3 })
	title.Rotation = 6
	rot:Play()
	task.delay(duration or 1.6, function()
		if holder.Parent then
			UIKit.Hide(holder)
			task.wait(0.25)
			holder:Destroy()
		end
	end)
end

return Notifications
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "PlayMenu", "ModuleScript", [=[
--[[
	PlayMenu — Chess VS Checkers!
	• დიდი „▶ PLAY“ ღილაკი ეკრანის ქვემოთ
	• Play ფანჯარა 3 ჩანართით: ⚡ Quick Match | 🤖 Vs Bot | 💺 Tables
	• რიგის სტატუსი („Searching… 0:12“) + „ითამაშე ბოტთან, სანამ ველოდებით?“ შეთავაზება
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BotConfig = require(Shared.Config.BotConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Format = require(Shared.Util.Format)

local UI = script.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(UI.Parent:WaitForChild("Controllers"):WaitForChild("ProfileController"))
local GamePassConfig = require(Shared.Config.GamePassConfig)
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer

local PlayMenu = {}
PlayMenu.InMatchChanged = require(Shared.Util.Signal).new()

local screen: ScreenGui
local playButton
local panel: Frame
local tabs = {}
local pages = {}
local queuePill: Frame
local queueText: TextLabel
local offerModal: Frame

local selectedQuickSide = "Any"
local selectedBot = "Easy"
local selectedBotSide = "Random"
local quickSideButtons = {}
local botCards = {}
local botSideButtons = {}
local tableListFrame: Frame
local inMatch = false
local queued = false
local boosterChoice = { EnergyDrink = false, BonusShield = false }
local boosterButtons = {}
local partyList: ScrollingFrame
local hostPanel: Frame
local partyRules = { TurnTime = 30, Mystery = false, StartEnergy = 2, Collapse = false, Side = "Any" }
local hostButtons = {}
local hostingOpen = false

local SIDE_GRADIENT = { Chess = "Chess", Checkers = "Checkers", Any = "Purple", Random = "Purple" }

---------------------------------------------------------------------------
-- დამხმარე: მხარის ასარჩევი ღილაკები
---------------------------------------------------------------------------
local function sideSelector(parent: Instance, options, onPick, store)
	local row = UIKit.New("Frame", {
		Name = "Sides",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 74),
		Parent = parent,
	})
	UIKit.List(row, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i, opt in options do
		local b = UIKit.Button({
			Name = opt.Id,
			Text = opt.Text,
			Size = UDim2.fromOffset(170, 64),
			Gradient = SIDE_GRADIENT[opt.Id],
			LayoutOrder = i,
			MaxTextSize = 24,
			OnClick = function()
				onPick(opt.Id)
			end,
			Parent = row,
		})
		store[opt.Id] = b
	end
	return row
end

local function refreshSides(store, selected)
	for id, b in store do
		b:SetSelected(id == selected)
		b.Instance.BackgroundTransparency = if id == selected then 0 else 0.25
	end
end

---------------------------------------------------------------------------
-- ჩანართები
---------------------------------------------------------------------------
local function showTab(name: string)
	for n, page in pages do
		page.Visible = n == name
	end
	for n, b in tabs do
		b:SetSelected(n == name)
		b:SetGradient(if n == name then "Gold" else "Panel")
	end
end

local function buildQuickPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Quick", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = parent })
	UIKit.List(page, 14)
	UIKit.Label({
		Text = "Battle a real player 1v1!",
		Size = UDim2.new(1, 0, 0, 34),
		Font = UIKit.Theme.Fonts.Title,
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.Label({
		Text = "Pick your team. Win to earn 💰 Coins and 🏆 Trophies!",
		Size = UDim2.new(1, -20, 0, 24),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 2,
		Parent = page,
	})
	local sides = sideSelector(page, {
		{ Id = "Chess", Text = "👑 CHESS" },
		{ Id = "Checkers", Text = "CHECKERS" },
		{ Id = "Any", Text = "🎲 ANY" },
	}, function(id)
		selectedQuickSide = id
		refreshSides(quickSideButtons, id)
	end, quickSideButtons)
	sides.LayoutOrder = 3
	refreshSides(quickSideButtons, selectedQuickSide)

	UIKit.Button({
		Name = "Find",
		Text = "⚡ FIND MATCH",
		Size = UDim2.fromOffset(300, 70),
		Gradient = "Green",
		LayoutOrder = 4,
		MaxTextSize = 34,
		OnClick = function()
			UIKit.Remote("QueueRequest"):FireServer({ Action = "Join", Side = selectedQuickSide })
			PlayMenu.Close()
		end,
		Parent = page,
	})
	UIKit.Label({
		Text = "Nobody online? After 20 seconds you can play a bot while you wait!",
		Size = UDim2.new(1, -40, 0, 22),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 5,
		Parent = page,
	})
	return page
end

local function refreshBots()
	local unlocked = player:GetAttribute("ExpertUnlocked") == true
	for id, card in botCards do
		local level = BotConfig.Levels[id]
		local locked = level.RequiresUnlock and not unlocked
		card.Frame:FindFirstChild("Lock").Visible = locked
		local stroke = card.Frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = if id == selectedBot then Color3.new(1, 1, 1) else Color3.fromHex(level.Color)
			stroke.Thickness = if id == selectedBot then 5 else 3
		end
	end
end

local function buildBotPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Bot", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.List(page, 10)

	local cards = UIKit.New("Frame", {
		Name = "Cards",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 176),
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.List(cards, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	for i, id in BotConfig.Order do
		local level = BotConfig.Levels[id]
		local color = Color3.fromHex(level.Color)
		local card = UIKit.New("TextButton", {
			Name = id,
			Size = UDim2.fromOffset(148, 170),
			BackgroundColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			Parent = cards,
		})
		UIKit.Corner(card)
		UIKit.Gradient(card, { color:Lerp(Color3.new(1, 1, 1), 0.15), color:Lerp(Color3.new(0, 0, 0), 0.55) })
		UIKit.Stroke(card, color, 3)
		UIKit.Label({ Text = level.Emoji, Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 6), Stroke = false, Parent = card })
		UIKit.Label({ Text = level.Label, Size = UDim2.new(1, -10, 0, 26), Position = UDim2.new(0, 5, 0, 64), Parent = card })
		UIKit.Label({ Text = level.Name, Size = UDim2.new(1, -10, 0, 20), Position = UDim2.new(0, 5, 0, 90), Font = UIKit.Theme.Fonts.Bold, Parent = card })
		UIKit.Label({
			Text = "💰 +" .. level.Rewards.WinCoins .. " per win",
			Size = UDim2.new(1, -10, 0, 18),
			Position = UDim2.new(0, 5, 0, 114),
			Font = UIKit.Theme.Fonts.Bold,
			Color = UIKit.Colors.Gold,
			Parent = card,
		})
		UIKit.Label({
			Text = level.Description,
			Size = UDim2.new(1, -12, 0, 30),
			Position = UDim2.new(0, 6, 0, 136),
			Font = UIKit.Theme.Fonts.Body,
			Color = UIKit.Colors.TextDim,
			Parent = card,
		})
		local lock = UIKit.New("Frame", {
			Name = "Lock",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.35,
			Visible = false,
			ZIndex = 5,
			Parent = card,
		})
		UIKit.Corner(lock)
		UIKit.Label({ Text = "🔒\nBeat BLAZE", Size = UDim2.new(1, -10, 0.6, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Parent = lock })

		local scale = UIKit.New("UIScale", { Parent = card })
		card.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
		end)
		card.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		card.Activated:Connect(function()
			UIKit.PlaySound("UIClick")
			selectedBot = id
			refreshBots()
		end)
		botCards[id] = { Frame = card }
	end

	local sides = sideSelector(page, {
		{ Id = "Chess", Text = "👑 CHESS" },
		{ Id = "Checkers", Text = "CHECKERS" },
		{ Id = "Random", Text = "🎲 RANDOM" },
	}, function(id)
		selectedBotSide = id
		refreshSides(botSideButtons, id)
	end, botSideButtons)
	sides.LayoutOrder = 2
	refreshSides(botSideButtons, selectedBotSide)

	local boostRow = UIKit.New("Frame", { Name = "Boosters", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 3, Parent = page })
	UIKit.List(boostRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i, def in { { "EnergyDrink", "⚡ Energy Drink" }, { "BonusShield", "🛡️ Bonus Shield" } } do
		boosterButtons[def[1]] = UIKit.Button({
			Name = def[1],
			Text = def[2],
			Size = UDim2.fromOffset(250, 42),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 18,
			OnClick = function()
				local data = ProfileController.Get()
				if not data or (data.Boosters[def[1]] or 0) <= 0 then
					Notifications.Toast("⚗️ No " .. def[2] .. " left — buy more in 🛒 Shop → Boosters!", "Info", 3)
					return
				end
				boosterChoice[def[1]] = not boosterChoice[def[1]]
				PlayMenu.RefreshBoosters()
			end,
			Parent = boostRow,
		})
	end

	UIKit.Button({
		Name = "PlayBot",
		Text = "🤖 PLAY VS BOT",
		Size = UDim2.fromOffset(300, 64),
		Gradient = "Green",
		LayoutOrder = 4,
		MaxTextSize = 32,
		OnClick = function()
			local level = BotConfig.Levels[selectedBot]
			if level.RequiresUnlock and player:GetAttribute("ExpertUnlocked") ~= true then
				Notifications.Toast("🔒 Beat 🔥 BLAZE (HARD) first!", "Error")
				return
			end
			UIKit.Remote("BotMatchRequest"):FireServer({ Level = selectedBot, Side = selectedBotSide, FromQueue = false, Boosters = boosterChoice })
			boosterChoice = { EnergyDrink = false, BonusShield = false }
			PlayMenu.Close()
		end,
		Parent = page,
	})
	refreshBots()
	player:GetAttributeChangedSignal("ExpertUnlocked"):Connect(refreshBots)
	return page
end

local function buildTablesPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Tables", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.List(page, 10)
	UIKit.Label({
		Text = "Play with a friend at a real table!",
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.Label({
		Text = "Walk to any table in the lobby and sit on the white (Chess) or black (Checkers) chair.\nWhen both chairs are taken, the match starts! Walk up to a LIVE table and press E to watch.",
		Size = UDim2.new(1, -30, 0, 60),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 2,
		Parent = page,
	})
	tableListFrame = UIKit.New("ScrollingFrame", {
		Name = "List",
		Size = UDim2.new(1, -30, 0, 170),
		BackgroundTransparency = 1,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Parent = page,
	})
	local grid = UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(250, 48),
		CellPadding = UDim2.fromOffset(10, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tableListFrame,
	})
	grid.Name = "Grid"
	return page
end

local function updateTables(payload)
	if not tableListFrame or type(payload) ~= "table" then
		return
	end
	for _, c in tableListFrame:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for i, t in payload.Tables or {} do
		local row = UIKit.Panel({
			Name = "Table" .. t.Id,
			Size = UDim2.fromOffset(250, 48),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			StrokeColor = if t.Live then UIKit.Colors.Danger else UIKit.Colors.Stroke,
			StrokeThickness = 2,
			LayoutOrder = i,
			Parent = tableListFrame,
		})
		local text
		if t.Live then
			text = "TABLE " .. t.Id .. " — LIVE"
		else
			text = string.format("TABLE %s  👑 %s  %s", t.Id, t.Chess or "—", t.Checkers or "—")
		end
		UIKit.Label({
			Text = text,
			Size = UDim2.new(1, -16, 1, -12),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			XAlign = Enum.TextXAlignment.Left,
			MaxTextSize = 18,
			Parent = row,
		})
	end
end

---------------------------------------------------------------------------
-- 🎉 Party
---------------------------------------------------------------------------
local function ruleText(key: string): string
	local r = partyRules
	if key == "TurnTime" then
		return "⏱️ Timer: " .. r.TurnTime .. "s"
	elseif key == "Mystery" then
		return "❓ Mystery: " .. (if r.Mystery then "ON" else "OFF")
	elseif key == "StartEnergy" then
		return "⚡ Start energy: " .. r.StartEnergy
	elseif key == "Collapse" then
		return "💥 Collapse: " .. (if r.Collapse then "ON" else "OFF")
	end
	return "🎲 You play: " .. (if r.Side == "Chess" then "👑 Chess" elseif r.Side == "Checkers" then "Checkers" else "Any")
end

local function cycle(list, value)
	local i = table.find(list, value) or 0
	return list[(i % #list) + 1]
end

local function refreshHost()
	for key, b in hostButtons do
		if key == "Open" then
			if not ProfileController.HasPass("PartyHost") then
				b:SetText("🎊 GET PARTY HOST PASS")
				b:SetGradient("Gold")
			else
				b:SetText(if hostingOpen then "✖ CLOSE MY PARTY" else "🎉 OPEN MY PARTY")
				b:SetGradient(if hostingOpen then "Danger" else "Green")
			end
		else
			b:SetText(ruleText(key))
		end
	end
end

local function renderParties()
	if not partyList then
		return
	end
	for _, c in partyList:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local me = Players.LocalPlayer.UserId
	hostingOpen = false
	local count = 0
	for i, p in ProfileController.Parties do
		if p.HostUserId == me then
			hostingOpen = true
		end
		count += 1
		local row = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 50), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = i, Parent = partyList })
		local r = p.Rules
		UIKit.Label({
			Text = string.format("🎉 %s  ·  ⏱%ds  ·  host plays %s", p.HostName, r.TurnTime, if p.Side == "Chess" then "" elseif p.Side == "Checkers" then "" else "🎲"),
			Size = UDim2.new(1, -140, 1, -12),
			Position = UDim2.fromOffset(12, 6),
			Font = UIKit.Theme.Fonts.Bold,
			XAlign = Enum.TextXAlignment.Left,
			MaxTextSize = 17,
			Parent = row,
		})
		if p.HostUserId ~= me then
			UIKit.Button({
				Text = "JOIN",
				Size = UDim2.fromOffset(110, 38),
				Position = UDim2.new(1, -8, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Gradient = "Green",
				MaxTextSize = 20,
				OnClick = function()
					UIKit.Remote("PartyRequest"):FireServer({ Action = "Join", HostUserId = p.HostUserId })
					PlayMenu.Close()
				end,
				Parent = row,
			})
		end
	end
	if count == 0 then
		UIKit.Label({ Text = "No parties open right now. Host one or check back soon!", Size = UDim2.new(1, -10, 0, 36), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = partyList })
	end
	refreshHost()
end

local function buildPartyPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Party", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.Label({ Text = "🎉 Crazy custom rules! Join any party for FREE.", Size = UDim2.new(1, 0, 0, 28), MaxTextSize = 22, Parent = page })
	partyList = UIKit.Scroll(page, UDim2.new(1, 0, 0, 150), UDim2.fromOffset(0, 34))
	UIKit.List(partyList, 6)
	hostPanel = UIKit.Panel({ Name = "Host", Size = UDim2.new(1, 0, 0, 200), Position = UDim2.fromOffset(0, 192), AnchorPoint = Vector2.zero, Gradient = "Purple", StrokeColor = UIKit.Colors.Gold, Parent = page })
	UIKit.Label({ Text = "🎊 HOST A PARTY", Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 6), Gradient = "Gold", MaxTextSize = 24, Parent = hostPanel })
	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 100), Position = UDim2.fromOffset(10, 40), Parent = hostPanel })
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(222, 44), CellPadding = UDim2.fromOffset(8, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, key in { "TurnTime", "Side" } do
		hostButtons[key] = UIKit.Button({
			Text = "",
			Size = UDim2.fromOffset(222, 44),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 17,
			OnClick = function()
				if key == "TurnTime" then
					partyRules.TurnTime = cycle(GameConfig.Party.TurnTimes, partyRules.TurnTime)
				elseif key == "StartEnergy" then
					partyRules.StartEnergy = cycle(GameConfig.Party.StartEnergies, partyRules.StartEnergy)
				elseif key == "Side" then
					partyRules.Side = cycle({ "Any", "Chess", "Checkers" }, partyRules.Side)
				else
					partyRules[key] = not partyRules[key]
				end
				refreshHost()
			end,
			Parent = grid,
		})
	end
	hostButtons.Open = UIKit.Button({
		Text = "",
		Size = UDim2.fromOffset(300, 46),
		Position = UDim2.new(0.5, 0, 1, -8),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 22,
		OnClick = function()
			if not ProfileController.HasPass("PartyHost") then
				local def = GamePassConfig.PartyHost
				if def and def.Id ~= 0 then
					MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, def.Id)
				else
					Notifications.Toast("🎊 Party Host pass isn't set up yet.", "Info", 3)
				end
				return
			end
			if hostingOpen then
				UIKit.Remote("PartyRequest"):FireServer({ Action = "Cancel" })
			else
				UIKit.Remote("PartyRequest"):FireServer({ Action = "Create", Rules = partyRules, Side = partyRules.Side })
			end
		end,
		Parent = hostPanel,
	})
	refreshHost()
	ProfileController.PartiesChanged:Connect(renderParties)
	ProfileController.Changed:Connect(refreshHost)
	renderParties()
	return page
end

function PlayMenu.RefreshBoosters()
	local data = ProfileController.Get()
	local names = { EnergyDrink = "⚡ Energy Drink", BonusShield = "🛡️ Bonus Shield" }
	for id, b in boosterButtons do
		local count = data and data.Boosters[id] or 0
		if count <= 0 then
			boosterChoice[id] = false
		end
		b:SetText(string.format("%s x%d %s", names[id], count, if boosterChoice[id] then "✅" else ""))
		b:SetGradient(if boosterChoice[id] then "Green" else "Panel")
	end
end

---------------------------------------------------------------------------
-- რიგი
---------------------------------------------------------------------------
local function buildQueuePill()
	queuePill = UIKit.Panel({
		Name = "QueuePill",
		Size = UDim2.fromOffset(430, 60),
		Position = UDim2.new(0.5, 0, 0, 70),
		AnchorPoint = Vector2.new(0.5, 0),
		StrokeColor = UIKit.Colors.Green,
		Visible = false,
		Parent = screen,
	})
	queueText = UIKit.Label({
		Text = "🔎 Searching…",
		Size = UDim2.new(1, -140, 1, -14),
		Position = UDim2.new(0, 16, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 22,
		Parent = queuePill,
	})
	UIKit.Button({
		Text = "✖ Cancel",
		Size = UDim2.fromOffset(110, 42),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Danger",
		MaxTextSize = 20,
		OnClick = function()
			UIKit.Remote("QueueRequest"):FireServer({ Action = "Leave" })
		end,
		Parent = queuePill,
	})
end

local function buildOfferModal()
	offerModal = UIKit.Panel({
		Name = "OfferBot",
		Size = UDim2.fromOffset(520, 250),
		StrokeColor = UIKit.Colors.Gold,
		Visible = false,
		ZIndex = 10,
		Parent = screen,
	})
	local level = BotConfig.Levels[GameConfig.Queue.OfferBotLevel]
	UIKit.Label({ Text = "No opponents found yet", Size = UDim2.new(1, -30, 0, 44), Position = UDim2.fromOffset(15, 16), ZIndex = 11, Gradient = "Gold", Parent = offerModal })
	UIKit.Label({
		Text = "Play vs " .. level.Emoji .. " " .. level.Name .. " while you wait?\nYou stay in the queue — your next match will be vs a real player!",
		Size = UDim2.new(1, -40, 0, 70),
		Position = UDim2.fromOffset(20, 66),
		Font = UIKit.Theme.Fonts.Body,
		ZIndex = 11,
		Parent = offerModal,
	})
	UIKit.Button({
		Text = "🤖 PLAY BOT",
		Size = UDim2.fromOffset(220, 60),
		Position = UDim2.new(0.5, -10, 1, -22),
		AnchorPoint = Vector2.new(1, 1),
		Gradient = "Green",
		ZIndex = 11,
		OnClick = function()
			UIKit.Hide(offerModal)
			UIKit.Remote("BotMatchRequest"):FireServer({ Level = GameConfig.Queue.OfferBotLevel, Side = selectedQuickSide, FromQueue = true })
		end,
		Parent = offerModal,
	})
	UIKit.Button({
		Text = "KEEP WAITING",
		Size = UDim2.fromOffset(220, 60),
		Position = UDim2.new(0.5, 10, 1, -22),
		AnchorPoint = Vector2.new(0, 1),
		Gradient = "Panel",
		ZIndex = 11,
		OnClick = function()
			UIKit.Hide(offerModal)
		end,
		Parent = offerModal,
	})
end

local function onQueueStatus(payload)
	if type(payload) ~= "table" then
		return
	end
	queued = payload.InQueue == true
	if not queued then
		if queuePill.Visible then
			UIKit.Hide(queuePill)
		end
		if offerModal.Visible then
			UIKit.Hide(offerModal)
		end
		return
	end
	if payload.Busy then
		queuePill.Visible = false
		return
	end
	if not queuePill.Visible and not inMatch then
		UIKit.Show(queuePill)
	end
	local sideText = if payload.Side == "Chess" then "👑" elseif payload.Side == "Checkers" then "" else "🎲"
	queueText.Text = string.format("🔎 Searching %s  %s  •  %d in queue", sideText, Format.Time(payload.Elapsed or 0), payload.Count or 1)
	if payload.OfferBot and not inMatch then
		UIKit.Show(offerModal)
	end
end

---------------------------------------------------------------------------
-- საჯარო
---------------------------------------------------------------------------
function PlayMenu.Init()
	screen = UIKit.GetScreen("PlayMenu", 10)

	playButton = UIKit.Button({
		Name = "PlayButton",
		Text = "▶ PLAY",
		Size = UDim2.fromOffset(230, 78),
		Position = UDim2.new(0.5, 0, 1, -24),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 44,
		OnClick = function()
			if panel.Visible then
				PlayMenu.Close()
			else
				PlayMenu.Open("Quick")
			end
		end,
		Parent = screen,
	})
	-- სუნთქვის ანიმაცია
	local breathe = UIKit.New("UIScale", { Name = "Breathe", Parent = playButton.Label })
	TweenService:Create(breathe, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.08 }):Play()

	panel = UIKit.Panel({
		Name = "PlayPanel",
		Size = UDim2.fromOffset(780, 540),
		Position = UDim2.fromScale(0.5, 0.5),
		StrokeColor = UIKit.Colors.Gold,
		StrokeThickness = 4,
		Visible = false,
		Parent = screen,
	})
	UIKit.Label({ Text = "PLAY", Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, -30), Gradient = "Gold", StrokeThickness = 4, ZIndex = 5, Parent = panel })
	UIKit.CloseButton(panel, function()
		PlayMenu.Close()
	end)

	local tabRow = UIKit.New("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, -30, 0, 54), Position = UDim2.fromOffset(15, 30), Parent = panel })
	UIKit.List(tabRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center)
	local content = UIKit.New("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.new(1, -30, 1, -110), Position = UDim2.fromOffset(15, 96), Parent = panel })

	for i, def in { { "Quick", "⚡ QUICK" }, { "Bot", "🤖 VS BOT" }, { "Party", "🎉 PARTY" }, { "Tables", "💺 TABLES" } } do
		tabs[def[1]] = UIKit.Button({
			Name = def[1],
			Text = def[2],
			Size = UDim2.fromOffset(170, 48),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 22,
			OnClick = function()
				showTab(def[1])
			end,
			Parent = tabRow,
		})
	end
	pages.Quick = buildQuickPage(content)
	pages.Bot = buildBotPage(content)
	pages.Tables = buildTablesPage(content)
	pages.Party = buildPartyPage(content)
	ProfileController.Changed:Connect(PlayMenu.RefreshBoosters)
	showTab("Quick")

	buildQueuePill()
	buildOfferModal()

	UIKit.Remote("QueueStatus").OnClientEvent:Connect(onQueueStatus)
	UIKit.Remote("TableStatus").OnClientEvent:Connect(updateTables)
end

function PlayMenu.Open(tab: string?, options)
	if inMatch then
		return
	end
	if options and options.Level and BotConfig.Levels[options.Level] then
		selectedBot = options.Level
		refreshBots()
	end
	showTab(tab or "Quick")
	if not panel.Visible then
		UIKit.Show(panel)
	end
end

function PlayMenu.Close()
	if panel.Visible then
		UIKit.Hide(panel)
	end
end

function PlayMenu.IsOpen(): boolean
	return panel.Visible
end

function PlayMenu.SetInMatch(on: boolean)
	inMatch = on
	PlayMenu.InMatchChanged:Fire(on)
	playButton.Instance.Visible = not on
	if on then
		PlayMenu.Close()
		queuePill.Visible = false
		offerModal.Visible = false
	elseif queued then
		UIKit.Show(queuePill)
	end
end

return PlayMenu
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "ProgressUI", "ModuleScript", [=[
--[[
	ProgressUI — Chess VS Checkers!
	4 ფანჯარა, რომელიც თამაშს მიზანს აძლევს:
	  🎟️ Season Pass   — 30 დონე, ჯილდოები, შენი პროგრესი
	  🏅 Achievements   — მიღწევები პროგრესის ზოლებით
	  🏆 Ranked         — რანგები (თასები), რამდენი გაკლია შემდეგამდე
	  👤 Profile        — სტატისტიკა, მოგების %, ბოტები, საუკეთესო შედეგები
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProgressionConfig = require(Shared.Config.ProgressionConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local BotConfig = require(Shared.Config.BotConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local ProgressUI = {}

local wins = {}

local function clear(frame: Instance)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function bar(parent: Instance, pos: UDim2, size: UDim2, value: number, maxValue: number, gradient: string?, text: string?)
	local back = UIKit.New("Frame", { Size = size, Position = pos, BackgroundColor3 = Color3.fromRGB(12, 11, 10), Parent = parent })
	UIKit.Corner(back, UDim.new(1, 0))
	local fill = UIKit.New("Frame", { Size = UDim2.fromScale(math.clamp(value / math.max(1, maxValue), 0, 1), 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = back })
	UIKit.Corner(fill, UDim.new(1, 0))
	UIKit.Gradient(fill, gradient or "Green", 0)
	if text then
		UIKit.Label({ Text = text, Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, ZIndex = 2, Parent = back })
	end
	return back
end

---------------------------------------------------------------------------
-- 🎟️ SEASON PASS
---------------------------------------------------------------------------
local function renderSeason(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data or not data.Season then
		return
	end
	local s = data.Season
	UIKit.Label({ Text = s.Name, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 4), Gradient = "Gold", MaxTextSize = 26, Parent = c })
	local tierText = if s.Tier >= s.Tiers then "COMPLETE!" else string.format("Tier %d / %d", s.Tier, s.Tiers)
	UIKit.Label({ Text = tierText, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 36), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 20, Parent = c })
	bar(c, UDim2.fromOffset(40, 66), UDim2.new(1, -80, 0, 20), s.XP, s.XPPerTier, "Green", string.format("%d / %d XP  ·  win = +100, loss = +40", s.XP, s.XPPerTier))

	local scroll = UIKit.Scroll(c, UDim2.new(1, 0, 1, -100), UDim2.fromOffset(0, 98))
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.new()
	UIKit.List(scroll, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	for tier = 1, s.Tiers do
		local r = ProgressionConfig.SeasonRewards[tier] or {}
		local got = s.Tier >= tier
		local isNext = tier == s.Tier + 1
		local card = UIKit.Panel({
			Size = UDim2.fromOffset(120, 170),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if got then "Green" elseif r.Item then "Purple" else "Panel",
			StrokeColor = if isNext then UIKit.Colors.Gold else UIKit.Colors.Stroke,
			StrokeThickness = if isNext then 4 else 2,
			LayoutOrder = tier,
			Parent = scroll,
		})
		UIKit.Label({ Text = tostring(tier), Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 6), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 26, Parent = card })
		local icon = if r.Item then "🎁" elseif r.Gems then "💎" elseif r.Hint then "💡" else "💰"
		UIKit.Label({ Text = icon, Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 40), Stroke = false, Parent = card })
		UIKit.Label({ Text = ProgressionConfig.RewardText(r), Size = UDim2.new(1, -10, 0, 60), Position = UDim2.fromOffset(5, 88), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 14, Parent = card })
		if got then
			UIKit.Label({ Text = "✔", Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -32, 0, 4), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 22, Parent = card })
		end
	end
	task.defer(function()
		scroll.CanvasPosition = Vector2.new(math.max(0, (s.Tier - 2) * 128), 0)
	end)
end

---------------------------------------------------------------------------
-- 🏅 ACHIEVEMENTS
---------------------------------------------------------------------------
local function renderAchievements(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data or not data.Achievements then
		return
	end
	local done, total = 0, #ProgressionConfig.Achievements
	for _, def in ProgressionConfig.Achievements do
		if data.Achievements[def.Id] and data.Achievements[def.Id].Done then
			done += 1
		end
	end
	UIKit.Label({ Text = string.format("%d / %d unlocked", done, total), Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 4), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 20, Parent = c })
	local scroll = UIKit.Scroll(c, UDim2.new(1, 0, 1, -40), UDim2.fromOffset(0, 36))
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(338, 84), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })
	for i, def in ProgressionConfig.Achievements do
		local st = data.Achievements[def.Id] or { Done = false, Progress = 0 }
		local card = UIKit.Panel({
			Size = UDim2.fromOffset(338, 84),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if st.Done then "Green" else "Panel",
			StrokeThickness = 2,
			LayoutOrder = if st.Done then 100 + i else i,
			Parent = scroll,
		})
		UIKit.Label({ Text = def.Icon, Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(8, 14), Stroke = false, Parent = card })
		UIKit.Label({ Text = def.Name .. (if st.Done then "  ✔" else ""), Size = UDim2.new(1, -80, 0, 24), Position = UDim2.fromOffset(70, 8), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = card })
		UIKit.Label({ Text = def.Text .. "   " .. (if def.Gems then ("💎 " .. def.Gems) else ("💰 " .. (def.Coins or 0))), Size = UDim2.new(1, -80, 0, 18), Position = UDim2.fromOffset(70, 34), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 14, Parent = card })
		bar(card, UDim2.fromOffset(70, 58), UDim2.new(1, -86, 0, 14), st.Progress, def.Goal, if st.Done then "Gold" else "Green", st.Progress .. " / " .. def.Goal)
	end
end

---------------------------------------------------------------------------
-- 🏆 RANKED
---------------------------------------------------------------------------
local function renderRanked(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data then
		return
	end
	local trophies = data.Trophies or 0
	local rank, nextRank = EconomyConfig.RankFor(trophies)
	UIKit.Label({ Text = rank.Emoji .. "  " .. string.upper(rank.Name), Size = UDim2.new(1, 0, 0, 48), Position = UDim2.fromOffset(0, 6), Gradient = "Gold", MaxTextSize = 40, Parent = c })
	UIKit.Label({ Text = "🏆 " .. trophies .. " trophies", Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 58), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 22, Parent = c })
	if nextRank then
		bar(c, UDim2.fromOffset(60, 92), UDim2.new(1, -120, 0, 22), trophies - rank.Min, nextRank.Min - rank.Min, "Gold",
			string.format("%d more to %s %s", nextRank.Min - trophies, nextRank.Emoji, nextRank.Name))
	else
		UIKit.Label({ Text = "Top rank reached!", Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 92), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = c })
	end
	local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 250), Position = UDim2.fromOffset(20, 128), Parent = c })
	UIKit.List(list, 6)
	for i, r in EconomyConfig.Ranks do
		local current = r.Name == rank.Name
		local row = UIKit.Panel({ Size = UDim2.new(1, 0, 0, 40), AnchorPoint = Vector2.zero, Position = UDim2.new(), Gradient = if current then "Green" else "Panel", StrokeThickness = if current then 3 else 1, LayoutOrder = i, Parent = list })
		UIKit.Label({ Text = r.Emoji .. "  " .. r.Name, Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(16, 0), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = row })
		UIKit.Label({ Text = "🏆 " .. r.Min .. "+", Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0.62, 0, 0, 0), XAlign = Enum.TextXAlignment.Right, Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = row })
	end
	UIKit.Label({
		Text = "Earn trophies: Quick Match win +" .. EconomyConfig.Trophies.Win .. " · beat VOLT +" .. ProgressionConfig.BotTrophies.Medium .. " · BLAZE +" .. ProgressionConfig.BotTrophies.Hard .. " · OMEGA +" .. ProgressionConfig.BotTrophies.Expert,
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -40),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		MaxTextSize = 15,
		Parent = c,
	})
end

---------------------------------------------------------------------------
-- 👤 PROFILE
---------------------------------------------------------------------------
local function renderProfile(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data then
		return
	end
	local player = Players.LocalPlayer
	local s = data.Stats or {}
	local avatar = UIKit.New("ImageLabel", { Size = UDim2.fromOffset(96, 96), Position = UDim2.fromOffset(10, 6), BackgroundColor3 = UIKit.Colors.Panel, Parent = c })
	UIKit.Corner(avatar, UDim.new(1, 0))
	UIKit.Stroke(avatar, UIKit.Colors.Gold, 3)
	task.spawn(function()
		avatar.Image = UIKit.Headshot(player.UserId)
	end)
	local rank = EconomyConfig.RankFor(data.Trophies or 0)
	UIKit.Label({ Text = player.DisplayName, Size = UDim2.new(1, -130, 0, 34), Position = UDim2.fromOffset(122, 10), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 30, Parent = c })
	UIKit.Label({
		Text = string.format("⭐ Level %d   ·   %s %s   ·   🎟️ Tier %d", data.Level or 1, rank.Emoji, rank.Name, data.Season and data.Season.Tier or 0),
		Size = UDim2.new(1, -130, 0, 24), Position = UDim2.fromOffset(122, 48), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 18, Parent = c,
	})
	local played = s.MatchesPlayed or 0
	local winRate = if played > 0 then math.floor((s.Wins or 0) / played * 100 + 0.5) else 0
	local bw = s.BotWins or {}
	local achDone = 0
	for _, v in data.Achievements or {} do
		if v.Done then
			achDone += 1
		end
	end
	local cells = {
		{ "🎲", "Matches", played }, { "🏆", "Wins", s.Wins or 0 }, { "📊", "Win rate", winRate .. "%" },
		{ "♟️", "Chess wins", s.ChessWins or 0 }, { "🔘", "Checkers wins", s.CheckersWins or 0 }, { "📈", "Best streak", s.BestWinStreak or 0 },
		{ "⚔️", "Captures", s.Bonks or 0 }, { "🚀", "Breakthroughs", s.Breakthroughs or 0 }, { "🔥", "Best combo", s.BestCombo or 0 },
		{ "🤖", "Bots beaten (of 4)", (if (bw.Easy or 0) > 0 then 1 else 0) + (if (bw.Medium or 0) > 0 then 1 else 0) + (if (bw.Hard or 0) > 0 then 1 else 0) + (if (bw.Expert or 0) > 0 then 1 else 0) },
		{ "🏅", "Achievements", achDone .. "/" .. #ProgressionConfig.Achievements }, { "⭐", "Specials used", s.AbilitiesUsed or 0 },
	}
	-- 📐 3 სვეტი × 4 რიგი — უჯრების ზომა ფანჯრის სიგანეს მიჰყვება (ყოველთვის ეტევა)
	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 290), Position = UDim2.fromOffset(10, 116), Parent = c })
	UIKit.New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -7, 0, 64), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, cell in cells do
		local p = UIKit.Panel({ Size = UDim2.fromOffset(200, 64), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 1, LayoutOrder = i, Parent = grid })
		UIKit.Label({ Text = cell[1] .. " " .. tostring(cell[3]), Size = UDim2.new(1, -10, 0, 32), Position = UDim2.fromOffset(5, 4), Gradient = "Gold", MaxTextSize = 24, Parent = p })
		UIKit.Label({ Text = cell[2], Size = UDim2.new(1, -10, 0, 20), Position = UDim2.fromOffset(5, 38), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 15, Parent = p })
	end
end

---------------------------------------------------------------------------
local DEFS = {
	Season = { Title = "🎟️ SEASON PASS", Size = Vector2.new(760, 360), Render = renderSeason },
	Achievements = { Title = "🏅 ACHIEVEMENTS", Size = Vector2.new(760, 520), Render = renderAchievements },
	Ranked = { Title = "🏆 RANKED", Size = Vector2.new(560, 470), Render = renderRanked },
	Profile = { Title = "👤 PROFILE", Size = Vector2.new(720, 480), Render = renderProfile },
}

function ProgressUI.Init()
	if next(wins) then
		return
	end
	for id, def in DEFS do
		local w = UIKit.Window("Progress" .. id, def.Title, def.Size, "Gold")
		w.Frame.Position = UDim2.fromScale(0.5, 0.56)
		w.OnOpen = function()
			def.Render(w)
		end
		wins[id] = w
	end
	ProfileController.Changed:Connect(function()
		for id, w in wins do
			if w.IsOpen() then
				DEFS[id].Render(w)
			end
		end
	end)
end

function ProgressUI.Open(id: string)
	if not wins[id] then
		ProgressUI.Init()
	end
	wins[id].Open()
end

return ProgressUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "QuestsUI", "ModuleScript", [=[
--[[
	QuestsUI — Chess VS Checkers!
	📜 ყოველდღიური (3) და ყოველკვირეული დავალებები: პროგრესის ზოლი, ჯილდო, CLAIM ღილაკი, დრო განახლებამდე.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local QuestsUI = {}

local win
local list: Frame
local timerLabel: TextLabel

local function row(q, order: number, weekly: boolean)
	local done = q.Progress >= q.Goal
	local r = UIKit.Panel({
		Name = q.Id,
		Size = UDim2.new(1, -10, 0, 92),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = if weekly then "Purple" else "Panel",
		StrokeColor = if done and not q.Claimed then UIKit.Colors.Gold else UIKit.Colors.Stroke,
		LayoutOrder = order,
		Parent = list,
	})
	UIKit.Label({ Text = (if weekly then "📅 WEEKLY: " else "📜 ") .. q.Text, Size = UDim2.new(1, -230, 0, 30), Position = UDim2.fromOffset(16, 10), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	local back = UIKit.New("Frame", { Size = UDim2.new(1, -250, 0, 18), Position = UDim2.fromOffset(16, 50), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = r })
	UIKit.Corner(back, UDim.new(1, 0))
	local fill = UIKit.New("Frame", { Size = UDim2.fromScale(math.clamp(q.Progress / q.Goal, 0, 1), 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = back })
	UIKit.Corner(fill, UDim.new(1, 0))
	UIKit.Gradient(fill, if done then "Gold" else "Green", 0)
	UIKit.Label({ Text = q.Progress .. " / " .. q.Goal, Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, ZIndex = 2, Parent = back })
	local reward = if q.Gems then ("💎 " .. q.Gems) else ("💰 " .. (q.Coins or 0))
	UIKit.Label({ Text = reward, Size = UDim2.fromOffset(90, 30), Position = UDim2.new(1, -220, 0, 44), Gradient = "Gold", MaxTextSize = 22, Parent = r })
	local b = UIKit.Button({
		Text = if q.Claimed then "✅ DONE" elseif done then "CLAIM!" else "…",
		Size = UDim2.fromOffset(120, 50),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = if done and not q.Claimed then "Green" else "Panel",
		MaxTextSize = 22,
		OnClick = function()
			local res = ProfileController.Invoke("ClaimQuest", q.Id)
			Notifications.Toast(res.Message or "", if res.Ok then "Reward" else "Error", 2.5)
		end,
		Parent = r,
	})
	b:SetEnabled(done and not q.Claimed)
end

local function render()
	if not win.IsOpen() then
		return
	end
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local data = ProfileController.Get()
	if not data or not data.Quests then
		return
	end
	for i, q in data.Quests.Daily do
		row(q, i, false)
	end
	row(data.Quests.Weekly, 10, true)
end

function QuestsUI.Init()
	win = UIKit.Window("Quests", "📜 QUESTS", Vector2.new(760, 520), "Green")
	timerLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 4), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 18, Parent = win.Content })
	list = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -40), UDim2.fromOffset(0, 36))
	UIKit.List(list, 10)
	UIKit.Padding(list, 4)
	win.OnOpen = render
	ProfileController.Changed:Connect(render)
	task.spawn(function()
		while true do
			task.wait(1)
			local data = ProfileController.Get()
			if win.IsOpen() and data and data.Quests then
				data.Quests.ResetsIn = math.max(0, data.Quests.ResetsIn - 1)
				timerLabel.Text = string.format("⏰ New daily quests in %dh %dm", data.Quests.ResetsIn // 3600, (data.Quests.ResetsIn % 3600) // 60)
			end
		end
	end)
end

function QuestsUI.Open()
	win.Open()
end

return QuestsUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "ResultsUI", "ModuleScript", [=[
--[[
	ResultsUI — Chess VS Checkers!
	მატჩის შედეგის ეკრანი: VICTORY! / DEFEAT / DRAW, მიზეზი, სტატისტიკა, ჯილდოები (ეტაპი 4),
	კონფეტი, ღილაკები 🔁 PLAY AGAIN და 🏠 LOBBY.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local SoundController = require(Client:WaitForChild("Controllers"):WaitForChild("SoundController"))

local ResultsUI = {}

local screen: ScreenGui
local root: Frame
local confettiConn = nil

local CONFETTI = {
	Color3.fromRGB(207, 207, 207), Color3.fromRGB(125, 125, 125), Color3.fromRGB(145, 145, 145),
	Color3.fromRGB(159, 159, 159), Color3.fromRGB(137, 137, 137), Color3.fromRGB(160, 160, 160),
}

function ResultsUI.Init()
	screen = UIKit.GetScreen("Results", 40)
	root = UIKit.New("Frame", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Visible = false,
		Parent = screen,
	})
end

local function startConfetti()
	local pieces = {}
	for i = 1, 60 do
		local f = UIKit.New("Frame", {
			Size = UDim2.fromOffset(math.random(8, 14), math.random(14, 22)),
			Position = UDim2.new(math.random(), 0, -0.1 - math.random() * 0.6, 0),
			BackgroundColor3 = CONFETTI[(i % #CONFETTI) + 1],
			BorderSizePixel = 0,
			Rotation = math.random(0, 360),
			ZIndex = 2,
			Parent = root,
		})
		table.insert(pieces, { Frame = f, Speed = 0.15 + math.random() * 0.2, Spin = math.random(-300, 300), Sway = math.random() * 6 })
	end
	local t = 0
	confettiConn = RunService.RenderStepped:Connect(function(dt)
		t += dt
		for _, p in pieces do
			local pos = p.Frame.Position
			local y = pos.Y.Scale + p.Speed * dt
			if y > 1.1 then
				y = -0.1
			end
			p.Frame.Position = UDim2.new(pos.X.Scale + math.sin(t * 2 + p.Sway) * 0.0008, 0, y, 0)
			p.Frame.Rotation += p.Spin * dt
		end
	end)
end

local function stat(parent: Instance, order: number, icon: string, label: string, value)
	local cell = UIKit.Panel({
		Size = UDim2.fromOffset(138, 70),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeThickness = 2,
		LayoutOrder = order,
		ZIndex = 5,
		Parent = parent,
	})
	UIKit.Label({ Text = icon .. " " .. tostring(value), Size = UDim2.new(1, -10, 0, 36), Position = UDim2.fromOffset(5, 4), Gradient = "Gold", ZIndex = 6, Parent = cell })
	UIKit.Label({ Text = label, Size = UDim2.new(1, -10, 0, 22), Position = UDim2.fromOffset(5, 42), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, ZIndex = 6, MaxTextSize = 16, Parent = cell })
end

local function countUp(label: TextLabel, prefix: string, target: number, suffix: string)
	task.spawn(function()
		local steps = math.clamp(target, 1, 30)
		for i = 1, steps do
			label.Text = prefix .. tostring(math.floor(target * i / steps)) .. suffix
			SoundController.Play("Tick", nil, 1.5 + i / steps)
			task.wait(0.04)
		end
	end)
end

-- options = { OnPlayAgain = fn?, OnLobby = fn, PlayAgainText = string? }
function ResultsUI.Show(data, options)
	ResultsUI.Hide()
	root.Visible = true
	options = options or {}

	local result = data.YourResult
	local title, grad, emoji, jingle
	if result == "Win" then
		title, grad, emoji, jingle = "VICTORY!", "Gold", "🏆", "Victory"
	elseif result == "Loss" then
		title, grad, emoji, jingle = "DEFEAT", "Danger", "⚔️", "Defeat"
	elseif result == "Draw" then
		title, grad, emoji, jingle = "DRAW", "Purple", "🤝", "Draw"
	else
		local w = data.Winner
		local s = GameConfig.Sides[w]
		title = if s then (string.upper(s.Short) .. " WINS!") else "DRAW"
		grad, emoji, jingle = "Gold", if s then s.Emoji else "🤝", "Draw"
	end
	SoundController.Jingle(jingle)
	if result == "Win" then
		startConfetti()
	end

	-- 📐 განლაგება (ზემოდან ქვემოთ, არაფერი ერთმანეთს არ ფარავს):
	--   ხატულა 16–80 · სათაური 84–150 · მიზეზი 152–180 · სტატისტიკა 192–262 · ჯილდო 276–312 · ბონუსები 314–334 · ღილაკები 352–414 · ტაიმერი 422–444
	local panel = UIKit.Panel({ Name = "Panel", Size = UDim2.fromOffset(640, 460), StrokeColor = UIKit.Colors.Gold, StrokeThickness = 4, ZIndex = 4, Parent = root })
	UIKit.Label({ Text = emoji, Size = UDim2.fromOffset(64, 64), Position = UDim2.new(0.5, 0, 0, 16), AnchorPoint = Vector2.new(0.5, 0), Stroke = false, ZIndex = 6, Parent = panel })
	UIKit.Label({ Text = title, Size = UDim2.new(1, -40, 0, 66), Position = UDim2.fromOffset(20, 84), Gradient = grad, StrokeThickness = 5, ZIndex = 5, Parent = panel })
	UIKit.Label({ Text = data.ReasonText or "", Size = UDim2.new(1, -40, 0, 28), Position = UDim2.fromOffset(20, 152), Font = UIKit.Theme.Fonts.Bold, ZIndex = 5, MaxTextSize = 22, Parent = panel })

	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 70), Position = UDim2.fromOffset(20, 192), ZIndex = 5, Parent = panel })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(138, 70),
		CellPadding = UDim2.fromOffset(10, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	local side = if data.YourSide == "Chess" or data.YourSide == "Checkers" then data.YourSide else data.Winner
	local stats = data.Stats and side and data.Stats[side] or {}
	stat(grid, 1, "⚔️", "Captures", stats.Bonks or 0)
	if side == "Checkers" then
		stat(grid, 2, "🔥", "Best combo", stats.BestCombo or 0)
		stat(grid, 3, "👑", "Kings made", stats.Crowns or 0)
	else
		local left = data.ArmyHP and data.ArmyHP.Chess or 0
		stat(grid, 2, "♟️", "Pieces left", left)
		stat(grid, 3, "🌟", "Promotions", stats.Promotions or 0)
	end
	stat(grid, 4, "🕐", "Rounds", data.Rounds or 0)

	if data.Rewards and (data.Rewards.Coins or data.Rewards.XP) then
		local r = data.Rewards
		local trophies = ""
		if r.Trophies and r.Trophies ~= 0 then
			trophies = string.format("     🏆 %s%d", if r.Trophies > 0 then "+" else "", r.Trophies)
		end
		local rewards = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 36), Position = UDim2.fromOffset(20, 276), Gradient = "Gold", ZIndex = 5, Parent = panel })
		countUp(rewards, "💰 +", r.Coins or 0, string.format("     ⭐ +%d XP", r.XP or 0) .. trophies)
		local extra = {}
		if r.LevelUp then
			table.insert(extra, "⭐ LEVEL UP! Lv " .. r.LevelUp)
		end
		for _, b in r.Bonuses or {} do
			table.insert(extra, b)
		end
		if #extra > 0 then
			UIKit.Label({
				Text = table.concat(extra, "   ·   "),
				Size = UDim2.new(1, -40, 0, 20),
				Position = UDim2.fromOffset(20, 314),
				Font = UIKit.Theme.Fonts.Bold,
				Color = UIKit.Colors.Gold,
				ZIndex = 5,
				MaxTextSize = 15,
				Parent = panel,
			})
		end
	end

	local row = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 62), Position = UDim2.fromOffset(20, 352), ZIndex = 5, Parent = panel })
	UIKit.List(row, 16, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	if options.OnPlayAgain then
		UIKit.Button({
			Text = options.PlayAgainText or "🔁 PLAY AGAIN",
			Size = UDim2.fromOffset(240, 62),
			Gradient = "Green",
			LayoutOrder = 1,
			ZIndex = 6,
			OnClick = options.OnPlayAgain,
			Parent = row,
		})
	end
	UIKit.Button({
		Text = if data.YourSide == "Spectator" then "👀 STOP WATCHING" else "🏠 LOBBY",
		Size = UDim2.fromOffset(220, 62),
		Gradient = "Purple",
		LayoutOrder = 2,
		ZIndex = 6,
		OnClick = options.OnLobby,
		Parent = row,
	})

	local countdown = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 20), Position = UDim2.fromOffset(20, 424), MaxTextSize = 16, Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, ZIndex = 5, Parent = panel })
	local seconds = data.ResultsSeconds or 8
	task.spawn(function()
		for s = seconds, 1, -1 do
			if not panel.Parent then
				return
			end
			countdown.Text = "Back to the lobby in " .. s .. "…"
			task.wait(1)
		end
	end)

	UIKit.Show(panel, 0.4)
end

function ResultsUI.Hide()
	if confettiConn then
		confettiConn:Disconnect()
		confettiConn = nil
	end
	if root then
		root:ClearAllChildren()
		root.Visible = false
	end
end

return ResultsUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "SettingsUI", "ModuleScript", [=[
--[[
	SettingsUI — Chess VS Checkers!
	⚙️ 🎵 მუსიკა · 🔊 ხმები · 💡 Assist (მეფის საფრთხე) · 🎥 Reduced Motion (კამერის რყევა) · 📉 Low Graphics (ეფექტები)
	ინახება სერვერზე (DataStore) და მოქმედებს მაშინვე.
]]

local UI = script.Parent
local Client = UI.Parent
local Controllers = Client:WaitForChild("Controllers")
local UIKit = require(UI.UIKit)
local ProfileController = require(Controllers:WaitForChild("ProfileController"))
local SoundController = require(Controllers:WaitForChild("SoundController"))
local EffectsController = require(Controllers:WaitForChild("EffectsController"))
local CameraController = require(Controllers:WaitForChild("CameraController"))

local SettingsUI = {}
SettingsUI.Current = { Music = 0.5, SFX = 0.8, Assist = true, ReducedMotion = false, LowGraphics = false }

local win
local rows = {}
local applied = false

function SettingsUI.Apply(s)
	SettingsUI.Current = s
	SoundController.Volume = s.SFX * 1.25
	SoundController.SetMusicVolume(s.Music)
	EffectsController.Enabled = not s.LowGraphics
	CameraController.ReducedMotion = s.ReducedMotion
end

local function save()
	SettingsUI.Apply(SettingsUI.Current)
	UIKit.Remote("SaveSettings"):FireServer(SettingsUI.Current)
end

local function refresh()
	local s = SettingsUI.Current
	for key, r in rows do
		if r.Kind == "Slider" then
			r.Label.Text = string.format("%s  %d%%", r.Title, math.floor(s[key] * 100 + 0.5))
		else
			r.Button:SetText(if s[key] then "ON" else "OFF")
			r.Button:SetGradient(if s[key] then "Green" else "Panel")
		end
	end
end

local function sliderRow(parent: Instance, key: string, title: string, order: number)
	local r = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 62), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = order, Parent = parent })
	local label = UIKit.Label({ Text = title, Size = UDim2.new(1, -200, 1, -16), Position = UDim2.fromOffset(16, 8), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	for i, delta in { -0.1, 0.1 } do
		UIKit.Button({
			Text = if delta < 0 then "−" else "+",
			Size = UDim2.fromOffset(70, 46),
			Position = UDim2.new(1, if i == 1 then -160 else -84, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Gradient = if delta < 0 then "Danger" else "Green",
			MaxTextSize = 28,
			OnClick = function()
				SettingsUI.Current[key] = math.clamp(math.floor((SettingsUI.Current[key] + delta) * 10 + 0.5) / 10, 0, 1)
				refresh()
				save()
			end,
			Parent = r,
		})
	end
	rows[key] = { Kind = "Slider", Label = label, Title = title }
end

local function toggleRow(parent: Instance, key: string, title: string, desc: string, order: number)
	local r = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 70), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = order, Parent = parent })
	UIKit.Label({ Text = title, Size = UDim2.new(1, -160, 0, 30), Position = UDim2.fromOffset(16, 6), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	UIKit.Label({ Text = desc, Size = UDim2.new(1, -160, 0, 20), Position = UDim2.fromOffset(16, 40), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, XAlign = Enum.TextXAlignment.Left, MaxTextSize = 15, Parent = r })
	local b = UIKit.Button({
		Text = "ON",
		Size = UDim2.fromOffset(110, 48),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Green",
		MaxTextSize = 22,
		OnClick = function()
			SettingsUI.Current[key] = not SettingsUI.Current[key]
			refresh()
			save()
		end,
		Parent = r,
	})
	rows[key] = { Kind = "Toggle", Button = b }
end

function SettingsUI.Init()
	win = UIKit.Window("Settings", "⚙️ SETTINGS", Vector2.new(640, 520), "Chess")
	local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = win.Content })
	UIKit.List(list, 10)
	UIKit.Padding(list, 8)
	sliderRow(list, "Music", "🎵 Music", 1)
	sliderRow(list, "SFX", "🔊 Sounds", 2)
	toggleRow(list, "Assist", "💡 Assist Mode", "Show ⚠️ when your King is in danger", 3)
	toggleRow(list, "ReducedMotion", "🎥 Reduced Motion", "No camera shake", 4)
	toggleRow(list, "LowGraphics", "📉 Low Graphics", "Fewer particles & effects (faster on old phones)", 5)
	win.OnOpen = refresh
	ProfileController.Observe(function(data)
		if not applied and data.Settings then
			applied = true
			SettingsUI.Apply(data.Settings)
			refresh()
		end
	end)
end

function SettingsUI.Open()
	win.Open()
end

return SettingsUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "ShopUI", "ModuleScript", [=[
--[[
	ShopUI — Chess VS Checkers!
	🛒 მაღაზია: სკინები (3D Preview), დაფები, BONK ეფექტები, ცეკვები, ემოციები, Boosters, ⚡ უნარები, 💳 Game Passes.
	BuildCard() — იგივე ბარათები გამოიყენება 🎒 ინვენტარშიც.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local GamePassConfig = require(Shared.Config.GamePassConfig)
local PieceFactory = require(Shared.Visual.PieceFactory)
local BoardThemes = require(Shared.Visual.BoardThemes)
local Format = require(Shared.Util.Format)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local player = Players.LocalPlayer

local ShopUI = {}

local win
local tabs
local scroll: ScrollingFrame
local currentTab = "ChessSkins"
local spinners = {} -- { { Model, Base } }

local PASS_INFO = {
	VIP = { Emoji = "👑", Lines = { "+20% Coins", "VIP Lounge & golden table", "Golden nameplate + chat tag", "Daily VIP chest" } },
	DoubleCoins = { Emoji = "💰", Lines = { "x2 Coins from everything", "Unlock skins twice as fast" } },
	EmoteParty = { Emoji = "🎉", Lines = { "8 animated party emotes", "🎺 🕺 😂 🤯 🐔 🌮 💤 🎉" } },
	RoyalSkins = { Emoji = "💎", Lines = { "Royal Bronze (chess)", "Iron Shield (checkers)", "Royal Walnut board + Golden Bonk" } },
	PartyHost = { Emoji = "🎊", Lines = { "Host Party tables", "Your own rules!", "Friends join FREE" } },
}
local PASS_ORDER = { "VIP", "DoubleCoins", "EmoteParty", "RoyalSkins", "PartyHost" }

---------------------------------------------------------------------------
-- 🖼️ Preview
---------------------------------------------------------------------------
local function viewport(parent: Instance, category: string, id: string)
	local vp = UIKit.New("ViewportFrame", {
		Name = "Preview",
		Size = UDim2.new(1, -16, 0, 108),
		Position = UDim2.fromOffset(8, 8),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(190, 190, 190),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1.5, -1),
		Parent = parent,
	})
	local cam = Instance.new("Camera")
	cam.FieldOfView = 35
	cam.Parent = vp
	vp.CurrentCamera = cam
	local holder = Instance.new("Model")
	holder.Name = "Holder"
	if category == "ChessSkins" then
		local a = PieceFactory.Build("King", id, nil)
		a:PivotTo(CFrame.new(-0.9, 0, 0))
		a.Parent = holder
		local b = PieceFactory.Build("Knight", id, nil)
		b:PivotTo(CFrame.new(1.1, 0, 0.3) * CFrame.Angles(0, math.rad(-40), 0))
		b.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 2.4, 7.5), Vector3.new(0, 1.4, 0))
	elseif category == "CheckerSkins" then
		local a = PieceFactory.Build("Dame", id, { Stack = 2 })
		a:PivotTo(CFrame.new(-0.95, 0, 0))
		a.Parent = holder
		local b = PieceFactory.Build("Man", id, nil)
		b:PivotTo(CFrame.new(1.05, 0, 0.2))
		b.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.2, 5.5), Vector3.new(0, 0.5, 0))
	elseif category == "Boards" then
		local theme = BoardThemes.Get(id)
		for x = -1, 1 do
			for z = -1, 1 do
				local p = Instance.new("Part")
				p.Size = Vector3.new(1.6, 0.3, 1.6)
				p.Anchored = true
				p.CFrame = CFrame.new(x * 1.6, 0, z * 1.6)
				local dark = (x + z) % 2 == 0
				p.Color = if dark then theme.Dark else theme.Light
				p.Material = if dark then theme.DarkMat else theme.LightMat
				p.Parent = holder
			end
		end
		local frame = Instance.new("Part")
		frame.Size = Vector3.new(5.4, 0.25, 5.4)
		frame.Anchored = true
		frame.CFrame = CFrame.new(0, -0.1, 0)
		frame.Color = theme.Frame
		frame.Material = theme.FrameMat
		frame.Parent = holder
		local glow = frame:Clone()
		glow.Size = Vector3.new(5.6, 0.1, 5.6)
		glow.CFrame = CFrame.new(0, -0.25, 0)
		glow.Color = theme.Glow
		glow.Material = Enum.Material.SmoothPlastic
		glow.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 6, 6.5), Vector3.new(0, 0, 0))
	end
	holder.Parent = vp
	table.insert(spinners, { Model = holder, Base = holder:GetPivot() })
	return vp
end

---------------------------------------------------------------------------
-- 🃏 ბარათი
---------------------------------------------------------------------------
local function rarityColor(r: string?): Color3
	local def = ShopCatalog.Rarities[r or "Common"] or ShopCatalog.Rarities.Common
	return Color3.fromHex(def.Color)
end

local function act(payload)
	local result = ProfileController.Invoke("ShopRequest", payload)
	Notifications.Toast(result.Message or "", if result.Ok then "Success" else "Error", 2.5)
	return result
end

local function promptPass(key: string)
	local def = GamePassConfig[key]
	if not def or def.Id == 0 then
		Notifications.Toast("🚧 This Game Pass isn't set up yet.", "Info", 3)
		return
	end
	MarketplaceService:PromptGamePassPurchase(player, def.Id)
end
ShopUI.PromptPass = promptPass

-- mode = "Shop" | "Inventory"
function ShopUI.BuildCard(parent: Instance, category: string, item, mode: string, order: number)
	local data = ProfileController.Get()
	local cat = ShopCatalog.GetCategory(category)
	local owned = ProfileController.Owns(category, item.Id)
	local equipped = cat and cat.Equip and data and data.Equipped[cat.Equip] == item.Id

	local card = UIKit.Panel({
		Name = item.Id,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = if equipped then Color3.new(1, 1, 1) else rarityColor(item.Rarity),
		StrokeThickness = if equipped then 4 else 3,
		LayoutOrder = order,
		Parent = parent,
	})
	if category == "ChessSkins" or category == "CheckerSkins" or category == "Boards" then
		viewport(card, category, item.Id)
	else
		UIKit.Label({ Text = item.Emoji or "⭐", Size = UDim2.new(1, -16, 0, 96), Position = UDim2.fromOffset(8, 14), Stroke = false, Parent = card })
	end
	UIKit.Label({ Text = item.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 118), MaxTextSize = 20, Parent = card })
	UIKit.Label({
		Text = string.upper(item.Rarity or "Common"),
		Size = UDim2.new(1, -12, 0, 16),
		Position = UDim2.fromOffset(6, 144),
		Font = UIKit.Theme.Fonts.Black,
		Color = rarityColor(item.Rarity),
		MaxTextSize = 13,
		Parent = card,
	})
	local info = item.Description or (item.Unlock and item.Unlock.Text) or ""
	if category == "Boosters" and data then
		info = (item.Description or "") .. "\nYou have: " .. (data.Boosters[item.Id] or 0)
	end
	if info ~= "" then
		UIKit.Label({ Text = info, Size = UDim2.new(1, -12, 0, 28), Position = UDim2.fromOffset(6, 160), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 13, Parent = card })
	end

	local btnText, grad, onClick = "", "Panel", nil
	if category == "Boosters" then
		btnText = (if item.Currency == "Gems" then "💎 " else "💰 ") .. Format.Commas(item.Price)
		grad = "Green"
		onClick = function()
			act({ Action = "Buy", Category = category, Id = item.Id })
		end
	elseif owned then
		if cat and cat.Equip then
			if equipped then
				btnText, grad = "✅ EQUIPPED", "Panel"
			else
				btnText, grad = "EQUIP", "Purple"
				onClick = function()
					act({ Action = "Equip", Category = category, Id = item.Id })
				end
			end
		else
			btnText, grad = "✅ OWNED", "Panel"
		end
	elseif item.Pass then
		btnText, grad = "🎟️ GET PASS", "Gold"
		onClick = function()
			promptPass(item.Pass)
		end
	elseif item.Unlock or not item.Price then
		btnText, grad = "🔒 LOCKED", "Panel"
	else
		local currency = item.Currency or "Coins"
		local balance = data and (if currency == "Gems" then data.Gems else data.Coins) or 0
		btnText = (if currency == "Gems" then "💎 " else "💰 ") .. Format.Commas(item.Price)
		grad = if balance >= item.Price then "Green" else "Danger"
		onClick = function()
			act({ Action = "Buy", Category = category, Id = item.Id })
		end
	end
	if mode == "Inventory" and not owned and category ~= "Boosters" then
		return card
	end
	local b = UIKit.Button({
		Text = btnText,
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -44),
		Gradient = grad,
		MaxTextSize = 18,
		OnClick = onClick,
		Parent = card,
	})
	if not onClick then
		b:SetEnabled(false)
	end
	return card
end

---------------------------------------------------------------------------
-- 🛍️ გვერდები
---------------------------------------------------------------------------
local function clear()
	table.clear(spinners)
	for _, c in scroll:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function abilityCard(def, id: string, order: number)
	local owned = ProfileController.Owns("Abilities", id)
	local data = ProfileController.Get()
	local card = UIKit.Panel({
		Name = id,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = if def.Ultimate then UIKit.Colors.Gold else UIKit.Colors[def.Side],
		LayoutOrder = order,
		Parent = scroll,
	})
	UIKit.Label({ Text = def.Icon, Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 10), Stroke = false, Parent = card })
	UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 84), MaxTextSize = 20, Parent = card })
	UIKit.Label({ Text = (if def.Side == "Chess" then "👑 " else "") .. def.Type .. " · ⚡" .. def.Cost .. (if def.Ultimate then " · ULT" else ""), Size = UDim2.new(1, -12, 0, 16), Position = UDim2.fromOffset(6, 110), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.Energy, MaxTextSize = 13, Parent = card })
	UIKit.Label({ Text = def.Description, Size = UDim2.new(1, -12, 0, 50), Position = UDim2.fromOffset(6, 128), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 13, Parent = card })
	local text, grad, onClick = "✅ UNLOCKED", "Panel", nil
	if not owned then
		local enough = data and data.Coins >= def.Unlock.Coins
		text = string.format("💰 %s  (or Lv %d)", Format.Commas(def.Unlock.Coins), def.Unlock.Level)
		grad = if enough then "Green" else "Danger"
		onClick = function()
			local r = ProfileController.Invoke("ShopRequest", { Action = "BuyAbility", Id = id })
			Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 2.5)
		end
	end
	local b = UIKit.Button({ Text = text, Size = UDim2.new(1, -20, 0, 36), Position = UDim2.new(0, 10, 1, -44), Gradient = grad, MaxTextSize = 15, OnClick = onClick, Parent = card })
	if not onClick then
		b:SetEnabled(false)
	end
end

local function passCard(key: string, order: number)
	local def = GamePassConfig[key]
	local info = PASS_INFO[key]
	local owned = ProfileController.HasPass(key)
	local card = UIKit.Panel({
		Name = key,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = "Purple",
		StrokeColor = UIKit.Colors.Gold,
		LayoutOrder = order,
		Parent = scroll,
	})
	UIKit.Label({ Text = info.Emoji, Size = UDim2.new(1, 0, 0, 60), Position = UDim2.fromOffset(0, 8), Stroke = false, Parent = card })
	UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 70), Gradient = "Gold", MaxTextSize = 21, Parent = card })
	UIKit.Label({ Text = "• " .. table.concat(info.Lines, "\n• "), Size = UDim2.new(1, -16, 0, 80), Position = UDim2.fromOffset(8, 98), Font = UIKit.Theme.Fonts.Bold, XAlign = Enum.TextXAlignment.Left, MaxTextSize = 13, Parent = card })
	local b = UIKit.Button({
		Text = if owned then "✅ OWNED" else ("R$ " .. def.Price),
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -44),
		Gradient = if owned then "Panel" else "Green",
		MaxTextSize = 18,
		OnClick = if owned then nil else function()
			promptPass(key)
		end,
		Parent = card,
	})
	if owned then
		b:SetEnabled(false)
	end
end

local function render()
	if not win or not win.IsOpen() then
		return
	end
	clear()
	if currentTab == "Passes" then
		for i, key in PASS_ORDER do
			passCard(key, i)
		end
	elseif currentTab == "Abilities" then
		local i = 0
		for _, side in { "Chess", "Checkers" } do
			for id, def in AbilityConfig.Abilities do
				if def.Side == side and def.Unlock then
					i += 1
					abilityCard(def, id, i + (if def.Ultimate then 50 else 0) + (if side == "Checkers" then 100 else 0))
				end
			end
		end
	else
		for i, item in ShopCatalog.Items[currentTab] or {} do
			ShopUI.BuildCard(scroll, currentTab, item, "Shop", i)
		end
	end
end

function ShopUI.Init()
	win = UIKit.Window("Shop", "🛒 SHOP", Vector2.new(960, 600), "Gold")
	local tabDefs = {}
	for _, c in ShopCatalog.Categories do
		if c.Id ~= "Titles" then
			table.insert(tabDefs, { Id = c.Id, Text = c.Icon .. " " .. c.Name })
		end
	end
	table.insert(tabDefs, { Id = "Passes", Text = "💳 Passes" })
	tabs = UIKit.Tabs(win.Content, tabDefs, function(id)
		currentTab = id
		render()
	end, 158)
	scroll = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -62), UDim2.fromOffset(0, 60))
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(176, 232),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = scroll,
	})
	UIKit.Padding(scroll, 6)
	win.OnOpen = function()
		tabs.Select(currentTab)
	end
	ProfileController.Changed:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
	RunService.RenderStepped:Connect(function()
		if not win.IsOpen() then
			return
		end
		local angle = os.clock() * 0.8
		for _, s in spinners do
			if s.Model.Parent then
				s.Model:PivotTo(s.Base * CFrame.Angles(0, angle, 0))
			end
		end
	end)
end

function ShopUI.Open(tab: string?)
	if tab then
		currentTab = tab
	end
	win.Open()
end

function ShopUI.Close()
	win.Close()
end

-- სხვა მოდულებისთვის (InventoryUI)
ShopUI.Viewport = viewport
ShopUI.Spinners = spinners

return ShopUI
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "UIKit", "ModuleScript", [=[
--[[
	UIKit — Chess VS Checkers!
	UI-ს „აგურები“: ScreenGui, პანელები, ღილაკები (hover / press ანიმაციით და ხმით), ტექსტები, გრადიენტები.
	ყველა ეკრანი კოდით იქმნება — StarterGui ცარიელია.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UITheme = require(Shared.Config.UITheme)

local player = Players.LocalPlayer

local UIKit = {}
UIKit.Theme = UITheme
UIKit.Colors = UITheme.Colors

---------------------------------------------------------------------------
-- ხმა
---------------------------------------------------------------------------
local soundController = nil
function UIKit.PlaySound(name: string)
	if not soundController then
		local ok, module = pcall(function()
			return require(script.Parent.Parent:WaitForChild("Controllers"):WaitForChild("SoundController"))
		end)
		if not ok then
			return
		end
		soundController = module
	end
	soundController.Play(name)
end

---------------------------------------------------------------------------
-- ზოგადი
---------------------------------------------------------------------------
function UIKit.New(className: string, props, children)
	local inst = Instance.new(className)
	local parent = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function UIKit.Corner(parent: Instance, radius: UDim?)
	return UIKit.New("UICorner", { CornerRadius = radius or UITheme.Corner, Parent = parent })
end

function UIKit.Stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?)
	return UIKit.New("UIStroke", {
		Color = color or UITheme.Colors.Stroke,
		Thickness = thickness or 2,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function UIKit.TextStroke(parent: Instance, thickness: number?)
	return UIKit.New("UIStroke", {
		Color = UITheme.Colors.Outline,
		Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function UIKit.Gradient(parent: Instance, key: string | { Color3 }, rotation: number?)
	local colors = if type(key) == "string" then UITheme.Gradients[key] else key
	return UIKit.New("UIGradient", {
		Color = ColorSequence.new(colors[1], colors[2]),
		Rotation = rotation or 90,
		Parent = parent,
	})
end

function UIKit.Padding(parent: Instance, px: number)
	return UIKit.New("UIPadding", {
		PaddingTop = UDim.new(0, px),
		PaddingBottom = UDim.new(0, px),
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		Parent = parent,
	})
end

function UIKit.List(parent: Instance, padding: number?, direction: Enum.FillDirection?, hAlign: Enum.HorizontalAlignment?, vAlign: Enum.VerticalAlignment?)
	return UIKit.New("UIListLayout", {
		Padding = UDim.new(0, padding or 8),
		FillDirection = direction or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Center,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

---------------------------------------------------------------------------
-- ScreenGui (მობილურზე ავტომატური მასშტაბი)
---------------------------------------------------------------------------
local screens = {}
function UIKit.GetScreen(name: string, displayOrder: number?)
	if screens[name] and screens[name].Parent then
		return screens[name]
	end
	local gui = UIKit.New("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		-- HUD-ები Roblox-ის ზედა ზოლის ქვემოთ იწყება (მენიუ/ჩატის ღილაკები პროფილს აღარ ფარავს)
		IgnoreGuiInset = not (name == "HUD" or name == "MatchHUD"),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder or 1,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local scale = UIKit.New("UIScale", { Name = "AutoScale", Parent = gui })
	local function update()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		scale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.55, 1.25)
	end
	update()
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	end
	screens[name] = gui
	return gui
end

---------------------------------------------------------------------------
-- ტექსტი
---------------------------------------------------------------------------
function UIKit.Label(props)
	local l = UIKit.New("TextLabel", {
		Name = props.Name or "Label",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 0, 0, 30),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Font = props.Font or UITheme.Fonts.Title,
		Text = props.Text or "",
		TextColor3 = props.Color or UITheme.Colors.Text,
		TextScaled = props.TextSize == nil,
		TextSize = props.TextSize or 14,
		TextWrapped = true,
		TextXAlignment = props.XAlign or Enum.TextXAlignment.Center,
		TextYAlignment = props.YAlign or Enum.TextYAlignment.Center,
		RichText = props.Rich or false,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Parent = props.Parent,
	})
	if props.Stroke ~= false then
		UIKit.TextStroke(l, props.StrokeThickness or 2)
	end
	if props.Gradient then
		UIKit.Gradient(l, props.Gradient)
	end
	if props.MaxTextSize then
		UIKit.New("UITextSizeConstraint", { MaxTextSize = props.MaxTextSize, Parent = l })
	end
	return l
end

---------------------------------------------------------------------------
-- პანელი
---------------------------------------------------------------------------
function UIKit.Panel(props)
	local f = UIKit.New("Frame", {
		Name = props.Name or "Panel",
		Size = props.Size or UDim2.fromOffset(400, 300),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = props.Color or Color3.new(1, 1, 1),
		BackgroundTransparency = props.Transparency or 0,
		Visible = props.Visible ~= false,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Parent = props.Parent,
	})
	UIKit.Corner(f, props.Corner)
	if props.Gradient ~= false then
		UIKit.Gradient(f, props.Gradient or "Panel")
	end
	if props.Stroke ~= false then
		UIKit.Stroke(f, props.StrokeColor or UITheme.Colors.Stroke, props.StrokeThickness or 3)
	end
	return f
end

---------------------------------------------------------------------------
-- ღილაკი
---------------------------------------------------------------------------
function UIKit.Button(props)
	local b = UIKit.New("TextButton", {
		Name = props.Name or "Button",
		Size = props.Size or UDim2.fromOffset(200, 56),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		BackgroundColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false,
		Text = "",
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Visible = props.Visible ~= false,
		Parent = props.Parent,
	})
	UIKit.Corner(b, props.Corner or UITheme.SmallCorner)
	local grad = UIKit.Gradient(b, props.Gradient or "Gold")
	local stroke = UIKit.Stroke(b, UITheme.Colors.Outline, props.StrokeThickness or 3)
	local scale = UIKit.New("UIScale", { Parent = b })

	-- ქვედა „3D“ ჩრდილი
	local shadow = UIKit.New("Frame", {
		Name = "Shadow",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromOffset(0, 5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		ZIndex = (props.ZIndex or 1) - 1,
		Parent = b,
	})
	UIKit.Corner(shadow, props.Corner or UITheme.SmallCorner)

	local label = UIKit.Label({
		Name = "Text",
		Text = props.Text or "Button",
		Size = UDim2.new(1, -16, 1, -10),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = props.Font or UITheme.Fonts.Title,
		Color = props.TextColor or UITheme.Colors.Text,
		ZIndex = (props.ZIndex or 1) + 1,
		StrokeThickness = 2,
		MaxTextSize = props.MaxTextSize or 30,
		Rich = props.Rich,
		Parent = b,
	})

	local enabled = true
	local function tweenScale(s)
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = s }):Play()
	end
	b.MouseEnter:Connect(function()
		if enabled then
			tweenScale(1.06)
			UIKit.PlaySound("UIHover")
		end
	end)
	b.MouseLeave:Connect(function()
		tweenScale(1)
	end)
	b.MouseButton1Down:Connect(function()
		if enabled then
			tweenScale(0.94)
		end
	end)
	b.MouseButton1Up:Connect(function()
		tweenScale(1.06)
	end)
	b.Activated:Connect(function()
		if not enabled then
			return
		end
		UIKit.PlaySound("UIClick")
		if props.OnClick then
			task.spawn(props.OnClick)
		end
	end)

	local api = {}
	api.Instance = b
	api.Label = label
	function api.SetText(_, text: string)
		label.Text = text
	end
	function api.SetGradient(_, key)
		local colors = if type(key) == "string" then UITheme.Gradients[key] else key
		grad.Color = ColorSequence.new(colors[1], colors[2])
	end
	function api.SetEnabled(_, on: boolean)
		enabled = on
		b.BackgroundTransparency = if on then 0 else 0.45
		label.TextTransparency = if on then 0 else 0.4
		stroke.Transparency = if on then 0 else 0.5
	end
	function api.SetSelected(_, on: boolean)
		stroke.Color = if on then Color3.new(1, 1, 1) else UITheme.Colors.Outline
		stroke.Thickness = if on then 4 else (props.StrokeThickness or 3)
	end
	return api
end

-- პატარა მრგვალი "X" ღილაკი
function UIKit.CloseButton(parent: Instance, onClick)
	local btn = UIKit.Button({
		Name = "Close",
		Text = "✖",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, 10, 0, -10),
		AnchorPoint = Vector2.new(1, 0),
		Gradient = "Danger",
		Corner = UDim.new(1, 0),
		ZIndex = 20,
		OnClick = onClick,
		Parent = parent,
	})
	return btn
end

---------------------------------------------------------------------------
-- გამოჩენა / დამალვა ანიმაციით
---------------------------------------------------------------------------
function UIKit.Show(frame: GuiObject, from: number?)
	local scale = frame:FindFirstChild("PopScale") or UIKit.New("UIScale", { Name = "PopScale", Parent = frame })
	frame.Visible = true
	scale.Scale = from or 0.7
	TweenService:Create(scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

function UIKit.Hide(frame: GuiObject)
	local scale = frame:FindFirstChild("PopScale") or UIKit.New("UIScale", { Name = "PopScale", Parent = frame })
	local tween = TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.75 })
	tween:Play()
	tween.Completed:Once(function()
		if scale.Scale <= 0.8 then
			frame.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- ავატარი
---------------------------------------------------------------------------
local thumbCache = {}
function UIKit.Headshot(userId: number): string
	if userId <= 0 then
		return ""
	end
	if thumbCache[userId] then
		return thumbCache[userId]
	end
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok then
		thumbCache[userId] = content
		return content
	end
	return ""
end

---------------------------------------------------------------------------
-- ⬜ ფანჯარა (მაღაზია, ინვენტარი, Quests...) — ერთდროულად მხოლოდ ერთი ღიაა
---------------------------------------------------------------------------
local openWindow = nil

function UIKit.Window(name: string, title: string, size: Vector2, gradient: string?)
	local screen = UIKit.GetScreen("Windows", 30)
	local frame = UIKit.Panel({
		Name = name,
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = UDim2.fromScale(0.5, 0.52),
		StrokeColor = UITheme.Colors.Gold,
		StrokeThickness = 4,
		Visible = false,
		Parent = screen,
	})
	UIKit.Label({
		Name = "Title",
		Text = title,
		Size = UDim2.new(1, -120, 0, 54),
		Position = UDim2.new(0.5, 0, 0, -28),
		AnchorPoint = Vector2.new(0.5, 0),
		Gradient = gradient or "Gold",
		StrokeThickness = 4,
		ZIndex = 5,
		Parent = frame,
	})
	local content = UIKit.New("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -30, 1, -50),
		Position = UDim2.fromOffset(15, 36),
		Parent = frame,
	})
	local win = { Frame = frame, Content = content }
	function win.Open()
		if openWindow and openWindow ~= win then
			openWindow.Close()
		end
		openWindow = win
		if not frame.Visible then
			UIKit.Show(frame)
		end
		if win.OnOpen then
			task.spawn(win.OnOpen)
		end
	end
	function win.Close()
		if openWindow == win then
			openWindow = nil
		end
		if frame.Visible then
			UIKit.Hide(frame)
		end
		if win.OnClose then
			task.spawn(win.OnClose)
		end
	end
	function win.Toggle()
		if frame.Visible then
			win.Close()
		else
			win.Open()
		end
	end
	function win.IsOpen(): boolean
		return frame.Visible
	end
	UIKit.CloseButton(frame, win.Close)
	return win
end

function UIKit.CloseAllWindows()
	if openWindow then
		openWindow.Close()
	end
end

-- ჩანართების რიგი: tabs = { { Id, Text } }, onSelect(id)
function UIKit.Tabs(parent: Instance, tabs, onSelect, width: number?)
	local row = UIKit.New("ScrollingFrame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Parent = parent,
	})
	UIKit.List(row, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local buttons = {}
	local api = {}
	function api.Select(id)
		for tid, b in buttons do
			b:SetSelected(tid == id)
			b:SetGradient(if tid == id then "Gold" else "Panel")
		end
		onSelect(id)
	end
	for i, t in tabs do
		buttons[t.Id] = UIKit.Button({
			Name = t.Id,
			Text = t.Text,
			Size = UDim2.fromOffset(width or 150, 44),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 18,
			OnClick = function()
				api.Select(t.Id)
			end,
			Parent = row,
		})
	end
	api.Row = row
	return api
end

function UIKit.Scroll(parent: Instance, size: UDim2, position: UDim2?)
	return UIKit.New("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Size = size,
		Position = position or UDim2.new(),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = UITheme.Colors.Gold,
		Parent = parent,
	})
end

function UIKit.IsMobile(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function UIKit.Remote(name: string)
	return Shared:WaitForChild("Remotes"):WaitForChild(name)
end

return UIKit
]=])
put(game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"), {"Client", "UI"}, "WelcomeUI", "ModuleScript", [=[
--[[
	WelcomeUI — Chess VS Checkers!
	🎓 პირველი შესვლისას: 4 მოკლე სლაიდი (როგორ ვითამაშოთ) → „PLAY TUTORIAL MATCH“ (⚙️ NOVA) → +100 💰.
]]

local TweenService = game:GetService("TweenService")

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local WelcomeUI = {}

local SLIDES = {
	{ Emoji = "♟️", Title = "WELCOME TO CHESS VS CHECKERS!", Text = "Two armies. One board. Pick a side:\nWHITE (Chess) — 16 classic pieces.\nBLACK (Checkers) — 24 discs that move two at a time!" },
	{ Emoji = "🖱️♟️", Title = "HOW TO MOVE", Text = "Click your piece → dark dots show where it can go. A red frame means you can capture.\nChess moves like normal chess. Checkers step diagonally and capture by jumping." },
	{ Emoji = "⚫⭐", Title = "CHECKERS TRICKS", Text = "Checkers move 2 discs every turn.\nRace to the far row — the first disc that breaks through wins!" },
	{ Emoji = "🏆🎁", Title = "HOW TO WIN", Text = "Chess wins by capturing ALL the checkers.\nCheckers win by getting one disc to the far row — or by capturing the King!\nWin matches to level up your Season Pass!" },
}

local frame: Frame
local index = 1
local emojiLabel, titleLabel, textLabel, nextButton, dots

local function show()
	local s = SLIDES[index]
	emojiLabel.Text = s.Emoji
	titleLabel.Text = s.Title
	textLabel.Text = s.Text
	nextButton:SetText(if index == #SLIDES then "▶ PLAY TUTORIAL MATCH" else "NEXT ▶")
	for i, d in dots do
		d.BackgroundColor3 = if i == index then UIKit.Colors.Gold else Color3.fromRGB(70, 70, 70)
	end
	local s2 = emojiLabel:FindFirstChild("Pop") or UIKit.New("UIScale", { Name = "Pop", Parent = emojiLabel })
	s2.Scale = 0.5
	TweenService:Create(s2, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function finish(play: boolean)
	UIKit.Hide(frame)
	task.spawn(function()
		ProfileController.Invoke("CompleteTutorial")
	end)
	if play then
		UIKit.Remote("BotMatchRequest"):FireServer({ Level = "Easy", Side = "Random", FromQueue = false })
	end
end

function WelcomeUI.Init()
	local screen = UIKit.GetScreen("Welcome", 45)
	frame = UIKit.Panel({ Name = "Welcome", Size = UDim2.fromOffset(780, 500), StrokeColor = UIKit.Colors.Gold, StrokeThickness = 5, Visible = false, Parent = screen })
	emojiLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 100), Position = UDim2.fromOffset(0, 20), Stroke = false, Parent = frame })
	titleLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 50), Position = UDim2.fromOffset(20, 128), Gradient = "Gold", StrokeThickness = 4, Parent = frame })
	textLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -60, 0, 150), Position = UDim2.fromOffset(30, 186), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 24, Parent = frame })
	local dotRow = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 346), Parent = frame })
	UIKit.List(dotRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	dots = {}
	for i = 1, #SLIDES do
		local d = UIKit.New("Frame", { Size = UDim2.fromOffset(14, 14), LayoutOrder = i, Parent = dotRow })
		UIKit.Corner(d, UDim.new(1, 0))
		dots[i] = d
	end
	nextButton = UIKit.Button({
		Text = "NEXT ▶",
		Size = UDim2.fromOffset(380, 70),
		Position = UDim2.new(0.5, 0, 1, -22),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 30,
		OnClick = function()
			if index < #SLIDES then
				index += 1
				show()
			else
				finish(true)
			end
		end,
		Parent = frame,
	})
	UIKit.Button({
		Text = "Skip",
		Size = UDim2.fromOffset(90, 36),
		Position = UDim2.new(1, -16, 0, 16),
		AnchorPoint = Vector2.new(1, 0),
		Gradient = "Panel",
		MaxTextSize = 18,
		OnClick = function()
			finish(false)
		end,
		Parent = frame,
	})

	local shown = false
	ProfileController.Observe(function(data)
		if not shown and data.TutorialDone == false then
			shown = true
			index = 1
			show()
			task.delay(1.5, function()
				UIKit.Show(frame)
			end)
		end
	end)
end

function WelcomeUI.Open()
	index = 1
	show()
	UIKit.Show(frame)
end

return WelcomeUI
]=])
pcall(function()
	game:GetService("Lighting").Technology = Enum.Technology.Future
end)
local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
if remotes and not remotes:FindFirstChild("Remotes") then
	local f = Instance.new("Folder")
	f.Name = "Remotes"
	f.Parent = remotes
end
CHS:SetWaypoint("CvC install done")
print("✅ Chess VS Checkers! v3.2.0 — ALL installed (" .. count .. " scripts)")
