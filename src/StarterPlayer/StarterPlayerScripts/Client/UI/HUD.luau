--[[
	HUD — Chess VS Checkers!
	ლობის მთავარი ეკრანი:
	  • ზედა ზოლი: 💰 Coins · 💎 Gems · ⭐ დონე + XP ზოლი · 🏆 Trophies + რანგი
	  • მარცხენა მენიუ: 🛒 SHOP · 🎒 ITEMS · 📜 QUESTS · 🎁 DAILY · 🎟️ CODES · ⚔️ FACTION · ⚙️ SETTINGS
	  • 👑 VIP ჩატის ტეგი
	მატჩის დროს იმალება.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared.Util.Format)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local PlayMenu = require(UI.PlayMenu)
local ShopUI = require(UI.ShopUI)
local InventoryUI = require(UI.InventoryUI)
local QuestsUI = require(UI.QuestsUI)
local DailyRewardUI = require(UI.DailyRewardUI)
local CodesUI = require(UI.CodesUI)
local SettingsUI = require(UI.SettingsUI)
local FactionUI = require(UI.FactionUI)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local HUD = {}

local screen: ScreenGui
local topBar: Frame
local menu: Frame
local player = game:GetService("Players").LocalPlayer
local coinsLabel: TextLabel
local gemsLabel: TextLabel
local levelLabel: TextLabel
local xpFill: Frame
local trophyLabel: TextLabel
local badges = {}
local lastCoins, lastGems = nil, nil

local function pill(name: string, width: number, gradient: string, order: number)
	local p = UIKit.Panel({
		Name = name,
		Size = UDim2.fromOffset(width, 50),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = gradient,
		StrokeColor = UIKit.Colors.Outline,
		StrokeThickness = 3,
		Corner = UDim.new(1, 0),
		LayoutOrder = order,
		Parent = topBar,
	})
	local label = UIKit.Label({ Name = "Value", Text = "…", Size = UDim2.new(1, -60, 1, -10), Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 26, Parent = p })
	return p, label
end

local function plus(parent: Instance, onClick)
	UIKit.Button({
		Text = "+",
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.new(1, -7, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Green",
		Corner = UDim.new(1, 0),
		MaxTextSize = 24,
		OnClick = onClick,
		Parent = parent,
	})
end

local function bump(label: TextLabel)
	local s = label:FindFirstChild("Bump") or UIKit.New("UIScale", { Name = "Bump", Parent = label })
	s.Scale = 1.25
	TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function menuButton(id: string, icon: string, text: string, gradient: string, order: number, onClick)
	local holder = UIKit.New("Frame", { Name = id, BackgroundTransparency = 1, Size = UDim2.fromOffset(92, 84), LayoutOrder = order, Parent = menu })
	local b = UIKit.Button({
		Name = "Button",
		Text = icon,
		Size = UDim2.fromOffset(76, 62),
		Position = UDim2.fromOffset(8, 0),
		Gradient = gradient,
		Corner = UDim.new(0, 16),
		MaxTextSize = 36,
		OnClick = onClick,
		Parent = holder,
	})
	UIKit.Label({ Text = text, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 64), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, Parent = holder })
	local badge = UIKit.New("Frame", {
		Name = "Badge",
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.fromOffset(70, -6),
		BackgroundColor3 = UIKit.Colors.Danger,
		Visible = false,
		ZIndex = 5,
		Parent = holder,
	})
	UIKit.Corner(badge, UDim.new(1, 0))
	UIKit.Stroke(badge, Color3.new(1, 1, 1), 2)
	local badgeText = UIKit.Label({ Text = "!", Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, ZIndex = 6, MaxTextSize = 16, Parent = badge })
	badges[id] = { Frame = badge, Text = badgeText }
	return b
end

local function setBadge(id: string, value)
	local b = badges[id]
	if not b then
		return
	end
	if value and value ~= 0 and value ~= false then
		b.Frame.Visible = true
		b.Text.Text = if type(value) == "number" then tostring(value) else "!"
		if not b.Pulsing then
			b.Pulsing = true
			local s = UIKit.New("UIScale", { Parent = b.Frame })
			TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.2 }):Play()
		end
	else
		b.Frame.Visible = false
	end
end

local function update(data)
	if lastCoins and data.Coins > lastCoins then
		bump(coinsLabel)
	end
	if lastGems and data.Gems > lastGems then
		bump(gemsLabel)
	end
	lastCoins, lastGems = data.Coins, data.Gems
	coinsLabel.Text = "💰 " .. Format.Commas(data.Coins)
	gemsLabel.Text = "💎 " .. Format.Commas(data.Gems)
	levelLabel.Text = "⭐ Lv " .. data.Level
	TweenService:Create(xpFill, TweenInfo.new(0.4), { Size = UDim2.fromScale(math.clamp(data.XP / math.max(1, data.XPNeeded), 0, 1), 1) }):Play()
	trophyLabel.Text = "🏆 " .. Format.Commas(data.Trophies) -- რანგის მედალი (🥉) მოხსნილია
	setBadge("Quests", data.Quests and data.Quests.Claimable or 0)
	setBadge("Daily", data.Daily and data.Daily.CanClaim)
	setBadge("Faction", data.Faction and data.Faction.CanChoose)
end

