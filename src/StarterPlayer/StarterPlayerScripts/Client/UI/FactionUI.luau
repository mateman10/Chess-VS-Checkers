--[[
	FactionUI — Chess VS Checkers!
	⚔️ Faction War: ყოველკვირეული ბრძოლა — Team Chess vs Team Checkers.
	აირჩიე გუნდი (კვირაში ერთხელ) → შენი ყოველი მოგება ითვლება გუნდისთვის → გამარჯვებულებს 5 💎 + ტიტული.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local FactionUI = {}

local win
local scoreLabel: TextLabel
local barChess: Frame
local barCheckers: Frame
local teamLabel: TextLabel
local endsLabel: TextLabel
local chooseRow: Frame

local function render()
	local data = ProfileController.Get()
	local status = ProfileController.Faction
	local chess = (status and status.Chess) or (data and data.Faction and data.Faction.Totals.Chess) or 0
	local checkers = (status and status.Checkers) or (data and data.Faction and data.Faction.Totals.Checkers) or 0
	local total = math.max(1, chess + checkers)
	scoreLabel.Text = string.format("👑 %d   VS   %d ", chess, checkers)
	barChess.Size = UDim2.fromScale(math.max(0.02, chess / total), 1)
	barCheckers.Size = UDim2.fromScale(math.max(0.02, checkers / total), 1)
	local endsIn = (status and status.EndsIn) or (data and data.Faction and data.Faction.EndsIn) or 0
	endsLabel.Text = string.format("⏰ Ends in %dd %dh · Winners get %d 💎 + ⚔️ Faction Champion title", endsIn // 86400, (endsIn % 86400) // 3600, data and data.Faction and data.Faction.Reward or 5)
	local team = data and data.Faction and data.Faction.Team or ""
	chooseRow.Visible = team == ""
	teamLabel.Text = if team == "Chess" then "You fight for 👑 TEAM CHESS! Win matches to help!"
		elseif team == "Checkers" then "You fight for TEAM CHECKERS! Win matches to help!"
		else "Pick your team for this week:"
end

local function choose(team: string)
	local r = ProfileController.Invoke("ChooseFaction", team)
	Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 3)
end

function FactionUI.Init()
	win = UIKit.Window("Faction", "⚔️ FACTION WAR", Vector2.new(760, 460), "Danger")
	UIKit.Label({ Text = "Which is better — CHESS or CHECKERS? Prove it! 💥", Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 12), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 22, Parent = win.Content })
	scoreLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 50), Gradient = "Gold", StrokeThickness = 4, Parent = win.Content })
	local bar = UIKit.New("Frame", { Size = UDim2.new(1, -60, 0, 30), Position = UDim2.fromOffset(30, 116), BackgroundTransparency = 1, ClipsDescendants = true, Parent = win.Content })
	UIKit.Corner(bar, UDim.new(1, 0))
	UIKit.List(bar, 0, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left)
	barChess = UIKit.New("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 1, Parent = bar })
	UIKit.Gradient(barChess, "Chess", 0)
	barCheckers = UIKit.New("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 2, Parent = bar })
	UIKit.Gradient(barCheckers, "Checkers", 180)
	endsLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 156), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = win.Content })
	teamLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 196), MaxTextSize = 24, Parent = win.Content })
	chooseRow = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 120), Position = UDim2.fromOffset(0, 240), Parent = win.Content })
	UIKit.List(chooseRow, 20, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	UIKit.Button({ Text = "👑 TEAM CHESS", Size = UDim2.fromOffset(300, 96), Gradient = "Chess", LayoutOrder = 1, MaxTextSize = 30, OnClick = function()
		choose("Chess")
	end, Parent = chooseRow })
	UIKit.Button({ Text = "TEAM CHECKERS", Size = UDim2.fromOffset(300, 96), Gradient = "Checkers", LayoutOrder = 2, MaxTextSize = 30, OnClick = function()
		choose("Checkers")
	end, Parent = chooseRow })
	win.OnOpen = render
	ProfileController.Changed:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
	ProfileController.FactionChanged:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
end

function FactionUI.Open()
	win.Open()
end

return FactionUI
