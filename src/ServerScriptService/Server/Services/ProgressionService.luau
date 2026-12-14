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
