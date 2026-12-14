--[[
	ShopUI — Chess VS Checkers!
	🛒 მაღაზია: სკინები (3D Preview), დაფები, BONK ეფექტები, ცეკვები, ემოციები, Boosters, ⚡ უნარები, 💳 Game Passes.
	BuildCard() — იგივე ბარათები გამოიყენება 🎒 ინვენტარშიც.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local GamePassConfig = require(Shared.Config.GamePassConfig)
local PieceFactory = require(Shared.Visual.PieceFactory)
local BoardThemes = require(Shared.Visual.BoardThemes)
local Format = require(Shared.Util.Format)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local player = Players.LocalPlayer

local ShopUI = {}

local win
local tabs
local scroll: ScrollingFrame
local currentTab = "ChessSkins"
local spinners = {} -- { { Model, Base } }

local PASS_INFO = {
	VIP = { Emoji = "👑", Lines = { "+20% Coins", "VIP Lounge & golden table", "Golden nameplate + chat tag", "Daily VIP chest" } },
	DoubleCoins = { Emoji = "💰", Lines = { "x2 Coins from everything", "Unlock skins twice as fast" } },
	EmoteParty = { Emoji = "🎉", Lines = { "8 animated party emotes", "🎺 🕺 😂 🤯 🐔 🌮 💤 🎉" } },
	RoyalSkins = { Emoji = "💎", Lines = { "Royal Bronze (chess)", "Iron Shield (checkers)", "Royal Walnut board + Golden Bonk" } },
	PartyHost = { Emoji = "🎊", Lines = { "Host Party tables", "Your own rules!", "Friends join FREE" } },
}
local PASS_ORDER = { "VIP", "DoubleCoins", "EmoteParty", "RoyalSkins", "PartyHost" }

---------------------------------------------------------------------------
-- 🖼️ Preview
---------------------------------------------------------------------------
local function viewport(parent: Instance, category: string, id: string)
	local vp = UIKit.New("ViewportFrame", {
		Name = "Preview",
		Size = UDim2.new(1, -16, 0, 108),
		Position = UDim2.fromOffset(8, 8),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(190, 190, 190),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1.5, -1),
		Parent = parent,
	})
	local cam = Instance.new("Camera")
	cam.FieldOfView = 35
	cam.Parent = vp
	vp.CurrentCamera = cam
	local holder = Instance.new("Model")
	holder.Name = "Holder"
	if category == "ChessSkins" then
		local a = PieceFactory.Build("King", id, nil)
		a:PivotTo(CFrame.new(-0.9, 0, 0))
		a.Parent = holder
		local b = PieceFactory.Build("Knight", id, nil)
		b:PivotTo(CFrame.new(1.1, 0, 0.3) * CFrame.Angles(0, math.rad(-40), 0))
		b.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 2.4, 7.5), Vector3.new(0, 1.4, 0))
	elseif category == "CheckerSkins" then
		local a = PieceFactory.Build("Dame", id, { Stack = 2 })
		a:PivotTo(CFrame.new(-0.95, 0, 0))
		a.Parent = holder
		local b = PieceFactory.Build("Man", id, nil)
		b:PivotTo(CFrame.new(1.05, 0, 0.2))
		b.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.2, 5.5), Vector3.new(0, 0.5, 0))
	elseif category == "Boards" then
		local theme = BoardThemes.Get(id)
		for x = -1, 1 do
			for z = -1, 1 do
				local p = Instance.new("Part")
				p.Size = Vector3.new(1.6, 0.3, 1.6)
				p.Anchored = true
				p.CFrame = CFrame.new(x * 1.6, 0, z * 1.6)
				local dark = (x + z) % 2 == 0
				p.Color = if dark then theme.Dark else theme.Light
				p.Material = if dark then theme.DarkMat else theme.LightMat
				p.Parent = holder
			end
		end
		local frame = Instance.new("Part")
		frame.Size = Vector3.new(5.4, 0.25, 5.4)
		frame.Anchored = true
		frame.CFrame = CFrame.new(0, -0.1, 0)
		frame.Color = theme.Frame
		frame.Material = theme.FrameMat
		frame.Parent = holder
		local glow = frame:Clone()
		glow.Size = Vector3.new(5.6, 0.1, 5.6)
		glow.CFrame = CFrame.new(0, -0.25, 0)
		glow.Color = theme.Glow
		glow.Material = Enum.Material.SmoothPlastic
		glow.Parent = holder
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 6, 6.5), Vector3.new(0, 0, 0))
	end
	holder.Parent = vp
	table.insert(spinners, { Model = holder, Base = holder:GetPivot() })
	return vp
end

---------------------------------------------------------------------------
-- 🃏 ბარათი
---------------------------------------------------------------------------
local function rarityColor(r: string?): Color3
	local def = ShopCatalog.Rarities[r or "Common"] or ShopCatalog.Rarities.Common
	return Color3.fromHex(def.Color)
end

