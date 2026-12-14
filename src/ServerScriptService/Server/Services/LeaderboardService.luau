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
