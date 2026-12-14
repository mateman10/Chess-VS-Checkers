--[[
	Chess VS Checkers! — Explorer-ის სტრუქტურის ავტომატური შექმნა (ეტაპი 1)

	როგორ გამოვიყენო:
	  1. გახსენი Roblox Studio → შენი თამაში (Baseplate შაბლონიც კარგია).
	  2. ზედა მენიუ: View → ჩართე "Command Bar" (ქვემოთ გამოჩნდება გრძელი ველი).
	  3. ეს მთლიანი ფაილი დააკოპირე (Ctrl+A, Ctrl+C) → ჩასვი Command Bar-ში (Ctrl+V) → Enter.
	  4. Output ფანჯარაში (View → Output) დაიწერება: "✅ Chess VS Checkers! — სტრუქტურა მზადაა".
	  5. File → Save (ან Publish to Roblox).

	უსაფრთხოა რამდენჯერმე გაშვება: უკვე არსებულ ფაილებს არ ეხება (შენს კოდს არ წაშლის).
]]

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local created, skipped = 0, 0

local function folder(parent, name)
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	created += 1
	return f
end

local function placeholder(name, stage, description)
	return table.concat({
		"--[[",
		"\t" .. name .. " — Chess VS Checkers!",
		"\t" .. description,
		"\tშეივსება ეტაპი " .. stage .. "-ში.",
		"]]",
		"",
		"local " .. name .. " = {}",
		"",
		"return " .. name,
		"",
	}, "\n")
end

local function makeScript(parent, name, className, source)
	local existing = parent:FindFirstChild(name)
	if existing then
		skipped += 1
		return existing
	end
	local s = Instance.new(className)
	s.Name = name
	s.Source = source
	s.Parent = parent
	created += 1
	return s
end

local function module(parent, name, stage, description)
	return makeScript(parent, name, "ModuleScript", placeholder(name, stage, description))
end

ChangeHistoryService:SetWaypoint("CvC Setup: before")

---------------------------------------------------------------------------
-- ReplicatedStorage
---------------------------------------------------------------------------
local Shared = folder(ReplicatedStorage, "Shared")

local Config = folder(Shared, "Config")
module(Config, "GameConfig", 2, "ზოგადი პარამეტრები (სახელი, ვერსია, რეჟიმები).")
module(Config, "BalanceConfig", 3, "ბალანსის ყველა რიცხვი (ენერგია, HP, Collapse რაუნდები).")
module(Config, "PieceConfig", 3, "ფიგურები: HP, სვლის ტიპი, ქულები.")
module(Config, "AbilityConfig", 3, "ჭადრაკისა და შაშის უნარები.")
module(Config, "TileConfig", 3, "მაგიური უჯრები და 12 სიმეტრიული შაბლონი.")
module(Config, "BotConfig", 2, "ბოტის 4 დონე: Chick, Foxy, Owl, Dragon Brain.")
module(Config, "EconomyConfig", 4, "ჯილდოები, დონეები, Daily.")
module(Config, "ShopCatalog", 4, "მაღაზიის ყველა ნივთი და ფასი.")
module(Config, "CodesConfig", 4, "პრომო კოდები.")
module(Config, "QuestConfig", 4, "Daily / Weekly Quests.")
module(Config, "SoundConfig", 3, "ხმების ID-ები.")
module(Config, "UITheme", 4, "UI ფერები, შრიფტები, ზომები.")

makeScript(Config, "GamePassConfig", "ModuleScript", table.concat({
	"--[[",
	"\tGamePassConfig — Chess VS Checkers!",
	"\t⚠️ აქ ჩასვი შენი Game Pass-ების ID-ები (0-ის ნაცვლად).",
	"\tID-ს იპოვი: create.roblox.com → Creations → თამაში → Monetization → Passes → ⋯ → Copy Asset ID",
	"]]",
	"",
	"local GamePassConfig = {",
	"\tVIP         = { Id = 0, Name = \"VIP Club\",         Price = 99 },",
	"\tDoubleCoins = { Id = 0, Name = \"Double Coins\",     Price = 79 },",
	"\tEmoteParty  = { Id = 0, Name = \"Emote Party\",      Price = 49 },",
	"\tRoyalSkins  = { Id = 0, Name = \"Royal Skins Pack\", Price = 69 },",
	"\tPartyHost   = { Id = 0, Name = \"Party Host\",       Price = 59 },",
	"}",
	"",
	"return GamePassConfig",
	"",
}, "\n"))

local Rules = folder(Shared, "Rules")
module(Rules, "BoardState", 3, "დაფის მდგომარეობა (ფიგურები, უჯრები, ენერგია).")
module(Rules, "MoveGenerator", 3, "ლეგალური სვლების გენერაცია.")
module(Rules, "RulesEngine", 3, "სვლის / უნარის შესრულება და მოგების შემოწმება.")

local Visual = folder(Shared, "Visual")
module(Visual, "PieceFactory", 3, "3D ფიგურების აწყობა Part-ებიდან სკინების მიხედვით.")
module(Visual, "BoardThemes", 3, "დაფის თემები.")

