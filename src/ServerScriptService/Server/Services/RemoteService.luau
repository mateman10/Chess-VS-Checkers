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
