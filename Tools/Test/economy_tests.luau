-- Chess VS Checkers! — economy / shop / quest logic tests
local RS = game:GetService("ReplicatedStorage")
local EconomyConfig = require(RS.Shared.Config.EconomyConfig)
local ShopCatalog = require(RS.Shared.Config.ShopCatalog)
local QuestConfig = require(RS.Shared.Config.QuestConfig)
local AbilityConfig = require(RS.Shared.Config.AbilityConfig)
local CodesConfig = require(RS.Shared.Config.CodesConfig)

local passes, fails = 0, 0
local function check(c, m) if c then passes += 1 else fails += 1 print("FAIL: " .. m) end end

-- levels
check(EconomyConfig.XPForLevel(1) == 100 and EconomyConfig.XPForLevel(5) == 300, "xp curve")
-- ranks
check(EconomyConfig.RankFor(0).Name == "Bronze", "rank bronze")
check(EconomyConfig.RankFor(499).Name == "Silver", "rank silver")
local r, nxt = EconomyConfig.RankFor(2500)
check(r.Name == "Grandmaster" and nxt == nil, "rank gm")
-- week starts monday: 2026-11-23 is a Monday (UTC)
local mon = os.time({ year = 2026, month = 11, day = 23, hour = 0, min = 0, sec = 1 })
local sun = mon - 2
check(EconomyConfig.WeekId(mon) == EconomyConfig.WeekId(sun) + 1, "week boundary on monday")
check(EconomyConfig.SecondsUntilNextWeek(sun) <= 3, "seconds until next week")

-- ownership
local ctx = { Owned = { ChessSkins = { NeonCyber = true }, Abilities = {} }, Passes = { RoyalSkins = true }, Level = 10, Trophies = 0, Stats = { BestCombo = 4, BotWins = { Expert = 0 } }, Group = false }
check(ShopCatalog.IsOwned(ctx, "ChessSkins", "Classic"), "default owned")
check(ShopCatalog.IsOwned(ctx, "ChessSkins", "NeonCyber"), "bought owned")
check(not ShopCatalog.IsOwned(ctx, "ChessSkins", "CandyPop"), "not bought")
check(ShopCatalog.IsOwned(ctx, "ChessSkins", "GoldenRoyals"), "pass item owned")
check(not ShopCatalog.IsOwned(ctx, "Emotes", "Disco"), "emote pass not owned")
check(ShopCatalog.IsOwned(ctx, "Titles", "HopMaster"), "level title")
check(ShopCatalog.IsOwned(ctx, "Titles", "ComboKing"), "combo title")
check(not ShopCatalog.IsOwned(ctx, "Titles", "Grandmaster"), "gm title locked")
local owned = ShopCatalog.OwnedFor(ctx)
check(owned.Abilities.RoyalGuard and owned.Abilities.BishopBlink and owned.Abilities.RoyalFreeze, "abilities by level 10")
check(not owned.Abilities.QueensStorm, "level 15 ability locked")
-- every default loadout ability is owned for a fresh player
local fresh = ShopCatalog.OwnedFor({ Owned = {}, Passes = {}, Level = 1, Trophies = 0, Stats = { BestCombo = 0, BotWins = {} } })
for side, list in AbilityConfig.DefaultLoadout do
	for _, id in list do
		check(fresh.Abilities[id] == true, "default ability owned: " .. id)
	end
	check(AbilityConfig.IsValidLoadout(side, list), "default loadout valid " .. side)
end
-- catalog sanity: every item has a way to get it
for cat, list in ShopCatalog.Items do
	for _, item in list do
		check(item.Default or item.Pass or item.Unlock or (item.Price and item.Currency), "obtainable " .. cat .. "/" .. item.Id)
	end
end

-- quests
local m = { Result = "Win", Side = "Checkers", Mode = "Bot", BotLevel = "Hard", Stats = { Bonks = 4, BestCombo = 3, Crowns = 1 } }
check(QuestConfig.Progress(QuestConfig.Get("Win2"), m) == 1, "quest win")
check(QuestConfig.Progress(QuestConfig.Get("WinChess"), m) == 0, "quest wrong side")
check(QuestConfig.Progress(QuestConfig.Get("WinCheckers"), m) == 1, "quest right side")
check(QuestConfig.Progress(QuestConfig.Get("TripleHop"), m) == 1, "quest combo")
check(QuestConfig.Progress(QuestConfig.Get("Bonk10"), m) == 4, "quest bonks")
check(QuestConfig.Progress(QuestConfig.Get("BeatOwl"), m) == 1, "quest beat owl")
check(QuestConfig.Progress(QuestConfig.Weekly, m) == 1, "weekly")
check(#QuestConfig.Daily >= QuestConfig.DailyCount, "enough daily quests")

-- codes
for k, v in CodesConfig do
	check(k == string.upper(k) and (v.Coins or v.Gems), "code format " .. k)
end

print(string.format("economy tests: %d passed, %d failed", passes, fails))
if fails > 0 then error("failures") end
