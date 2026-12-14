--[[
	ResultsUI — Chess VS Checkers!
	მატჩის შედეგის ეკრანი: VICTORY! / DEFEAT / DRAW, მიზეზი, სტატისტიკა, ჯილდოები (ეტაპი 4),
	კონფეტი, ღილაკები 🔁 PLAY AGAIN და 🏠 LOBBY.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local SoundController = require(Client:WaitForChild("Controllers"):WaitForChild("SoundController"))

local ResultsUI = {}

local screen: ScreenGui
local root: Frame
local confettiConn = nil

local CONFETTI = {
	Color3.fromRGB(207, 207, 207), Color3.fromRGB(125, 125, 125), Color3.fromRGB(145, 145, 145),
	Color3.fromRGB(159, 159, 159), Color3.fromRGB(137, 137, 137), Color3.fromRGB(160, 160, 160),
}

function ResultsUI.Init()
	screen = UIKit.GetScreen("Results", 40)
	root = UIKit.New("Frame", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Visible = false,
		Parent = screen,
	})
end

local function startConfetti()
	local pieces = {}
	for i = 1, 60 do
		local f = UIKit.New("Frame", {
			Size = UDim2.fromOffset(math.random(8, 14), math.random(14, 22)),
			Position = UDim2.new(math.random(), 0, -0.1 - math.random() * 0.6, 0),
			BackgroundColor3 = CONFETTI[(i % #CONFETTI) + 1],
			BorderSizePixel = 0,
			Rotation = math.random(0, 360),
			ZIndex = 2,
			Parent = root,
		})
		table.insert(pieces, { Frame = f, Speed = 0.15 + math.random() * 0.2, Spin = math.random(-300, 300), Sway = math.random() * 6 })
	end
	local t = 0
	confettiConn = RunService.RenderStepped:Connect(function(dt)
		t += dt
		for _, p in pieces do
			local pos = p.Frame.Position
			local y = pos.Y.Scale + p.Speed * dt
			if y > 1.1 then
				y = -0.1
			end
			p.Frame.Position = UDim2.new(pos.X.Scale + math.sin(t * 2 + p.Sway) * 0.0008, 0, y, 0)
			p.Frame.Rotation += p.Spin * dt
		end
	end)
end

local function stat(parent: Instance, order: number, icon: string, label: string, value)
	local cell = UIKit.Panel({
		Size = UDim2.fromOffset(138, 70),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeThickness = 2,
		LayoutOrder = order,
		ZIndex = 5,
		Parent = parent,
	})
	UIKit.Label({ Text = icon .. " " .. tostring(value), Size = UDim2.new(1, -10, 0, 36), Position = UDim2.fromOffset(5, 4), Gradient = "Gold", ZIndex = 6, Parent = cell })
	UIKit.Label({ Text = label, Size = UDim2.new(1, -10, 0, 22), Position = UDim2.fromOffset(5, 42), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, ZIndex = 6, MaxTextSize = 16, Parent = cell })
end

local function countUp(label: TextLabel, prefix: string, target: number, suffix: string)
	task.spawn(function()
		local steps = math.clamp(target, 1, 30)
		for i = 1, steps do
			label.Text = prefix .. tostring(math.floor(target * i / steps)) .. suffix
			SoundController.Play("Tick", nil, 1.5 + i / steps)
			task.wait(0.04)
		end
	end)
end

-- options = { OnPlayAgain = fn?, OnLobby = fn, PlayAgainText = string? }
function ResultsUI.Show(data, options)
	ResultsUI.Hide()
	root.Visible = true
	options = options or {}

	local result = data.YourResult
	local title, grad, emoji, jingle
	if result == "Win" then
		title, grad, emoji, jingle = "VICTORY!", "Gold", "🏆", "Victory"
	elseif result == "Loss" then
		title, grad, emoji, jingle = "DEFEAT", "Danger", "⚔️", "Defeat"
	elseif result == "Draw" then
		title, grad, emoji, jingle = "DRAW", "Purple", "🤝", "Draw"
	else
		local w = data.Winner
		local s = GameConfig.Sides[w]
		title = if s then (string.upper(s.Short) .. " WINS!") else "DRAW"
		grad, emoji, jingle = "Gold", if s then s.Emoji else "🤝", "Draw"
	end
	SoundController.Jingle(jingle)
	if result == "Win" then
		startConfetti()
	end

	-- 📐 განლაგება (ზემოდან ქვემოთ, არაფერი ერთმანეთს არ ფარავს):
	--   ხატულა 16–80 · სათაური 84–150 · მიზეზი 152–180 · სტატისტიკა 192–262 · ჯილდო 276–312 · ბონუსები 314–334 · ღილაკები 352–414 · ტაიმერი 422–444
	local panel = UIKit.Panel({ Name = "Panel", Size = UDim2.fromOffset(640, 460), StrokeColor = UIKit.Colors.Gold, StrokeThickness = 4, ZIndex = 4, Parent = root })
	UIKit.Label({ Text = emoji, Size = UDim2.fromOffset(64, 64), Position = UDim2.new(0.5, 0, 0, 16), AnchorPoint = Vector2.new(0.5, 0), Stroke = false, ZIndex = 6, Parent = panel })
	UIKit.Label({ Text = title, Size = UDim2.new(1, -40, 0, 66), Position = UDim2.fromOffset(20, 84), Gradient = grad, StrokeThickness = 5, ZIndex = 5, Parent = panel })
	UIKit.Label({ Text = data.ReasonText or "", Size = UDim2.new(1, -40, 0, 28), Position = UDim2.fromOffset(20, 152), Font = UIKit.Theme.Fonts.Bold, ZIndex = 5, MaxTextSize = 22, Parent = panel })

	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 70), Position = UDim2.fromOffset(20, 192), ZIndex = 5, Parent = panel })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(138, 70),
		CellPadding = UDim2.fromOffset(10, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	local side = if data.YourSide == "Chess" or data.YourSide == "Checkers" then data.YourSide else data.Winner
	local stats = data.Stats and side and data.Stats[side] or {}
	stat(grid, 1, "⚔️", "Captures", stats.Bonks or 0)
	if side == "Checkers" then
		stat(grid, 2, "🔥", "Best combo", stats.BestCombo or 0)
		stat(grid, 3, "👑", "Kings made", stats.Crowns or 0)
	else
		local left = data.ArmyHP and data.ArmyHP.Chess or 0
		stat(grid, 2, "♟️", "Pieces left", left)
		stat(grid, 3, "🌟", "Promotions", stats.Promotions or 0)
	end
	stat(grid, 4, "🕐", "Rounds", data.Rounds or 0)

	if data.Rewards and (data.Rewards.Coins or data.Rewards.XP) then
		local r = data.Rewards
		local trophies = ""
		if r.Trophies and r.Trophies ~= 0 then
			trophies = string.format("     🏆 %s%d", if r.Trophies > 0 then "+" else "", r.Trophies)
		end
		local rewards = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 36), Position = UDim2.fromOffset(20, 276), Gradient = "Gold", ZIndex = 5, Parent = panel })
		countUp(rewards, "💰 +", r.Coins or 0, string.format("     ⭐ +%d XP", r.XP or 0) .. trophies)
		local extra = {}
		if r.LevelUp then
			table.insert(extra, "⭐ LEVEL UP! Lv " .. r.LevelUp)
		end
		for _, b in r.Bonuses or {} do
			table.insert(extra, b)
		end
		if #extra > 0 then
			UIKit.Label({
				Text = table.concat(extra, "   ·   "),
				Size = UDim2.new(1, -40, 0, 20),
				Position = UDim2.fromOffset(20, 314),
				Font = UIKit.Theme.Fonts.Bold,
				Color = UIKit.Colors.Gold,
				ZIndex = 5,
				MaxTextSize = 15,
				Parent = panel,
			})
		end
	end

	local row = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 62), Position = UDim2.fromOffset(20, 352), ZIndex = 5, Parent = panel })
	UIKit.List(row, 16, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	if options.OnPlayAgain then
		UIKit.Button({
			Text = options.PlayAgainText or "🔁 PLAY AGAIN",
			Size = UDim2.fromOffset(240, 62),
			Gradient = "Green",
			LayoutOrder = 1,
			ZIndex = 6,
			OnClick = options.OnPlayAgain,
			Parent = row,
		})
	end
	UIKit.Button({
		Text = if data.YourSide == "Spectator" then "👀 STOP WATCHING" else "🏠 LOBBY",
		Size = UDim2.fromOffset(220, 62),
		Gradient = "Purple",
		LayoutOrder = 2,
		ZIndex = 6,
		OnClick = options.OnLobby,
		Parent = row,
	})

	local countdown = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 20), Position = UDim2.fromOffset(20, 424), MaxTextSize = 16, Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, ZIndex = 5, Parent = panel })
	local seconds = data.ResultsSeconds or 8
	task.spawn(function()
		for s = seconds, 1, -1 do
			if not panel.Parent then
				return
			end
			countdown.Text = "Back to the lobby in " .. s .. "…"
			task.wait(1)
		end
	end)

	UIKit.Show(panel, 0.4)
end

function ResultsUI.Hide()
	if confettiConn then
		confettiConn:Disconnect()
		confettiConn = nil
	end
	if root then
		root:ClearAllChildren()
		root.Visible = false
	end
end

return ResultsUI
