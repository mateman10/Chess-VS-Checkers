--[[
	ProgressUI — Chess VS Checkers!
	4 ფანჯარა, რომელიც თამაშს მიზანს აძლევს:
	  🎟️ Season Pass   — 30 დონე, ჯილდოები, შენი პროგრესი
	  🏅 Achievements   — მიღწევები პროგრესის ზოლებით
	  🏆 Ranked         — რანგები (თასები), რამდენი გაკლია შემდეგამდე
	  👤 Profile        — სტატისტიკა, მოგების %, ბოტები, საუკეთესო შედეგები
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ProgressionConfig = require(Shared.Config.ProgressionConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local BotConfig = require(Shared.Config.BotConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local ProgressUI = {}

local wins = {}

local function clear(frame: Instance)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function bar(parent: Instance, pos: UDim2, size: UDim2, value: number, maxValue: number, gradient: string?, text: string?)
	local back = UIKit.New("Frame", { Size = size, Position = pos, BackgroundColor3 = Color3.fromRGB(12, 11, 10), Parent = parent })
	UIKit.Corner(back, UDim.new(1, 0))
	local fill = UIKit.New("Frame", { Size = UDim2.fromScale(math.clamp(value / math.max(1, maxValue), 0, 1), 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = back })
	UIKit.Corner(fill, UDim.new(1, 0))
	UIKit.Gradient(fill, gradient or "Green", 0)
	if text then
		UIKit.Label({ Text = text, Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, ZIndex = 2, Parent = back })
	end
	return back
end

---------------------------------------------------------------------------
-- 🎟️ SEASON PASS
---------------------------------------------------------------------------
local function renderSeason(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data or not data.Season then
		return
	end
	local s = data.Season
	UIKit.Label({ Text = s.Name, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 4), Gradient = "Gold", MaxTextSize = 26, Parent = c })
	local tierText = if s.Tier >= s.Tiers then "COMPLETE!" else string.format("Tier %d / %d", s.Tier, s.Tiers)
	UIKit.Label({ Text = tierText, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 36), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 20, Parent = c })
	bar(c, UDim2.fromOffset(40, 66), UDim2.new(1, -80, 0, 20), s.XP, s.XPPerTier, "Green", string.format("%d / %d XP  ·  win = +100, loss = +40", s.XP, s.XPPerTier))

	local scroll = UIKit.Scroll(c, UDim2.new(1, 0, 1, -100), UDim2.fromOffset(0, 98))
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.new()
	UIKit.List(scroll, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	for tier = 1, s.Tiers do
		local r = ProgressionConfig.SeasonRewards[tier] or {}
		local got = s.Tier >= tier
		local isNext = tier == s.Tier + 1
		local card = UIKit.Panel({
			Size = UDim2.fromOffset(120, 170),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if got then "Green" elseif r.Item then "Purple" else "Panel",
			StrokeColor = if isNext then UIKit.Colors.Gold else UIKit.Colors.Stroke,
			StrokeThickness = if isNext then 4 else 2,
			LayoutOrder = tier,
			Parent = scroll,
		})
		UIKit.Label({ Text = tostring(tier), Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 6), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 26, Parent = card })
		local icon = if r.Item then "🎁" elseif r.Gems then "💎" elseif r.Hint then "💡" else "💰"
		UIKit.Label({ Text = icon, Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 40), Stroke = false, Parent = card })
		UIKit.Label({ Text = ProgressionConfig.RewardText(r), Size = UDim2.new(1, -10, 0, 60), Position = UDim2.fromOffset(5, 88), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 14, Parent = card })
		if got then
			UIKit.Label({ Text = "✔", Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -32, 0, 4), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 22, Parent = card })
		end
	end
	task.defer(function()
		scroll.CanvasPosition = Vector2.new(math.max(0, (s.Tier - 2) * 128), 0)
	end)
end

---------------------------------------------------------------------------
-- 🏅 ACHIEVEMENTS
---------------------------------------------------------------------------
local function renderAchievements(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data or not data.Achievements then
		return
	end
	local done, total = 0, #ProgressionConfig.Achievements
	for _, def in ProgressionConfig.Achievements do
		if data.Achievements[def.Id] and data.Achievements[def.Id].Done then
			done += 1
		end
	end
	UIKit.Label({ Text = string.format("%d / %d unlocked", done, total), Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 4), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 20, Parent = c })
	local scroll = UIKit.Scroll(c, UDim2.new(1, 0, 1, -40), UDim2.fromOffset(0, 36))
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(338, 84), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })
	for i, def in ProgressionConfig.Achievements do
		local st = data.Achievements[def.Id] or { Done = false, Progress = 0 }
		local card = UIKit.Panel({
			Size = UDim2.fromOffset(338, 84),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if st.Done then "Green" else "Panel",
			StrokeThickness = 2,
			LayoutOrder = if st.Done then 100 + i else i,
			Parent = scroll,
		})
		UIKit.Label({ Text = def.Icon, Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(8, 14), Stroke = false, Parent = card })
		UIKit.Label({ Text = def.Name .. (if st.Done then "  ✔" else ""), Size = UDim2.new(1, -80, 0, 24), Position = UDim2.fromOffset(70, 8), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = card })
		UIKit.Label({ Text = def.Text .. "   " .. (if def.Gems then ("💎 " .. def.Gems) else ("💰 " .. (def.Coins or 0))), Size = UDim2.new(1, -80, 0, 18), Position = UDim2.fromOffset(70, 34), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 14, Parent = card })
		bar(card, UDim2.fromOffset(70, 58), UDim2.new(1, -86, 0, 14), st.Progress, def.Goal, if st.Done then "Gold" else "Green", st.Progress .. " / " .. def.Goal)
	end
