--[[
	CodesUI — Chess VS Checkers!
	🎟️ პრომო კოდის შეყვანა → REDEEM.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local CodesUI = {}

local win
local box: TextBox
local resultLabel: TextLabel

local function redeem()
	local code = box.Text
	if code == "" then
		return
	end
	local r = ProfileController.Invoke("RedeemCode", code)
	resultLabel.Text = r.Message or ""
	resultLabel.TextColor3 = if r.Ok then UIKit.Colors.Green else Color3.fromRGB(220, 110, 110)
	if r.Ok then
		Notifications.Toast(r.Message, "Reward", 4)
		box.Text = ""
	end
end

function CodesUI.Init()
	win = UIKit.Window("Codes", "🎟️ CODES", Vector2.new(560, 330), "Purple")
	UIKit.Label({ Text = "Enter a code for FREE rewards! 🎁", Size = UDim2.new(1, 0, 0, 32), Position = UDim2.fromOffset(0, 16), MaxTextSize = 24, Parent = win.Content })
	local frame = UIKit.Panel({ Size = UDim2.new(1, -60, 0, 60), Position = UDim2.new(0.5, 0, 0, 66), AnchorPoint = Vector2.new(0.5, 0), Gradient = false, Color = Color3.fromRGB(16, 16, 16), Parent = win.Content })
	box = UIKit.New("TextBox", {
		Size = UDim2.new(1, -24, 1, -12),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Font = UIKit.Theme.Fonts.Title,
		PlaceholderText = "TYPE CODE HERE",
		PlaceholderColor3 = Color3.fromRGB(123, 123, 123),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		ClearTextOnFocus = false,
		Parent = frame,
	})
	box.FocusLost:Connect(function(enter)
		if enter then
			redeem()
		end
	end)
	UIKit.Button({ Text = "✅ REDEEM", Size = UDim2.fromOffset(240, 58), Position = UDim2.new(0.5, 0, 0, 146), AnchorPoint = Vector2.new(0.5, 0), Gradient = "Green", MaxTextSize = 26, OnClick = redeem, Parent = win.Content })
	resultLabel = UIKit.Label({ Text = "💡 New codes come with every update — join our Roblox group!", Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 216), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = win.Content })
end

function CodesUI.Open()
	win.Open()
end

return CodesUI
