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
