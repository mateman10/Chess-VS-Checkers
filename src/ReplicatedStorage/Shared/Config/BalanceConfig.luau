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