local function act(payload)
	local result = ProfileController.Invoke("ShopRequest", payload)
	Notifications.Toast(result.Message or "", if result.Ok then "Success" else "Error", 2.5)
	return result
end

local function promptPass(key: string)
	local def = GamePassConfig[key]
	if not def or def.Id == 0 then
		Notifications.Toast("🚧 This Game Pass isn't set up yet.", "Info", 3)
		return
	end
	MarketplaceService:PromptGamePassPurchase(player, def.Id)
end
ShopUI.PromptPass = promptPass

-- mode = "Shop" | "Inventory"
function ShopUI.BuildCard(parent: Instance, category: string, item, mode: string, order: number)
	local data = ProfileController.Get()
	local cat = ShopCatalog.GetCategory(category)
	local owned = ProfileController.Owns(category, item.Id)
	local equipped = cat and cat.Equip and data and data.Equipped[cat.Equip] == item.Id

	local card = UIKit.Panel({
		Name = item.Id,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = if equipped then Color3.new(1, 1, 1) else rarityColor(item.Rarity),
		StrokeThickness = if equipped then 4 else 3,
		LayoutOrder = order,
		Parent = parent,
	})
	if category == "ChessSkins" or category == "CheckerSkins" or category == "Boards" then
		viewport(card, category, item.Id)
	else
		UIKit.Label({ Text = item.Emoji or "⭐", Size = UDim2.new(1, -16, 0, 96), Position = UDim2.fromOffset(8, 14), Stroke = false, Parent = card })
	end
	UIKit.Label({ Text = item.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 118), MaxTextSize = 20, Parent = card })
	UIKit.Label({
		Text = string.upper(item.Rarity or "Common"),
		Size = UDim2.new(1, -12, 0, 16),
		Position = UDim2.fromOffset(6, 144),
		Font = UIKit.Theme.Fonts.Black,
		Color = rarityColor(item.Rarity),
		MaxTextSize = 13,
		Parent = card,
	})
	local info = item.Description or (item.Unlock and item.Unlock.Text) or ""
	if category == "Boosters" and data then
		info = (item.Description or "") .. "\nYou have: " .. (data.Boosters[item.Id] or 0)
	end
	if info ~= "" then
		UIKit.Label({ Text = info, Size = UDim2.new(1, -12, 0, 28), Position = UDim2.fromOffset(6, 160), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 13, Parent = card })
	end

	local btnText, grad, onClick = "", "Panel", nil
	if category == "Boosters" then
		btnText = (if item.Currency == "Gems" then "💎 " else "💰 ") .. Format.Commas(item.Price)
		grad = "Green"
		onClick = function()
			act({ Action = "Buy", Category = category, Id = item.Id })
		end
	elseif owned then
		if cat and cat.Equip then
			if equipped then
				btnText, grad = "✅ EQUIPPED", "Panel"
			else
				btnText, grad = "EQUIP", "Purple"
				onClick = function()
					act({ Action = "Equip", Category = category, Id = item.Id })
				end
			end
		else
			btnText, grad = "✅ OWNED", "Panel"
		end
	elseif item.Pass then
		btnText, grad = "🎟️ GET PASS", "Gold"
		onClick = function()
			promptPass(item.Pass)
		end
	elseif item.Unlock or not item.Price then
		btnText, grad = "🔒 LOCKED", "Panel"
	else
		local currency = item.Currency or "Coins"
		local balance = data and (if currency == "Gems" then data.Gems else data.Coins) or 0
		btnText = (if currency == "Gems" then "💎 " else "💰 ") .. Format.Commas(item.Price)
		grad = if balance >= item.Price then "Green" else "Danger"
		onClick = function()
			act({ Action = "Buy", Category = category, Id = item.Id })
		end
	end
	if mode == "Inventory" and not owned and category ~= "Boosters" then
		return card
	end
	local b = UIKit.Button({
		Text = btnText,
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -44),
		Gradient = grad,
		MaxTextSize = 18,
		OnClick = onClick,
		Parent = card,
	})
	if not onClick then
		b:SetEnabled(false)
	end
	return card
end

