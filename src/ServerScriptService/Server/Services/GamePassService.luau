--[[
	GamePassService — Chess VS Checkers!
	💳 Game Pass-ები (MarketplaceService):
	  • შესვლისას ამოწმებს რომელი Pass აქვს მოთამაშეს (UserOwnsGamePassAsync, pcall)
	  • თამაშში ყიდვისას მაშინვე რთავს (PromptGamePassPurchaseFinished)
	  • ატრიბუტები "Pass_VIP", "Pass_DoubleCoins"... (კლიენტიც ხედავს)
	ID-ები: ReplicatedStorage → Shared → Config → GamePassConfig
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GamePassConfig = require(Shared.Config.GamePassConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)

local GamePassService = {}
GamePassService.PassGranted = Signal.new() -- (player, key)

local owned = {} -- [player] = { [key] = true }

-- 🛠️ ადმინის მიერ გაცემული Pass-ები (ცალკე DataStore — მოქმედებს offline მოთამაშეზეც)
local DataStoreService = game:GetService("DataStoreService")
local grantStore = nil
pcall(function()
	grantStore = DataStoreService:GetDataStore("CvC_PassGrants_v1")
end)

local function isAdmin(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if table.find(GameConfig.AdminUserIds or {}, player.UserId) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User then
		return player.UserId == game.CreatorId
	elseif game.CreatorType == Enum.CreatorType.Group then
		local ok, rank = pcall(function()
			return player:GetRankInGroup(game.CreatorId)
		end)
		return ok and rank == 255
	end
	return false
end

local function loadGrants(userId: number): { [string]: boolean }
	if not grantStore then
		return {}
	end
	local ok, data = pcall(function()
		return grantStore:GetAsync("u_" .. userId)
	end)
	return if ok and type(data) == "table" then data else {}
end

local THANKS = {
	VIP = "👑 Welcome to the VIP Club! +20% Coins, VIP Lounge & golden nameplate!",
	DoubleCoins = "💰 Double Coins activated! Every reward is now x2!",
	EmoteParty = "🎉 8 party emotes unlocked! Use them in your next match!",
	RoyalSkins = "💎 Royal Skins unlocked! Equip them in 🎒 Items.",
	PartyHost = "🎊 You can now host Party tables! Open ▶ PLAY → 🎉 PARTY.",
}

local function keyForId(id: number): string?
	for key, def in GamePassConfig do
		if type(def) == "table" and def.Id == id and id ~= 0 then
			return key
		end
	end
	return nil
end

local function setOwned(player: Player, key: string, isNew: boolean)
	owned[player] = owned[player] or {}
	if owned[player][key] then
		return
	end
	owned[player][key] = true
	player:SetAttribute("Pass_" .. key, true)
	GamePassService.PassGranted:Fire(player, key)
	DataService.Changed(player)
	if isNew then
		RemoteService.Notify(player, THANKS[key] or "Thank you for your purchase! 💖", "Success", 6)
	end
end

local function check(player: Player)
	owned[player] = owned[player] or {}
	local admin = isAdmin(player)
	player:SetAttribute("IsAdmin", admin)
	-- 👑 შემქმნელს / ადმინს ყველა Pass აქვს
	local grantAll = admin or (RunService:IsStudio() and GameConfig.StudioGrantAllPasses)
	for key, on in loadGrants(player.UserId) do
		if on and GamePassConfig[key] then
			setOwned(player, key, false)
		end
	end
	for key, def in GamePassConfig do
		if type(def) == "table" then
			if grantAll then
				setOwned(player, key, false)
			elseif def.Id and def.Id ~= 0 then
				local ok, has = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(player.UserId, def.Id)
				end)
				if ok and has then
					setOwned(player, key, false)
				end
			end
		end
	end
end

function GamePassService.Owns(player: Player, key: string): boolean
	return owned[player] ~= nil and owned[player][key] == true
end

function GamePassService.GetOwned(player: Player)
	return owned[player] or {}
end

function GamePassService.Init()
	DataService.PassProvider = function(player)
		return table.clone(owned[player] or {})
	end

	Players.PlayerAdded:Connect(check)
	for _, p in Players:GetPlayers() do
		task.spawn(check, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
	end)

	-- 👑 VIP Lounge
	local LobbyBuilder = require(Services.LobbyBuilder)
	RemoteService.Get("LobbyAction").OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Lobby", 1) then
			return
		end
		local char = player.Character
		if not char then
			return
		end
		if payload.Action == "VIPLounge" then
			if GamePassService.Owns(player, "VIP") then
				char:PivotTo(LobbyBuilder.GetLoungeCFrame())
			else
				RemoteService.Notify(player, "👑 The VIP Lounge is for VIP Club members!", "Error", 3)
			end
		elseif payload.Action == "LeaveLounge" then
			char:PivotTo(LobbyBuilder.GetSpawnCFrame())
		end
	end)

	-- 🛠️ ადმინ პანელი: Pass-ის მიცემა / წართმევა მოთამაშისთვის (სახელით)
	RemoteService.Get("AdminAction").OnServerInvoke = function(player, payload)
		if not isAdmin(player) then
			return { Ok = false, Message = "Admins only." }
		end
		if type(payload) ~= "table" or type(payload.Target) ~= "string" or type(payload.Pass) ~= "string" then
			return { Ok = false, Message = "Bad request." }
		end
		local name = string.gsub(payload.Target, "^%s*@?(.-)%s*$", "%1")
		if name == "" then
			return { Ok = false, Message = "Type a username." }
		end
		local keys = {}
		if payload.Pass == "ALL" then
			for key, def in GamePassConfig do
				if type(def) == "table" then
					table.insert(keys, key)
				end
			end
		elseif type(GamePassConfig[payload.Pass]) == "table" then
			keys = { payload.Pass }
		else
			return { Ok = false, Message = "Unknown pass." }
		end
		local grant = payload.Action ~= "Revoke"
		-- მოთამაშის პოვნა: ჯერ სერვერზე, მერე Roblox-ში სახელით
		local target: Player? = nil
		for _, p in Players:GetPlayers() do
			if string.lower(p.Name) == string.lower(name) or string.lower(p.DisplayName) == string.lower(name) then
				target = p
				break
			end
		end
		local userId = target and target.UserId
		if not userId then
			local ok, id = pcall(function()
				return Players:GetUserIdFromNameAsync(name)
			end)
			if not ok or not id then
				return { Ok = false, Message = "Player \"" .. name .. "\" not found." }
			end
			userId = id
		end
		if grantStore then
			local ok = pcall(function()
				grantStore:UpdateAsync("u_" .. userId, function(old)
					old = if type(old) == "table" then old else {}
					for _, key in keys do
						old[key] = if grant then true else nil
					end
					return old
				end)
			end)
			if not ok then
				return { Ok = false, Message = "Could not save (enable API Services in Game Settings)." }
			end
		end
		if target then
			for _, key in keys do
				if grant then
					setOwned(target, key, false)
					RemoteService.Notify(target, "🎁 You received: " .. (GamePassConfig[key].Name or key) .. "!", "Success", 5)
				elseif owned[target] and owned[target][key] then
					owned[target][key] = nil
					target:SetAttribute("Pass_" .. key, false)
					DataService.Changed(target)
				end
			end
		end
		local what = if payload.Pass == "ALL" then "all passes" else (GamePassConfig[payload.Pass].Name or payload.Pass)
		return { Ok = true, Message = (if grant then "✅ Gave " else "🗑️ Removed ") .. what .. (if grant then " to " else " from ") .. name .. (if target then "" else " (applies next time they join)") }
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		local key = keyForId(passId)
		if key then
			setOwned(player, key, true)
		end
	end)
end

return GamePassService