end

---------------------------------------------------------------------------
-- 🏆 RANKED
---------------------------------------------------------------------------
local function renderRanked(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data then
		return
	end
	local trophies = data.Trophies or 0
	local rank, nextRank = EconomyConfig.RankFor(trophies)
	UIKit.Label({ Text = rank.Emoji .. "  " .. string.upper(rank.Name), Size = UDim2.new(1, 0, 0, 48), Position = UDim2.fromOffset(0, 6), Gradient = "Gold", MaxTextSize = 40, Parent = c })
	UIKit.Label({ Text = "🏆 " .. trophies .. " trophies", Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 58), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 22, Parent = c })
	if nextRank then
		bar(c, UDim2.fromOffset(60, 92), UDim2.new(1, -120, 0, 22), trophies - rank.Min, nextRank.Min - rank.Min, "Gold",
			string.format("%d more to %s %s", nextRank.Min - trophies, nextRank.Emoji, nextRank.Name))
	else
		UIKit.Label({ Text = "Top rank reached!", Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 92), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = c })
	end
	local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 250), Position = UDim2.fromOffset(20, 128), Parent = c })
	UIKit.List(list, 6)
	for i, r in EconomyConfig.Ranks do
		local current = r.Name == rank.Name
		local row = UIKit.Panel({ Size = UDim2.new(1, 0, 0, 40), AnchorPoint = Vector2.zero, Position = UDim2.new(), Gradient = if current then "Green" else "Panel", StrokeThickness = if current then 3 else 1, LayoutOrder = i, Parent = list })
		UIKit.Label({ Text = r.Emoji .. "  " .. r.Name, Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(16, 0), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = row })
		UIKit.Label({ Text = "🏆 " .. r.Min .. "+", Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0.62, 0, 0, 0), XAlign = Enum.TextXAlignment.Right, Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = row })
	end
	UIKit.Label({
		Text = "Earn trophies: Quick Match win +" .. EconomyConfig.Trophies.Win .. " · beat VOLT +" .. ProgressionConfig.BotTrophies.Medium .. " · BLAZE +" .. ProgressionConfig.BotTrophies.Hard .. " · OMEGA +" .. ProgressionConfig.BotTrophies.Expert,
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -40),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		MaxTextSize = 15,
		Parent = c,
	})
end