function HUD.Init()
	screen = UIKit.GetScreen("HUD", 5)
	-- 🏷️ ვერსია (ქვედა მარცხენა კუთხე) — ინსტალაციის შესამოწმებლად
	local GameConfigV = require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig)
	local ver = Instance.new("TextLabel")
	ver.Name = "Version"
	ver.BackgroundTransparency = 1
	ver.AnchorPoint = Vector2.new(0, 1)
	ver.Position = UDim2.new(0, 8, 1, -4)
	ver.Size = UDim2.fromOffset(160, 16)
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = 12
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextColor3 = Color3.fromRGB(184, 176, 164)
	ver.TextTransparency = 0.3
	ver.Text = "v" .. GameConfigV.Version
	ver.ZIndex = 50
	ver.Parent = screen

	topBar = UIKit.New("Frame", { Name = "TopBar", BackgroundTransparency = 1, Size = UDim2.new(1, -400, 0, 56), Position = UDim2.new(0.5, 0, 0, 10), AnchorPoint = Vector2.new(0.5, 0), Parent = screen })
	UIKit.List(topBar, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local coinsPill
	coinsPill, coinsLabel = pill("Coins", 190, "Gold", 1)
	plus(coinsPill, function()
		ShopUI.Open("Passes")
	end)
	local gemsPill
	gemsPill, gemsLabel = pill("Gems", 160, "Purple", 2)
	plus(gemsPill, function()
		ShopUI.Open("Passes")
	end)
	local levelPill
	levelPill, levelLabel = pill("Level", 170, "Chess", 3)
	levelLabel.Size = UDim2.new(1, -24, 0, 26)
	levelLabel.Position = UDim2.new(0, 14, 0, 4)
	levelLabel.AnchorPoint = Vector2.zero
	local xpBack = UIKit.New("Frame", { Size = UDim2.new(1, -28, 0, 9), Position = UDim2.new(0, 14, 1, -15), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = levelPill })
	UIKit.Corner(xpBack, UDim.new(1, 0))
	xpFill = UIKit.New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = xpBack })
	UIKit.Corner(xpFill, UDim.new(1, 0))
	UIKit.Gradient(xpFill, "Green", 0)
	local _, t = pill("Trophies", 180, "Checkers", 4)
	trophyLabel = t

	-- 🧭 მენიუ: 3 სვეტი × 4 რიგი (ყველა ღილაკი ჩანს ნებისმიერ ეკრანზე)
	menu = UIKit.New("Frame", { Name = "Menu", BackgroundTransparency = 1, Size = UDim2.fromOffset(292, 372), Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Parent = screen })
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(92, 86),
		CellPadding = UDim2.fromOffset(6, 6),
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = menu,
	})
	menuButton("Shop", "🛒", "SHOP", "Gold", 1, function()
		ShopUI.Open()
	end)
	menuButton("Items", "🎒", "ITEMS", "Purple", 2, function()
		InventoryUI.Open()
	end)
	menuButton("Quests", "📜", "QUESTS", "Green", 3, function()
		QuestsUI.Open()
	end)
	menuButton("Daily", "🎁", "DAILY", "Checkers", 4, function()
		DailyRewardUI.Open()
	end)
	menuButton("Codes", "🔑", "CODES", "Chess", 5, function()
		CodesUI.Open()
	end)
	menuButton("Faction", "⚔️", "FACTION", "Danger", 6, function()
		FactionUI.Open()
	end)
	-- 🎯 პროგრესი: Season Pass, მიღწევები, რეიტინგი, პროფილი
	local ProgressUI = require(UI.ProgressUI)
	menuButton("Season", "🎟️", "PASS", "Gold", 10, function()
		ProgressUI.Open("Season")
	end)
	menuButton("Achievements", "🏅", "AWARDS", "Green", 11, function()
		ProgressUI.Open("Achievements")
	end)
	menuButton("Ranked", "🏆", "RANKED", "Checkers", 12, function()
		ProgressUI.Open("Ranked")
	end)
	menuButton("Profile", "👤", "PROFILE", "Chess", 13, function()
		ProgressUI.Open("Profile")
	end)
	menuButton("Settings", "⚙️", "SETTINGS", "Panel", 20, function()
		SettingsUI.Open()
	end)
	-- 🛠️ ადმინ პანელი (მხოლოდ შემქმნელს / ადმინებს ჩანს)
	menuButton("Admin", "🛠️", "ADMIN", "Purple", 99, function()
		require(UI.AdminUI).Open()
	end)
	local adminHolder = menu:FindFirstChild("Admin")
	local function refreshAdmin()
		if adminHolder then
			adminHolder.Visible = player:GetAttribute("IsAdmin") == true
		end
	end
	refreshAdmin()
	player:GetAttributeChangedSignal("IsAdmin"):Connect(refreshAdmin)

	ProfileController.Observe(update)

	PlayMenu.InMatchChanged:Connect(function(inMatch)
		screen.Enabled = not inMatch
		if inMatch then
			UIKit.CloseAllWindows()
		end
	end)

	-- 👑 VIP ჩატის ტეგი (ახალი TextChatService)
	pcall(function()
		TextChatService.OnIncomingMessage = function(message: TextChatMessage)
			local props = Instance.new("TextChatMessageProperties")
			local source = message.TextSource
			if source then
				local p = Players:GetPlayerByUserId(source.UserId)
				if p and p:GetAttribute("Pass_VIP") then
					props.PrefixText = "<font color='#E6E6E6'>[👑 VIP]</font> " .. message.PrefixText
				end
			end
			return props
		end
	end)
end

return HUD
