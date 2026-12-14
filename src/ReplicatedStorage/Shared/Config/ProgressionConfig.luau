--[[
	ProgressionConfig — Chess VS Checkers!
	🎯 რა მიზანი აქვს მოთამაშეს:
	  🎟️ Season Pass — 30 დონე, ყოველ მატჩზე Season XP, ყოველ დონეზე ჯილდო (უფასო)
	  🏅 Achievements — მიღწევები სტატისტიკის მიხედვით, ჯილდოთი
	  🏆 Ranked — თასები (Quick Match + ძლიერ ბოტებთან მოგება) → რანგები
]]

local ProgressionConfig = {}

---------------------------------------------------------------------------
-- 🎟️ SEASON PASS
---------------------------------------------------------------------------
ProgressionConfig.Season = {
	Id = 1,
	Name = "Season 1 — Opening Move",
	Tiers = 30,
	XPPerTier = 250,
	-- Season XP მატჩის შედეგის მიხედვით
	XP = { Win = 100, Loss = 40, Draw = 60 },
	BotXPMultiplier = { Easy = 0.6, Medium = 0.8, Hard = 1, Expert = 1.2 },
}

-- ჯილდო თითოეულ დონეზე: { Coins?, Gems?, Hint?, Undo?, Item = { Category, Id, Name }? }
local R = {}
for tier = 1, 30 do
	if tier % 10 == 0 then
		R[tier] = { Gems = 25 }
	elseif tier % 5 == 0 then
		R[tier] = { Gems = 10 }
	elseif tier % 3 == 0 then
		R[tier] = { Hint = 2, Undo = 1 }
	else
		R[tier] = { Coins = 100 + tier * 10 }
	end
end
R[4] = { Item = { Category = "Emotes", Id = "Wow", Name = "Wow! emote" } }
R[8] = { Item = { Category = "Emotes", Id = "Cool", Name = "Cool emote" } }
R[10] = { Gems = 25, Item = { Category = "Titles", Id = "Breaker", Name = "Breaker title" } }
R[12] = { Item = { Category = "CheckerSkins", Id = "DonutSquad", Name = "Bronze Legion checkers" } }
R[15] = { Gems = 15, Item = { Category = "Boards", Id = "CandyLand", Name = "Midnight Slate board" } }
R[18] = { Item = { Category = "ChessSkins", Id = "CandyPop", Name = "Obsidian chess set" } }
R[20] = { Gems = 25, Item = { Category = "Titles", Id = "Strategist", Name = "Strategist title" } }
R[24] = { Item = { Category = "Dances", Id = "Bounce", Name = "Salute victory dance" } }
R[27] = { Item = { Category = "ChessSkins", Id = "RoboRoyals", Name = "Iron Guard chess set" } }
R[30] = { Gems = 50, Item = { Category = "Titles", Id = "Season1", Name = "Season 1 Champion title" } }
ProgressionConfig.SeasonRewards = R

function ProgressionConfig.RewardText(r): string
	local parts = {}
	if r.Item then
		table.insert(parts, "🎁 " .. r.Item.Name)
	end
	if r.Coins then
		table.insert(parts, "💰 " .. r.Coins)
	end
	if r.Gems then
		table.insert(parts, "💎 " .. r.Gems)
	end
	if r.Hint then
		table.insert(parts, "💡 x" .. r.Hint)
	end
	if r.Undo then
		table.insert(parts, "↩️ x" .. r.Undo)
	end
	return table.concat(parts, "  ")
end

