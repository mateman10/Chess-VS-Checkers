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
