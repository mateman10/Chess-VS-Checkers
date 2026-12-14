--[[
	QuestConfig — Chess VS Checkers!
	ყოველდღიური (3 შემთხვევითი) და ყოველკვირეული დავალებები.
	Type:
	  Play        — ითამაშე N მატჩი
	  Win         — მოიგე N მატჩი
	  WinSide     — მოიგე N მატჩი კონკრეტული მხარით (Side)
	  BeatBot     — მოიგე ბოტი (Level)
	  Combo       — გააკეთე Value+ გადახტომიანი ჯაჭვი (N-ჯერ)
	  Bonks / Cracks / Promotions / Crowns / Abilities — ჯამური რაოდენობა
]]

local QuestConfig = {}

QuestConfig.DailyCount = 3

QuestConfig.Daily = {
	{ Id = "Win2", Text = "Win 2 matches", Type = "Win", Goal = 2, Coins = 60 },
	{ Id = "Play3", Text = "Play 3 matches", Type = "Play", Goal = 3, Coins = 40 },
	{ Id = "WinChess", Text = "Win a match as 👑 Chess", Type = "WinSide", Side = "Chess", Goal = 1, Coins = 50 },
	{ Id = "WinCheckers", Text = "Win a match as Checkers", Type = "WinSide", Side = "Checkers", Goal = 1, Coins = 50 },
	{ Id = "TripleHop", Text = "Make a x3 COMBO (3 jumps in a row)", Type = "Combo", Value = 3, Goal = 1, Coins = 50 },
	{ Id = "Bonk10", Text = "BONK 10 pieces", Type = "Bonks", Goal = 10, Coins = 50 },
	{ Id = "Crack5", Text = "Crack 5 shields", Type = "Cracks", Goal = 5, Coins = 50 },
	{ Id = "Promote1", Text = "Promote a pawn", Type = "Promotions", Goal = 1, Coins = 40 },
	{ Id = "Crown3", Text = "Crown 3 Dames", Type = "Crowns", Goal = 3, Coins = 50 },
	{ Id = "Abilities5", Text = "Use 5 abilities", Type = "Abilities", Goal = 5, Coins = 40 },
	{ Id = "BeatFoxy", Text = "Beat ⚡ VOLT (Medium AI)", Type = "BeatBot", Level = "Medium", Goal = 1, Coins = 40 },
	{ Id = "BeatOwl", Text = "Beat 🔥 BLAZE (Hard AI)", Type = "BeatBot", Level = "Hard", Goal = 1, Coins = 80 },
}

QuestConfig.Weekly = { Id = "Weekly15", Text = "Win 15 matches this week", Type = "Win", Goal = 15, Gems = 15 }

function QuestConfig.Get(id: string)
	if QuestConfig.Weekly.Id == id then
		return QuestConfig.Weekly
	end
	for _, q in QuestConfig.Daily do
		if q.Id == id then
			return q
		end
	end
	return nil
end

-- რამდენით იზრდება დავალება ამ მატჩის შემდეგ
-- m = { Result = "Win"|"Loss"|"Draw", Side, Mode, BotLevel, Stats = {...} }
function QuestConfig.Progress(q, m): number
	local s = m.Stats or {}
	local t = q.Type
	if t == "Play" then
		return 1
	elseif t == "Win" then
		return if m.Result == "Win" then 1 else 0
	elseif t == "WinSide" then
		return if m.Result == "Win" and m.Side == q.Side then 1 else 0
	elseif t == "BeatBot" then
		return if m.Result == "Win" and m.Mode == "Bot" and m.BotLevel == q.Level then 1 else 0
	elseif t == "Combo" then
		return if (s.BestCombo or 0) >= (q.Value or 3) then 1 else 0
	elseif t == "Bonks" then
		return s.Bonks or 0
	elseif t == "Cracks" then
		return s.Cracks or 0
	elseif t == "Promotions" then
		return s.Promotions or 0
	elseif t == "Crowns" then
		return s.Crowns or 0
	elseif t == "Abilities" then
		return s.Abilities or 0
	end
	return 0
end

return QuestConfig