local Util = folder(Shared, "Util")
module(Util, "Signal", 2, "მარტივი Signal კლასი.")
module(Util, "TweenUtil", 2, "TweenService დამხმარეები.")
module(Util, "Format", 2, "რიცხვების და დროის ფორმატირება.")

folder(Shared, "Remotes")

---------------------------------------------------------------------------
-- ServerScriptService
---------------------------------------------------------------------------
local Server = folder(ServerScriptService, "Server")
makeScript(Server, "Main", "Script", table.concat({
	"--[[",
	"\tMain — Chess VS Checkers! სერვერის გამშვები.",
	"\tშეივსება ეტაპი 2-ში.",
	"]]",
	"",
	"print(\"♟️ Chess VS Checkers! server ready (Stage 1 placeholder)\")",
	"",
}, "\n"))

local Services = folder(Server, "Services")
module(Services, "RemoteService", 2, "RemoteEvent / RemoteFunction-ების შექმნა.")
module(Services, "DataService", 4, "DataStoreService: შენახვა / ჩატვირთვა pcall-ით.")
module(Services, "EconomyService", 4, "Coins, Gems, XP, დონეები.")
module(Services, "LightingService", 2, "Lighting, Atmosphere, Bloom, SunRays.")
module(Services, "LobbyBuilder", 2, "3D ლობის აწყობა კოდით.")
module(Services, "TableService", 2, "სათამაშო მაგიდები და სკამები.")
module(Services, "MatchmakingService", 2, "Quick Match რიგი.")
module(Services, "MatchService", 3, "მატჩის მართვა (სერვერი = მსაჯი).")
module(Services, "BotService", 2, "AI ბოტი (4 დონე).")
module(Services, "ShopService", 4, "მაღაზია: ყიდვა / აღჭურვა.")
module(Services, "GamePassService", 4, "MarketplaceService: Game Pass-ები.")
module(Services, "QuestService", 4, "Quests.")
module(Services, "DailyRewardService", 4, "ყოველდღიური ჯილდოები.")
module(Services, "CodesService", 4, "კოდების გააქტიურება.")
module(Services, "FactionService", 4, "Faction War (Team Chess vs Team Checkers).")
module(Services, "LeaderboardService", 4, "ლიდერბორდები.")
module(Services, "BalanceStatsService", 3, "ბალანსის სტატისტიკა.")

---------------------------------------------------------------------------
-- StarterPlayer
---------------------------------------------------------------------------
local StarterPlayerScripts = StarterPlayer:FindFirstChildOfClass("StarterPlayerScripts")
local Client = folder(StarterPlayerScripts, "Client")
makeScript(Client, "ClientMain", "LocalScript", table.concat({
	"--[[",
	"\tClientMain — Chess VS Checkers! კლიენტის გამშვები.",
	"\tშეივსება ეტაპი 2-ში.",
	"]]",
	"",
	"print(\"♟️ Chess VS Checkers! client ready (Stage 1 placeholder)\")",
	"",
}, "\n"))

local Controllers = folder(Client, "Controllers")
module(Controllers, "CameraController", 2, "კამერა: ლობი, Cinematic Intro, სათამაშო ხედი.")
module(Controllers, "BoardRenderer", 3, "3D დაფა და ფიგურები კლიენტზე.")
module(Controllers, "InputController", 3, "მაუსი / თითი: ფიგურის არჩევა და სვლა.")
module(Controllers, "EffectsController", 3, "ნაწილაკები, BONK, CRACK, კონფეტი.")
module(Controllers, "SoundController", 3, "ხმები და მუსიკა.")
module(Controllers, "LobbyController", 2, "პორტალები, მაგიდები, Bot Arena.")

local UI = folder(Client, "UI")
module(UI, "UIKit", 4, "ღილაკები, პანელები, ანიმაციები.")
module(UI, "HUD", 4, "Top Bar და მენიუ.")
module(UI, "PlayMenu", 2, "Quick Match / Vs Bot / Party.")
module(UI, "MatchHUD", 3, "მატჩის ეკრანი: HP, ენერგია, ტაიმერი, უნარები.")
module(UI, "ShopUI", 4, "მაღაზია.")
module(UI, "InventoryUI", 4, "ინვენტარი.")
module(UI, "QuestsUI", 4, "Quests.")
module(UI, "DailyRewardUI", 4, "Daily ჯილდოები.")
module(UI, "CodesUI", 4, "კოდები.")
module(UI, "SettingsUI", 4, "პარამეტრები.")
module(UI, "ResultsUI", 3, "მოგება / წაგება / ფრე.")
module(UI, "Notifications", 2, "Toast შეტყობინებები.")

ChangeHistoryService:SetWaypoint("CvC Setup: after")

print(string.format("✅ Chess VS Checkers! — სტრუქტურა მზადაა (შეიქმნა: %d, უკვე არსებობდა: %d)", created, skipped))
