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
