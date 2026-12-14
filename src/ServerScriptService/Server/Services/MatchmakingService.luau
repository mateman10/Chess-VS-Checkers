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