---------------------------------------------------------------------------
-- 👤 PROFILE
---------------------------------------------------------------------------
local function renderProfile(w)
	local c = w.Content
	clear(c)
	local data = ProfileController.Get()
	if not data then
		return
	end
	local player = Players.LocalPlayer
	local s = data.Stats or {}
	local avatar = UIKit.New("ImageLabel", { Size = UDim2.fromOffset(96, 96), Position = UDim2.fromOffset(10, 6), BackgroundColor3 = UIKit.Colors.Panel, Parent = c })
	UIKit.Corner(avatar, UDim.new(1, 0))
	UIKit.Stroke(avatar, UIKit.Colors.Gold, 3)
	task.spawn(function()
		avatar.Image = UIKit.Headshot(player.UserId)
	end)
	local rank = EconomyConfig.RankFor(data.Trophies or 0)
	UIKit.Label({ Text = player.DisplayName, Size = UDim2.new(1, -130, 0, 34), Position = UDim2.fromOffset(122, 10), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 30, Parent = c })
	UIKit.Label({
		Text = string.format("⭐ Level %d   ·   %s %s   ·   🎟️ Tier %d", data.Level or 1, rank.Emoji, rank.Name, data.Season and data.Season.Tier or 0),
		Size = UDim2.new(1, -130, 0, 24), Position = UDim2.fromOffset(122, 48), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 18, Parent = c,
	})
	local played = s.MatchesPlayed or 0
	local winRate = if played > 0 then math.floor((s.Wins or 0) / played * 100 + 0.5) else 0
	local bw = s.BotWins or {}
	local achDone = 0
	for _, v in data.Achievements or {} do
		if v.Done then
			achDone += 1
		end
	end
	local cells = {
		{ "🎲", "Matches", played }, { "🏆", "Wins", s.Wins or 0 }, { "📊", "Win rate", winRate .. "%" },
		{ "♟️", "Chess wins", s.ChessWins or 0 }, { "🔘", "Checkers wins", s.CheckersWins or 0 }, { "📈", "Best streak", s.BestWinStreak or 0 },
		{ "⚔️", "Captures", s.Bonks or 0 }, { "🚀", "Breakthroughs", s.Breakthroughs or 0 }, { "🔥", "Best combo", s.BestCombo or 0 },
		{ "🤖", "Bots beaten (of 4)", (if (bw.Easy or 0) > 0 then 1 else 0) + (if (bw.Medium or 0) > 0 then 1 else 0) + (if (bw.Hard or 0) > 0 then 1 else 0) + (if (bw.Expert or 0) > 0 then 1 else 0) },
		{ "🏅", "Achievements", achDone .. "/" .. #ProgressionConfig.Achievements }, { "⭐", "Specials used", s.AbilitiesUsed or 0 },
	}
	-- 📐 3 სვეტი × 4 რიგი — უჯრების ზომა ფანჯრის სიგანეს მიჰყვება (ყოველთვის ეტევა)
	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 290), Position = UDim2.fromOffset(10, 116), Parent = c })
	UIKit.New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -7, 0, 64), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, cell in cells do
		local p = UIKit.Panel({ Size = UDim2.fromOffset(200, 64), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 1, LayoutOrder = i, Parent = grid })
		UIKit.Label({ Text = cell[1] .. " " .. tostring(cell[3]), Size = UDim2.new(1, -10, 0, 32), Position = UDim2.fromOffset(5, 4), Gradient = "Gold", MaxTextSize = 24, Parent = p })
		UIKit.Label({ Text = cell[2], Size = UDim2.new(1, -10, 0, 20), Position = UDim2.fromOffset(5, 38), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 15, Parent = p })
	end
end

---------------------------------------------------------------------------
local DEFS = {
	Season = { Title = "🎟️ SEASON PASS", Size = Vector2.new(760, 360), Render = renderSeason },
	Achievements = { Title = "🏅 ACHIEVEMENTS", Size = Vector2.new(760, 520), Render = renderAchievements },
	Ranked = { Title = "🏆 RANKED", Size = Vector2.new(560, 470), Render = renderRanked },
	Profile = { Title = "👤 PROFILE", Size = Vector2.new(720, 480), Render = renderProfile },
}

function ProgressUI.Init()
	if next(wins) then
		return
	end
	for id, def in DEFS do
		local w = UIKit.Window("Progress" .. id, def.Title, def.Size, "Gold")
		w.Frame.Position = UDim2.fromScale(0.5, 0.56)
		w.OnOpen = function()
			def.Render(w)
		end
		wins[id] = w
	end
	ProfileController.Changed:Connect(function()
		for id, w in wins do
			if w.IsOpen() then
				DEFS[id].Render(w)
			end
		end
	end)
end

function ProgressUI.Open(id: string)
	if not wins[id] then
		ProgressUI.Init()
	end
	wins[id].Open()
end

return ProgressUI
