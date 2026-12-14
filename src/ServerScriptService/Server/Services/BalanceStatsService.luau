--[[
	BalanceStatsService — Chess VS Checkers!
	ბალანსის სტატისტიკა ნამდვილი მატჩებიდან (DataStore-ში, ყველა სერვერიდან ერთად):
	  • რამდენჯერ მოიგო Chess / Checkers / ფრე — რეჟიმების მიხედვით (Quick, Table, Party, Bot_Easy...)
	  • მოგების მიზეზები (CleanSweep, ToppleKing, TripleCrown, FinalWhistle...), საშუალო რაუნდი

	📊 როგორ ვნახო: Studio → Play → View → Command Bar-ში (Server-ზე) ჩაწერე:
	     _G.CvCBalance()
	   Output-ში დაიწერება ცხრილი. მიზანი: Quick-ში 47%–53% თითოეული მხარისთვის.
	   თუ ერთი მხარე ძალიან იგებს — იხილე GDD §9 „სწრაფი გადამრთველები“ (BalanceConfig).
]]

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local BalanceStatsService = {}

local STORE_NAME = "CvC_BalanceStats_v1"
local FLUSH_EVERY = 120

local store = nil
local pending = {} -- [key] = { Games, Chess, Checkers, Draw, Rounds, Reasons = {} }
local KEYS = { "Quick", "Table", "Party", "Bot_Easy", "Bot_Medium", "Bot_Hard", "Bot_Expert" }

local function empty()
	return { Games = 0, Chess = 0, Checkers = 0, Draw = 0, Rounds = 0, Reasons = {} }
end

local function record(summary)
	local key = if summary.Mode == "Bot" then ("Bot_" .. tostring(summary.BotLevel)) else summary.Mode
	local entry = pending[key]
	if not entry then
		entry = empty()
		pending[key] = entry
	end
	if (summary.Reason == "Left" or summary.Reason == "Resign") and (summary.Rounds or 0) <= 2 then
		-- ძალიან ადრე დატოვებული მატჩები ბალანსს არ ასახავს
		return
	end
	entry.Games += 1
	local w = summary.Winner
	if w == "Chess" or w == "Checkers" then
		entry[w] += 1
	else
		entry.Draw += 1
	end
	entry.Rounds += summary.Rounds or 0
	entry.Reasons[summary.Reason] = (entry.Reasons[summary.Reason] or 0) + 1
end

local function merge(old, add)
	old = old or empty()
	old.Games += add.Games
	old.Chess += add.Chess
	old.Checkers += add.Checkers
	old.Draw += add.Draw
	old.Rounds += add.Rounds
	old.Reasons = old.Reasons or {}
	for k, v in add.Reasons do
		old.Reasons[k] = (old.Reasons[k] or 0) + v
	end
	return old
end

local function flush()
	if not store then
		return
	end
	local batch = pending
	pending = {}
	for key, add in batch do
		if add.Games > 0 then
			local ok, err = pcall(function()
				store:UpdateAsync(key, function(old)
					return merge(old, add)
				end)
			end)
			if not ok then
				warn("[BalanceStats] save failed: " .. tostring(err))
				pending[key] = merge(pending[key], add)
			end
		end
	end
end

local function report()
	if not store then
		print("[BalanceStats] DataStore unavailable (enable Studio Access to API Services).")
		return
	end
	flush()
	print("📊 Chess VS Checkers! — balance report")
	for _, key in KEYS do
		local ok, data = pcall(function()
			return store:GetAsync(key)
		end)
		if ok and data and data.Games > 0 then
			local reasons = {}
			for k, v in data.Reasons or {} do
				table.insert(reasons, k .. "=" .. v)
			end
			table.sort(reasons)
			print(string.format("  %-11s games %5d | 👑 Chess %5.1f%% | 🔴 Checkers %5.1f%% | Draw %4.1f%% | avg round %.1f | %s",
				key, data.Games, data.Chess / data.Games * 100, data.Checkers / data.Games * 100, data.Draw / data.Games * 100,
				data.Rounds / data.Games, table.concat(reasons, " ")))
		end
	end
end

function BalanceStatsService.Init(deps)
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[BalanceStats] DataStore unavailable: " .. tostring(result))
	end

	deps.MatchService.MatchEnded:Connect(function(summary)
		local recOk, err = pcall(record, summary)
		if not recOk then
			warn("[BalanceStats] " .. tostring(err))
		end
		if RunService:IsStudio() then
			print(string.format("📊 Match ended: %s | winner=%s | reason=%s | rounds=%d", summary.Mode, tostring(summary.Winner), tostring(summary.Reason), summary.Rounds or 0))
		end
	end)

	task.spawn(function()
		while true do
			task.wait(FLUSH_EVERY)
			flush()
		end
	end)
	game:BindToClose(function()
		flush()
	end)

	_G.CvCBalance = report
end

return BalanceStatsService