---------------------------------------------------------------------------
-- 🏅 ACHIEVEMENTS (Stat = მონაცემი სტატისტიკიდან, Goal = რამდენი)
---------------------------------------------------------------------------
ProgressionConfig.Achievements = {
	{ Id = "FirstMatch", Icon = "♟️", Name = "First Move", Text = "Play your first match", Stat = "MatchesPlayed", Goal = 1, Coins = 50 },
	{ Id = "Play10", Icon = "🎲", Name = "Regular", Text = "Play 10 matches", Stat = "MatchesPlayed", Goal = 10, Coins = 150 },
	{ Id = "Play50", Icon = "🎯", Name = "Dedicated", Text = "Play 50 matches", Stat = "MatchesPlayed", Goal = 50, Gems = 15 },
	{ Id = "Play200", Icon = "🏛️", Name = "Veteran", Text = "Play 200 matches", Stat = "MatchesPlayed", Goal = 200, Gems = 40 },
	{ Id = "Win1", Icon = "🏆", Name = "First Victory", Text = "Win a match", Stat = "Wins", Goal = 1, Coins = 100 },
	{ Id = "Win10", Icon = "🥇", Name = "Winner", Text = "Win 10 matches", Stat = "Wins", Goal = 10, Coins = 300 },
	{ Id = "Win50", Icon = "👑", Name = "Champion", Text = "Win 50 matches", Stat = "Wins", Goal = 50, Gems = 30 },
	{ Id = "Win100", Icon = "💎", Name = "Legend", Text = "Win 100 matches", Stat = "Wins", Goal = 100, Gems = 60 },
	{ Id = "ChessWin5", Icon = "♟️", Name = "Royal Court", Text = "Win 5 times as Chess", Stat = "ChessWins", Goal = 5, Coins = 200 },
	{ Id = "ChessWin25", Icon = "🏰", Name = "Royal Strategist", Text = "Win 25 times as Chess", Stat = "ChessWins", Goal = 25, Gems = 20 },
	{ Id = "CheckersWin5", Icon = "🔘", Name = "The Swarm", Text = "Win 5 times as Checkers", Stat = "CheckersWins", Goal = 5, Coins = 200 },
	{ Id = "CheckersWin25", Icon = "🐝", Name = "Swarm Queen", Text = "Win 25 times as Checkers", Stat = "CheckersWins", Goal = 25, Gems = 20 },
	{ Id = "Break1", Icon = "🚀", Name = "Breakthrough!", Text = "Get a checker to the last row", Stat = "Breakthroughs", Goal = 1, Coins = 100 },
	{ Id = "Break25", Icon = "🛫", Name = "Escape Artist", Text = "Break through 25 times", Stat = "Breakthroughs", Goal = 25, Gems = 20 },
	{ Id = "Capture50", Icon = "⚔️", Name = "Hunter", Text = "Capture 50 pieces", Stat = "Bonks", Goal = 50, Coins = 250 },
	{ Id = "Capture500", Icon = "🗡️", Name = "Conqueror", Text = "Capture 500 pieces", Stat = "Bonks", Goal = 500, Gems = 40 },
	{ Id = "Combo3", Icon = "🔥", Name = "Hat Trick", Text = "Make a 3-jump combo", Stat = "BestCombo", Goal = 3, Coins = 150 },
	{ Id = "Combo4", Icon = "💥", Name = "Mega Combo", Text = "Make a 4-jump combo", Stat = "BestCombo", Goal = 4, Gems = 15 },
	{ Id = "Streak3", Icon = "📈", Name = "On Fire", Text = "Win 3 matches in a row", Stat = "BestWinStreak", Goal = 3, Coins = 200 },
	{ Id = "Streak7", Icon = "⚡", Name = "Unstoppable", Text = "Win 7 matches in a row", Stat = "BestWinStreak", Goal = 7, Gems = 25 },
	{ Id = "Special10", Icon = "⭐", Name = "Tactician", Text = "Use 10 special tactics", Stat = "AbilitiesUsed", Goal = 10, Coins = 150 },
	{ Id = "Promote5", Icon = "🌟", Name = "Promotion", Text = "Promote 5 pawns", Stat = "Promotions", Goal = 5, Coins = 150 },
	{ Id = "BeatNova", Icon = "🤖", Name = "Warm-Up", Text = "Beat NOVA", Stat = "Bot:Easy", Goal = 1, Coins = 50 },
	{ Id = "BeatVolt", Icon = "⚙️", Name = "Gear Breaker", Text = "Beat VOLT", Stat = "Bot:Medium", Goal = 1, Coins = 150 },
	{ Id = "BeatBlaze", Icon = "🔥", Name = "Knight Slayer", Text = "Beat BLAZE", Stat = "Bot:Hard", Goal = 1, Gems = 10 },
	{ Id = "BeatOmega", Icon = "👑", Name = "Grandmaster Down", Text = "Beat OMEGA", Stat = "Bot:Expert", Goal = 1, Gems = 30 },
	{ Id = "OmegaX10", Icon = "🧠", Name = "Machine Master", Text = "Beat OMEGA 10 times", Stat = "Bot:Expert", Goal = 10, Gems = 60 },
	{ Id = "Level10", Icon = "📗", Name = "Rising Star", Text = "Reach level 10", Stat = "Level", Goal = 10, Coins = 300 },
	{ Id = "Level25", Icon = "📘", Name = "Seasoned", Text = "Reach level 25", Stat = "Level", Goal = 25, Gems = 30 },
	{ Id = "Silver", Icon = "🥈", Name = "Silver League", Text = "Reach Silver rank", Stat = "Trophies", Goal = 200, Coins = 300 },
	{ Id = "Gold", Icon = "🥇", Name = "Gold League", Text = "Reach Gold rank", Stat = "Trophies", Goal = 500, Gems = 25 },
	{ Id = "Pass10", Icon = "🎟️", Name = "Season Climber", Text = "Reach Season Pass tier 10", Stat = "SeasonTier", Goal = 10, Gems = 15 },
	{ Id = "Pass30", Icon = "🏁", Name = "Season Complete", Text = "Finish the Season Pass", Stat = "SeasonTier", Goal = 30, Gems = 50 },
}

---------------------------------------------------------------------------
-- 🏆 RANKED: თასები ბოტებთან მოგებისთვისაც (Quick Match-ის თასები — EconomyConfig.Trophies)
---------------------------------------------------------------------------
ProgressionConfig.BotTrophies = { Easy = 0, Medium = 5, Hard = 10, Expert = 15 }

return ProgressionConfig
