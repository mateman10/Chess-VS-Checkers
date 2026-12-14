--[[
	AdminUI — Chess VS Checkers!
	🛠️ ადმინ პანელი (ჩანს მხოლოდ თამაშის შემქმნელს / ადმინებს).
	მოთამაშის სახელი → Game Pass-ის მიცემა ან წართმევა (ერთი ან ყველა).
	სერვერი ყველაფერს თავად ამოწმებს — ჩვეულებრივ მოთამაშეს ამის გამოყენება არ შეუძლია.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GamePassConfig = require(Shared.Config.GamePassConfig)

local UI = script.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)

local AdminUI = {}

local win
local box: TextBox
local resultLabel: TextLabel
local revokeMode = false
local modeButton

local ORDER = { "VIP", "DoubleCoins", "EmoteParty", "RoyalSkins", "PartyHost" }

local function send(passKey: string)
	local name = box.Text
	if name == "" then
		resultLabel.Text = "Type a player's username first."
		return
	end
	resultLabel.Text = "⏳ ..."
	local ok, r = pcall(function()
		return UIKit.Remote("AdminAction"):InvokeServer({ Action = if revokeMode then "Revoke" else "Grant", Target = name, Pass = passKey })
	end)
	if not ok or type(r) ~= "table" then
		resultLabel.Text = "Connection problem — try again."
		return
	end
	resultLabel.Text = r.Message or ""
	resultLabel.TextColor3 = if r.Ok then UIKit.Colors.Green else UIKit.Colors.Danger
	if r.Ok then
		Notifications.Toast(r.Message, "Success", 3)
	end
end

-- 📐 ზუსტი განლაგება (Content = 530 × 360):
--   6–28 წარწერა · 30–76 სახელის ველი · 88–130 რეჟიმი + ME · 144–246 პასები (3 სვეტი × 2 რიგი) · 260–330 შედეგი
local function build()
	win = UIKit.Window("Admin", "🛠️ ADMIN", Vector2.new(560, 410), "Purple")
	win.Frame.Position = UDim2.fromScale(0.5, 0.56) -- ზედა ზოლს (მონეტები / დონე) არ ეფარება
	local c = win.Content
	UIKit.Label({ Text = "Player username", Size = UDim2.fromOffset(530, 22), Position = UDim2.fromOffset(0, 6), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = c })
	local field = UIKit.Panel({ Size = UDim2.fromOffset(530, 46), Position = UDim2.fromOffset(0, 30), AnchorPoint = Vector2.zero, Gradient = false, Color = Color3.fromRGB(16, 16, 16), Parent = c })
	box = UIKit.New("TextBox", {
		Size = UDim2.new(1, -24, 1, -12),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Font = UIKit.Theme.Fonts.Bold,
		PlaceholderText = "type a username…",
		PlaceholderColor3 = Color3.fromRGB(110, 110, 110),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Parent = field,
	})

	modeButton = UIKit.Button({
		Text = "MODE: ✅ GIVE",
		Size = UDim2.fromOffset(350, 42),
		Position = UDim2.fromOffset(0, 88),
		Gradient = "Green",
		MaxTextSize = 20,
		OnClick = function()
			revokeMode = not revokeMode
			modeButton.Label.Text = if revokeMode then "MODE: 🗑️ REMOVE" else "MODE: ✅ GIVE"
		end,
		Parent = c,
	})
	UIKit.Button({
		Text = "👤 ME",
		Size = UDim2.fromOffset(166, 42),
		Position = UDim2.fromOffset(364, 88),
		Gradient = "Panel",
		MaxTextSize = 20,
		OnClick = function()
			box.Text = Players.LocalPlayer.Name
		end,
		Parent = c,
	})

	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(530, 102), Position = UDim2.fromOffset(0, 144), Parent = c })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(170, 46),
		CellPadding = UDim2.fromOffset(10, 10),
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	local short = { VIP = "👑 VIP", DoubleCoins = "💰 x2 Coins", EmoteParty = "🎉 Emotes", RoyalSkins = "💎 Royal Skins", PartyHost = "🎊 Party Host" }
	for i, key in ORDER do
		if type(GamePassConfig[key]) == "table" then
			UIKit.Button({
				Text = short[key] or key,
				Size = UDim2.fromOffset(170, 46),
				Gradient = "Panel",
				LayoutOrder = i,
				MaxTextSize = 18,
				OnClick = function()
					send(key)
				end,
				Parent = grid,
			})
		end
	end
	UIKit.Button({
		Text = "⭐ ALL",
		Size = UDim2.fromOffset(170, 46),
		Gradient = "Gold",
		TextColor = Color3.fromRGB(30, 24, 20),
		LayoutOrder = 99,
		MaxTextSize = 20,
		OnClick = function()
			send("ALL")
		end,
		Parent = grid,
	})

	resultLabel = UIKit.Label({
		Text = "Pick a mode, type a username, then press a pass. Saved forever.",
		Size = UDim2.fromOffset(530, 60),
		Position = UDim2.fromOffset(0, 262),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		MaxTextSize = 17,
		Parent = c,
	})
end

function AdminUI.Init()
	if not win then
		build()
	end
end

function AdminUI.Open()
	if not Players.LocalPlayer:GetAttribute("IsAdmin") then
		return
	end
	if not win then
		build()
	end
	win.Open()
end

return AdminUI
