--[[
	WelcomeUI — Chess VS Checkers!
	🎓 პირველი შესვლისას: 4 მოკლე სლაიდი (როგორ ვითამაშოთ) → „PLAY TUTORIAL MATCH“ (⚙️ NOVA) → +100 💰.
]]

local TweenService = game:GetService("TweenService")

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local WelcomeUI = {}

local SLIDES = {
	{ Emoji = "♟️", Title = "WELCOME TO CHESS VS CHECKERS!", Text = "Two armies. One board. Pick a side:\nWHITE (Chess) — 16 classic pieces.\nBLACK (Checkers) — 24 discs that move two at a time!" },
	{ Emoji = "🖱️♟️", Title = "HOW TO MOVE", Text = "Click your piece → dark dots show where it can go. A red frame means you can capture.\nChess moves like normal chess. Checkers step diagonally and capture by jumping." },
	{ Emoji = "⚫⭐", Title = "CHECKERS TRICKS", Text = "Checkers move 2 discs every turn.\nRace to the far row — the first disc that breaks through wins!" },
	{ Emoji = "🏆🎁", Title = "HOW TO WIN", Text = "Chess wins by capturing ALL the checkers.\nCheckers win by getting one disc to the far row — or by capturing the King!\nWin matches to level up your Season Pass!" },
}

local frame: Frame
local index = 1
local emojiLabel, titleLabel, textLabel, nextButton, dots

local function show()
	local s = SLIDES[index]
	emojiLabel.Text = s.Emoji
	titleLabel.Text = s.Title
	textLabel.Text = s.Text
	nextButton:SetText(if index == #SLIDES then "▶ PLAY TUTORIAL MATCH" else "NEXT ▶")
	for i, d in dots do
		d.BackgroundColor3 = if i == index then UIKit.Colors.Gold else Color3.fromRGB(70, 70, 70)
	end
	local s2 = emojiLabel:FindFirstChild("Pop") or UIKit.New("UIScale", { Name = "Pop", Parent = emojiLabel })
	s2.Scale = 0.5
	TweenService:Create(s2, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function finish(play: boolean)
	UIKit.Hide(frame)
	task.spawn(function()
		ProfileController.Invoke("CompleteTutorial")
	end)
	if play then
		UIKit.Remote("BotMatchRequest"):FireServer({ Level = "Easy", Side = "Random", FromQueue = false })
	end
end

function WelcomeUI.Init()
	local screen = UIKit.GetScreen("Welcome", 45)
	frame = UIKit.Panel({ Name = "Welcome", Size = UDim2.fromOffset(780, 500), StrokeColor = UIKit.Colors.Gold, StrokeThickness = 5, Visible = false, Parent = screen })
	emojiLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 100), Position = UDim2.fromOffset(0, 20), Stroke = false, Parent = frame })
	titleLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -40, 0, 50), Position = UDim2.fromOffset(20, 128), Gradient = "Gold", StrokeThickness = 4, Parent = frame })
	textLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -60, 0, 150), Position = UDim2.fromOffset(30, 186), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 24, Parent = frame })
	local dotRow = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 346), Parent = frame })
	UIKit.List(dotRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	dots = {}
	for i = 1, #SLIDES do
		local d = UIKit.New("Frame", { Size = UDim2.fromOffset(14, 14), LayoutOrder = i, Parent = dotRow })
		UIKit.Corner(d, UDim.new(1, 0))
		dots[i] = d
	end
	nextButton = UIKit.Button({
		Text = "NEXT ▶",
		Size = UDim2.fromOffset(380, 70),
		Position = UDim2.new(0.5, 0, 1, -22),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 30,
		OnClick = function()
			if index < #SLIDES then
				index += 1
				show()
			else
				finish(true)
			end
		end,
		Parent = frame,
	})
	UIKit.Button({
		Text = "Skip",
		Size = UDim2.fromOffset(90, 36),
		Position = UDim2.new(1, -16, 0, 16),
		AnchorPoint = Vector2.new(1, 0),
		Gradient = "Panel",
		MaxTextSize = 18,
		OnClick = function()
			finish(false)
		end,
		Parent = frame,
	})

	local shown = false
	ProfileController.Observe(function(data)
		if not shown and data.TutorialDone == false then
			shown = true
			index = 1
			show()
			task.delay(1.5, function()
				UIKit.Show(frame)
			end)
		end
	end)
end

function WelcomeUI.Open()
	index = 1
	show()
	UIKit.Show(frame)
end

return WelcomeUI
