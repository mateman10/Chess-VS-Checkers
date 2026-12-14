-- Chess VS Checkers! — balance experiments (bot vs bot under different settings)
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local RulesEngine = require(RS.Shared.Rules.RulesEngine)
local BalanceConfig = require(RS.Shared.Config.BalanceConfig)
local BotService = require(SSS.Server.Services.BotService)

local function deepcopy(t)
	if type(t) ~= "table" then
		return t
	end
	local c = {}
	for k, v in t do
		c[k] = deepcopy(v)
	end
	return c
end
local original = deepcopy(BalanceConfig)
local PieceConfig = require(RS.Shared.Config.PieceConfig)
local originalSetup = deepcopy(PieceConfig.ChessSetup)

local function apply(overrides)
	for k, v in original do
		BalanceConfig[k] = deepcopy(v)
	end
	PieceConfig.ChessSetup = deepcopy(originalSetup)
	if overrides.__setup then
		PieceConfig.ChessSetup = overrides.__setup
	end
	for k, v in overrides do
		if k == "__setup" then
			continue
		end
		if type(v) == "table" and type(BalanceConfig[k]) == "table" then
			for k2, v2 in v do
				BalanceConfig[k][k2] = v2
			end
		else
			BalanceConfig[k] = v
		end
	end
end

local function play(level, seed)
	math.randomseed(seed)
	local s = RulesEngine.NewGame({ Seed = seed })
	local n = 0
	while not s.Winner and n < 700 do
		local a = BotService.ChooseAction(s, level, { Random = math.random })
		RulesEngine.ApplyAction(s, a, false)
		n += 1
	end
	return s
end

local function run(name, overrides, level, games)
	apply(overrides)
	local w = { Chess = 0, Checkers = 0, Draw = 0 }
	local reasons = {}
	local rounds = 0
	for g = 1, games do
		local s = play(level, g * 104729 + 17)
		local winner = s.Winner or "Draw"
		w[winner] += 1
		local r = tostring(s.WinReason)
		reasons[r] = (reasons[r] or 0) + 1
		rounds += s.Round
	end
	local rs = {}
	for k, v in reasons do
		table.insert(rs, k .. "=" .. v)
	end
	table.sort(rs)
	print(string.format("%-34s %-6s x%d  Chess %2d  Checkers %2d  Draw %2d  avgR %.1f  %s",
		name, level, games, w.Chess, w.Checkers, w.Draw, rounds / games, table.concat(rs, " ")))
end

local VARIANTS = __VARIANTS__

for _, v in VARIANTS do
	for _, lvl in v.levels or { "Medium", "Hard" } do
		run(v.name, v.o, lvl, v.games or 20)
	end
end
