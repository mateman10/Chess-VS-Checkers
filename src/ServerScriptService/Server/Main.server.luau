--[[
	Main — Chess VS Checkers! სერვერის გამშვები.
	რიგითობა: Remotes → განათება → ლობი → მაგიდები → Matchmaking → მატჩები → პროგრესი / მაღაზია / ...
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Services = script.Parent:WaitForChild("Services")
local RemoteService = require(Services.RemoteService)
local LightingService = require(Services.LightingService)
local LobbyBuilder = require(Services.LobbyBuilder)
local TableService = require(Services.TableService)
local MatchmakingService = require(Services.MatchmakingService)
local MatchService = require(Services.MatchService)

local t0 = os.clock()

RemoteService.Init()
LightingService.Init()
local _, lobbyTables = LobbyBuilder.Build()
TableService.Init(lobbyTables)
MatchmakingService.Init()
MatchService.Init()

-- კავშირები სერვისებს შორის
TableService.IsPlayerBusy = MatchService.IsInMatch
MatchmakingService.IsPlayerBusy = MatchService.IsInMatch
MatchmakingService.OnPaired = MatchService.StartQuickMatch

-- 💾 პროგრესი, 💳 Pass-ები, 💰 ეკონომიკა, 🛒 მაღაზია და სხვა (რიგითობა მნიშვნელოვანია!)
local deps = { MatchService = MatchService, TableService = TableService, MatchmakingService = MatchmakingService }
for _, name in {
	"DataService",
	"GamePassService",
	"EconomyService",
	"ShopService",
	"QuestService",
	"DailyRewardService",
	"CodesService",
	"FactionService",
	"NameplateService",
	"PartyService",
	"BalanceStatsService",
	"ProgressionService",
} do
	local module = Services:FindFirstChild(name)
	if module then
		local ok, service = pcall(require, module)
		if ok and type(service) == "table" and type(service.Init) == "function" then
			local initOk, err = pcall(service.Init, deps)
			if not initOk then
				warn("[Main] " .. name .. ".Init: " .. tostring(err))
			end
		elseif not ok then
			warn("[Main] " .. name .. ": " .. tostring(service))
		end
	end
end

-- 🕳️ თუ ვინმე კუნძულიდან ჩამოვარდა — ბრუნდება ლობიში
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root.Position.Y < GameConfig.Lobby.KillY and not MatchService.IsInMatch(player) then
				char:PivotTo(LobbyBuilder.GetSpawnCFrame())
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end
	end
end)

print(string.format("♟️ %s v%s — server ready in %.2fs", GameConfig.GameName, GameConfig.Version, os.clock() - t0))

if RunService:IsStudio() and GameConfig.DebugSelfTestInStudio then
	MatchService.RunSelfTest("Hard", "Hard")
end
