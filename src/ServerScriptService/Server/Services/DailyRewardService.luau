--[[
	DailyRewardService — Chess VS Checkers!
	🎁 7 დღიანი ყოველდღიური ჯილდო: 50 → 75 → 100 → 150 → 200 → 250 💰 → დღე 7: 10 💎
	დღის გამოტოვება = თავიდან. 👑 VIP-ს დამატებით: +50 💰 +1 💎 ყოველდღე.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)
local GamePassService = require(Services.GamePassService)

local DailyRewardService = {}

local function status(player: Player, data)
	local today = EconomyConfig.DayId()
	local d = data.Daily
	local canClaim = d.LastClaimDay ~= today
	local streak = d.Streak
	if d.LastClaimDay < today - 1 then
		streak = 0 -- გამოტოვებული დღე
	end
	local nextIndex = if canClaim then (streak % #EconomyConfig.DailyRewards) + 1 else ((streak - 1) % #EconomyConfig.DailyRewards) + 1
	return canClaim, streak, nextIndex
end

function DailyRewardService.Init()
	RemoteService.Get("ClaimDaily").OnServerInvoke = function(player)
		local data = DataService.Get(player)
		if not data or not RemoteService.RateLimit(player, "Daily", 1) then
			return { Ok = false, Message = "Try again." }
		end
		local canClaim, streak, index = status(player, data)
		if not canClaim then
			return { Ok = false, Message = "Come back tomorrow! ⏰" }
		end
		local reward = EconomyConfig.DailyRewards[index]
		data.Daily.Streak = streak + 1
		data.Daily.LastClaimDay = EconomyConfig.DayId()
		local coins, gems = reward.Coins or 0, reward.Gems or 0
		local text = string.format("🎁 Day %d: %s", index, if gems > 0 then ("+" .. gems .. " 💎") else ("+" .. coins .. " 💰"))
		if GamePassService.Owns(player, "VIP") and data.Daily.VIPLastDay ~= data.Daily.LastClaimDay then
			data.Daily.VIPLastDay = data.Daily.LastClaimDay
			coins += EconomyConfig.VIPDailyBonus.Coins
			gems += EconomyConfig.VIPDailyBonus.Gems
			text ..= string.format("  👑 VIP +%d 💰 +%d 💎", EconomyConfig.VIPDailyBonus.Coins, EconomyConfig.VIPDailyBonus.Gems)
		end
		EconomyService.AddCurrency(player, coins, gems)
		return { Ok = true, Message = text }
	end

	table.insert(DataService.SnapshotExtras, function(player, data, snap)
		local canClaim, streak, index = status(player, data)
		snap.Daily = {
			CanClaim = canClaim,
			Streak = streak,
			Index = index,
			Rewards = EconomyConfig.DailyRewards,
			ResetsIn = EconomyConfig.SecondsUntilNextDay(),
			VIPBonus = EconomyConfig.VIPDailyBonus,
		}
	end)
end

return DailyRewardService
