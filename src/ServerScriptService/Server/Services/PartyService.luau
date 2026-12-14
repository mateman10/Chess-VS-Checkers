--[[
	PartyService — Chess VS Checkers!
	🎉 Party Mode: მოთამაშე „Party Host“ Game Pass-ით ქმნის მაგიდას საკუთარი წესებით:
	  ⏱️ ტაიმერი (15/30/60) · ❓ Mystery Box-ები · ⚡ საწყისი ენერგია (2–5) · 💥 Collapse On/Off
	სხვები უერთდებიან უფასოდ (▶ PLAY → 🎉 PARTY → JOIN).
	PartyRequest: { Action = "Create", Rules, Side } | { Action = "Cancel" } | { Action = "Join", HostUserId }
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local GamePassService = require(Services.GamePassService)
local MatchmakingService = require(Services.MatchmakingService)

local PartyService = {}

local parties = {} -- [host] = { Host, Rules, Side, Created }
local MatchService = nil

local function listPayload()
	local list = {}
	for host, p in parties do
		table.insert(list, {
			HostUserId = host.UserId,
			HostName = host.DisplayName,
			Rules = p.Rules,
			Side = p.Side,
			Created = p.Created,
		})
	end
	table.sort(list, function(a, b)
		return a.Created < b.Created
	end)
	return { Parties = list }
end

local function broadcast()
	RemoteService.Get("PartyList"):FireAllClients(listPayload())
end

local function contains(list, v): boolean
	for _, x in list do
		if x == v then
			return true
		end
	end
	return false
end

local function cleanRules(r)
	r = if type(r) == "table" then r else {}
	local turnTime = tonumber(r.TurnTime)
	local energy = tonumber(r.StartEnergy)
	return {
		TurnTime = if turnTime and contains(GameConfig.Party.TurnTimes, turnTime) then turnTime else 30,
		Mystery = r.Mystery ~= false,
		StartEnergy = if energy and contains(GameConfig.Party.StartEnergies, energy) then energy else 2,
		Collapse = r.Collapse ~= false,
	}
end

local function cancel(host: Player, silent: boolean?)
	if parties[host] then
		parties[host] = nil
		broadcast()
		if not silent then
			RemoteService.Notify(host, "🎉 Party closed.", "Info", 2)
		end
	end
end

function PartyService.Init(deps)
	MatchService = deps.MatchService

	RemoteService.Get("PartyRequest").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Party", 0.8) then
			return
		end
		if payload.Action == "Create" then
			if not GamePassService.Owns(player, "PartyHost") then
				RemoteService.Notify(player, "🎊 You need the Party Host pass to host a party!", "Error", 3)
				return
			end
			if MatchService.IsInMatch(player) then
				RemoteService.Notify(player, "Finish your match first!", "Error")
				return
			end
			local count = 0
			for _ in parties do
				count += 1
			end
			if not parties[player] and count >= GameConfig.Party.MaxOpenParties then
				RemoteService.Notify(player, "Too many open parties — try again soon!", "Error")
				return
			end
			local side = payload.Side
			if side ~= "Chess" and side ~= "Checkers" then
				side = "Any"
			end
			MatchmakingService.Leave(player, true)
			parties[player] = { Host = player, Rules = cleanRules(payload.Rules), Side = side, Created = os.clock() }
			broadcast()
			RemoteService.Notify(player, "🎉 Your party is open! Waiting for someone to join…", "Success", 4)
		elseif payload.Action == "Cancel" then
			cancel(player)
		elseif payload.Action == "Join" then
			local hostId = tonumber(payload.HostUserId)
			local host = hostId and Players:GetPlayerByUserId(hostId)
			local party = host and parties[host]
			if not party or host == player then
				RemoteService.Notify(player, "This party is no longer open.", "Error")
				broadcast()
				return
			end
			if MatchService.IsInMatch(player) or MatchService.IsInMatch(host) then
				RemoteService.Notify(player, "Can't join right now!", "Error")
				return
			end
			parties[host] = nil
			if parties[player] then
				parties[player] = nil
			end
			broadcast()
			MatchmakingService.Leave(player, true)
			local chess, checkers
			if party.Side == "Chess" then
				chess, checkers = host, player
			elseif party.Side == "Checkers" then
				chess, checkers = player, host
			elseif math.random() < 0.5 then
				chess, checkers = host, player
			else
				chess, checkers = player, host
			end
			MatchService.StartPartyMatch(chess, checkers, party.Rules)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		task.delay(3, function()
			if player.Parent then
				RemoteService.Get("PartyList"):FireClient(player, listPayload())
			end
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		cancel(player, true)
	end)
	MatchService.MatchStarted:Connect(function(match)
		for _, side in { "Chess", "Checkers" } do
			local p = match.Players[side].Player
			if p and parties[p] then
				cancel(p, true)
			end
		end
	end)
end

return PartyService