---------------------------------------------------------------------------
-- 🛍️ გვერდები
---------------------------------------------------------------------------
local function clear()
	table.clear(spinners)
	for _, c in scroll:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function abilityCard(def, id: string, order: number)
	local owned = ProfileController.Owns("Abilities", id)
	local data = ProfileController.Get()
	local card = UIKit.Panel({
		Name = id,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = if def.Ultimate then UIKit.Colors.Gold else UIKit.Colors[def.Side],
		LayoutOrder = order,
		Parent = scroll,
	})
	UIKit.Label({ Text = def.Icon, Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 10), Stroke = false, Parent = card })
	UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 84), MaxTextSize = 20, Parent = card })
	UIKit.Label({ Text = (if def.Side == "Chess" then "👑 " else "") .. def.Type .. " · ⚡" .. def.Cost .. (if def.Ultimate then " · ULT" else ""), Size = UDim2.new(1, -12, 0, 16), Position = UDim2.fromOffset(6, 110), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.Energy, MaxTextSize = 13, Parent = card })
	UIKit.Label({ Text = def.Description, Size = UDim2.new(1, -12, 0, 50), Position = UDim2.fromOffset(6, 128), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 13, Parent = card })
	local text, grad, onClick = "✅ UNLOCKED", "Panel", nil
	if not owned then
		local enough = data and data.Coins >= def.Unlock.Coins
		text = string.format("💰 %s  (or Lv %d)", Format.Commas(def.Unlock.Coins), def.Unlock.Level)
		grad = if enough then "Green" else "Danger"
		onClick = function()
			local r = ProfileController.Invoke("ShopRequest", { Action = "BuyAbility", Id = id })
			Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 2.5)
		end
	end
	local b = UIKit.Button({ Text = text, Size = UDim2.new(1, -20, 0, 36), Position = UDim2.new(0, 10, 1, -44), Gradient = grad, MaxTextSize = 15, OnClick = onClick, Parent = card })
	if not onClick then
		b:SetEnabled(false)
	end
end

local function passCard(key: string, order: number)
	local def = GamePassConfig[key]
	local info = PASS_INFO[key]
	local owned = ProfileController.HasPass(key)
	local card = UIKit.Panel({
		Name = key,
		Size = UDim2.fromOffset(176, 232),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = "Purple",
		StrokeColor = UIKit.Colors.Gold,
		LayoutOrder = order,
		Parent = scroll,
	})
	UIKit.Label({ Text = info.Emoji, Size = UDim2.new(1, 0, 0, 60), Position = UDim2.fromOffset(0, 8), Stroke = false, Parent = card })
	UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 70), Gradient = "Gold", MaxTextSize = 21, Parent = card })
	UIKit.Label({ Text = "• " .. table.concat(info.Lines, "\n• "), Size = UDim2.new(1, -16, 0, 80), Position = UDim2.fromOffset(8, 98), Font = UIKit.Theme.Fonts.Bold, XAlign = Enum.TextXAlignment.Left, MaxTextSize = 13, Parent = card })
	local b = UIKit.Button({
		Text = if owned then "✅ OWNED" else ("R$ " .. def.Price),
		Size = UDim2.new(1, -20, 0, 36),
		Position = UDim2.new(0, 10, 1, -44),
		Gradient = if owned then "Panel" else "Green",
		MaxTextSize = 18,
		OnClick = if owned then nil else function()
			promptPass(key)
		end,
		Parent = card,
	})
	if owned then
		b:SetEnabled(false)
	end
end

local function render()
	if not win or not win.IsOpen() then
		return
	end
	clear()
	if currentTab == "Passes" then
		for i, key in PASS_ORDER do
			passCard(key, i)
		end
	elseif currentTab == "Abilities" then
		local i = 0
		for _, side in { "Chess", "Checkers" } do
			for id, def in AbilityConfig.Abilities do
				if def.Side == side and def.Unlock then
					i += 1
					abilityCard(def, id, i + (if def.Ultimate then 50 else 0) + (if side == "Checkers" then 100 else 0))
				end
			end
		end
	else
		for i, item in ShopCatalog.Items[currentTab] or {} do
			ShopUI.BuildCard(scroll, currentTab, item, "Shop", i)
		end
	end
end

function ShopUI.Init()
	win = UIKit.Window("Shop", "🛒 SHOP", Vector2.new(960, 600), "Gold")
	local tabDefs = {}
	for _, c in ShopCatalog.Categories do
		if c.Id ~= "Titles" then
			table.insert(tabDefs, { Id = c.Id, Text = c.Icon .. " " .. c.Name })
		end
	end
	table.insert(tabDefs, { Id = "Passes", Text = "💳 Passes" })
	tabs = UIKit.Tabs(win.Content, tabDefs, function(id)
		currentTab = id
		render()
	end, 158)
	scroll = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -62), UDim2.fromOffset(0, 60))
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(176, 232),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = scroll,
	})
	UIKit.Padding(scroll, 6)
	win.OnOpen = function()
		tabs.Select(currentTab)
	end
	ProfileController.Changed:Connect(function()
		if win.IsOpen() then
			render()
		end
	end)
	RunService.RenderStepped:Connect(function()
		if not win.IsOpen() then
			return
		end
		local angle = os.clock() * 0.8
		for _, s in spinners do
			if s.Model.Parent then
				s.Model:PivotTo(s.Base * CFrame.Angles(0, angle, 0))
			end
		end
	end)
end

function ShopUI.Open(tab: string?)
	if tab then
		currentTab = tab
	end
	win.Open()
end

function ShopUI.Close()
	win.Close()
end

-- სხვა მოდულებისთვის (InventoryUI)
ShopUI.Viewport = viewport
ShopUI.Spinners = spinners

return ShopUI
