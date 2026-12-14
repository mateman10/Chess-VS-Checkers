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
