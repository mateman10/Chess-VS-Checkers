--[[
	PlayMenu — Chess VS Checkers!
	• დიდი „▶ PLAY“ ღილაკი ეკრანის ქვემოთ
	• Play ფანჯარა 3 ჩანართით: ⚡ Quick Match | 🤖 Vs Bot | 💺 Tables
	• რიგის სტატუსი („Searching… 0:12“) + „ითამაშე ბოტთან, სანამ ველოდებით?“ შეთავაზება
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BotConfig = require(Shared.Config.BotConfig)
local GameConfig = require(Shared.Config.GameConfig)
local Format = require(Shared.Util.Format)

local UI = script.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(UI.Parent:WaitForChild("Controllers"):WaitForChild("ProfileController"))
local GamePassConfig = require(Shared.Config.GamePassConfig)
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer

local PlayMenu = {}
PlayMenu.InMatchChanged = require(Shared.Util.Signal).new()

local screen: ScreenGui
local playButton
local panel: Frame
local tabs = {}
local pages = {}
local queuePill: Frame
local queueText: TextLabel
local offerModal: Frame

local selectedQuickSide = "Any"
local selectedBot = "Easy"
local selectedBotSide = "Random"
local quickSideButtons = {}
local botCards = {}
local botSideButtons = {}
local tableListFrame: Frame
local inMatch = false
local queued = false
local boosterChoice = { EnergyDrink = false, BonusShield = false }
local boosterButtons = {}
local partyList: ScrollingFrame
local hostPanel: Frame
local partyRules = { TurnTime = 30, Mystery = false, StartEnergy = 2, Collapse = false, Side = "Any" }
local hostButtons = {}
local hostingOpen = false

local SIDE_GRADIENT = { Chess = "Chess", Checkers = "Checkers", Any = "Purple", Random = "Purple" }

---------------------------------------------------------------------------
-- დამხმარე: მხარის ასარჩევი ღილაკები
---------------------------------------------------------------------------
local function sideSelector(parent: Instance, options, onPick, store)
	local row = UIKit.New("Frame", {
		Name = "Sides",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 74),
		Parent = parent,
	})
	UIKit.List(row, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i, opt in options do
		local b = UIKit.Button({
			Name = opt.Id,
			Text = opt.Text,
			Size = UDim2.fromOffset(170, 64),
			Gradient = SIDE_GRADIENT[opt.Id],
			LayoutOrder = i,
			MaxTextSize = 24,
			OnClick = function()
				onPick(opt.Id)
			end,
			Parent = row,
		})
		store[opt.Id] = b
	end
	return row
end

local function refreshSides(store, selected)
	for id, b in store do
		b:SetSelected(id == selected)
		b.Instance.BackgroundTransparency = if id == selected then 0 else 0.25
	end
end

---------------------------------------------------------------------------
-- ჩანართები
---------------------------------------------------------------------------
local function showTab(name: string)
	for n, page in pages do
		page.Visible = n == name
	end
	for n, b in tabs do
		b:SetSelected(n == name)
		b:SetGradient(if n == name then "Gold" else "Panel")
	end
end

local function buildQuickPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Quick", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = parent })
	UIKit.List(page, 14)
	UIKit.Label({
		Text = "Battle a real player 1v1!",
		Size = UDim2.new(1, 0, 0, 34),
		Font = UIKit.Theme.Fonts.Title,
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.Label({
		Text = "Pick your team. Win to earn 💰 Coins and 🏆 Trophies!",
		Size = UDim2.new(1, -20, 0, 24),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 2,
		Parent = page,
	})
	local sides = sideSelector(page, {
		{ Id = "Chess", Text = "👑 CHESS" },
		{ Id = "Checkers", Text = "CHECKERS" },
		{ Id = "Any", Text = "🎲 ANY" },
	}, function(id)
		selectedQuickSide = id
		refreshSides(quickSideButtons, id)
	end, quickSideButtons)
	sides.LayoutOrder = 3
	refreshSides(quickSideButtons, selectedQuickSide)

	UIKit.Button({
		Name = "Find",
		Text = "⚡ FIND MATCH",
		Size = UDim2.fromOffset(300, 70),
		Gradient = "Green",
		LayoutOrder = 4,
		MaxTextSize = 34,
		OnClick = function()
			UIKit.Remote("QueueRequest"):FireServer({ Action = "Join", Side = selectedQuickSide })
			PlayMenu.Close()
		end,
		Parent = page,
	})
	UIKit.Label({
		Text = "Nobody online? After 20 seconds you can play a bot while you wait!",
		Size = UDim2.new(1, -40, 0, 22),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 5,
		Parent = page,
	})
	return page
end

local function refreshBots()
	local unlocked = player:GetAttribute("ExpertUnlocked") == true
	for id, card in botCards do
		local level = BotConfig.Levels[id]
		local locked = level.RequiresUnlock and not unlocked
		card.Frame:FindFirstChild("Lock").Visible = locked
		local stroke = card.Frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = if id == selectedBot then Color3.new(1, 1, 1) else Color3.fromHex(level.Color)
			stroke.Thickness = if id == selectedBot then 5 else 3
		end
	end
end

local function buildBotPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Bot", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.List(page, 10)

	local cards = UIKit.New("Frame", {
		Name = "Cards",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 176),
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.List(cards, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)

	for i, id in BotConfig.Order do
		local level = BotConfig.Levels[id]
		local color = Color3.fromHex(level.Color)
		local card = UIKit.New("TextButton", {
			Name = id,
			Size = UDim2.fromOffset(148, 170),
			BackgroundColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			Parent = cards,
		})
		UIKit.Corner(card)
		UIKit.Gradient(card, { color:Lerp(Color3.new(1, 1, 1), 0.15), color:Lerp(Color3.new(0, 0, 0), 0.55) })
		UIKit.Stroke(card, color, 3)
		UIKit.Label({ Text = level.Emoji, Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 6), Stroke = false, Parent = card })
		UIKit.Label({ Text = level.Label, Size = UDim2.new(1, -10, 0, 26), Position = UDim2.new(0, 5, 0, 64), Parent = card })
		UIKit.Label({ Text = level.Name, Size = UDim2.new(1, -10, 0, 20), Position = UDim2.new(0, 5, 0, 90), Font = UIKit.Theme.Fonts.Bold, Parent = card })
		UIKit.Label({
			Text = "💰 +" .. level.Rewards.WinCoins .. " per win",
			Size = UDim2.new(1, -10, 0, 18),
			Position = UDim2.new(0, 5, 0, 114),
			Font = UIKit.Theme.Fonts.Bold,
			Color = UIKit.Colors.Gold,
			Parent = card,
		})
		UIKit.Label({
			Text = level.Description,
			Size = UDim2.new(1, -12, 0, 30),
			Position = UDim2.new(0, 6, 0, 136),
			Font = UIKit.Theme.Fonts.Body,
			Color = UIKit.Colors.TextDim,
			Parent = card,
		})
		local lock = UIKit.New("Frame", {
			Name = "Lock",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.35,
			Visible = false,
			ZIndex = 5,
			Parent = card,
		})
		UIKit.Corner(lock)
		UIKit.Label({ Text = "🔒\nBeat BLAZE", Size = UDim2.new(1, -10, 0.6, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Parent = lock })

		local scale = UIKit.New("UIScale", { Parent = card })
		card.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
		end)
		card.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		card.Activated:Connect(function()
			UIKit.PlaySound("UIClick")
			selectedBot = id
			refreshBots()
		end)
		botCards[id] = { Frame = card }
	end

	local sides = sideSelector(page, {
		{ Id = "Chess", Text = "👑 CHESS" },
		{ Id = "Checkers", Text = "CHECKERS" },
		{ Id = "Random", Text = "🎲 RANDOM" },
	}, function(id)
		selectedBotSide = id
		refreshSides(botSideButtons, id)
	end, botSideButtons)
	sides.LayoutOrder = 2
	refreshSides(botSideButtons, selectedBotSide)

	local boostRow = UIKit.New("Frame", { Name = "Boosters", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 3, Parent = page })
	UIKit.List(boostRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i, def in { { "EnergyDrink", "⚡ Energy Drink" }, { "BonusShield", "🛡️ Bonus Shield" } } do
		boosterButtons[def[1]] = UIKit.Button({
			Name = def[1],
			Text = def[2],
			Size = UDim2.fromOffset(250, 42),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 18,
			OnClick = function()
				local data = ProfileController.Get()
				if not data or (data.Boosters[def[1]] or 0) <= 0 then
					Notifications.Toast("⚗️ No " .. def[2] .. " left — buy more in 🛒 Shop → Boosters!", "Info", 3)
					return
				end
				boosterChoice[def[1]] = not boosterChoice[def[1]]
				PlayMenu.RefreshBoosters()
			end,
			Parent = boostRow,
		})
	end

	UIKit.Button({
		Name = "PlayBot",
		Text = "🤖 PLAY VS BOT",
		Size = UDim2.fromOffset(300, 64),
		Gradient = "Green",
		LayoutOrder = 4,
		MaxTextSize = 32,
		OnClick = function()
			local level = BotConfig.Levels[selectedBot]
			if level.RequiresUnlock and player:GetAttribute("ExpertUnlocked") ~= true then
				Notifications.Toast("🔒 Beat 🔥 BLAZE (HARD) first!", "Error")
				return
			end
			UIKit.Remote("BotMatchRequest"):FireServer({ Level = selectedBot, Side = selectedBotSide, FromQueue = false, Boosters = boosterChoice })
			boosterChoice = { EnergyDrink = false, BonusShield = false }
			PlayMenu.Close()
		end,
		Parent = page,
	})
	refreshBots()
	player:GetAttributeChangedSignal("ExpertUnlocked"):Connect(refreshBots)
	return page
end

local function buildTablesPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Tables", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.List(page, 10)
	UIKit.Label({
		Text = "Play with a friend at a real table!",
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 1,
		Parent = page,
	})
	UIKit.Label({
		Text = "Walk to any table in the lobby and sit on the white (Chess) or black (Checkers) chair.\nWhen both chairs are taken, the match starts! Walk up to a LIVE table and press E to watch.",
		Size = UDim2.new(1, -30, 0, 60),
		Font = UIKit.Theme.Fonts.Body,
		Color = UIKit.Colors.TextDim,
		LayoutOrder = 2,
		Parent = page,
	})
	tableListFrame = UIKit.New("ScrollingFrame", {
		Name = "List",
		Size = UDim2.new(1, -30, 0, 170),
		BackgroundTransparency = 1,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		LayoutOrder = 3,
		Parent = page,
	})
	local grid = UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(250, 48),
		CellPadding = UDim2.fromOffset(10, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tableListFrame,
	})
	grid.Name = "Grid"
	return page
end

local function updateTables(payload)
	if not tableListFrame or type(payload) ~= "table" then
		return
	end
	for _, c in tableListFrame:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for i, t in payload.Tables or {} do
		local row = UIKit.Panel({
			Name = "Table" .. t.Id,
			Size = UDim2.fromOffset(250, 48),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			StrokeColor = if t.Live then UIKit.Colors.Danger else UIKit.Colors.Stroke,
			StrokeThickness = 2,
			LayoutOrder = i,
			Parent = tableListFrame,
		})
		local text
		if t.Live then
			text = "TABLE " .. t.Id .. " — LIVE"
		else
			text = string.format("TABLE %s  👑 %s  %s", t.Id, t.Chess or "—", t.Checkers or "—")
		end
		UIKit.Label({
			Text = text,
			Size = UDim2.new(1, -16, 1, -12),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			XAlign = Enum.TextXAlignment.Left,
			MaxTextSize = 18,
			Parent = row,
		})
	end
end

---------------------------------------------------------------------------
-- 🎉 Party
---------------------------------------------------------------------------
local function ruleText(key: string): string
	local r = partyRules
	if key == "TurnTime" then
		return "⏱️ Timer: " .. r.TurnTime .. "s"
	elseif key == "Mystery" then
		return "❓ Mystery: " .. (if r.Mystery then "ON" else "OFF")
	elseif key == "StartEnergy" then
		return "⚡ Start energy: " .. r.StartEnergy
	elseif key == "Collapse" then
		return "💥 Collapse: " .. (if r.Collapse then "ON" else "OFF")
	end
	return "🎲 You play: " .. (if r.Side == "Chess" then "👑 Chess" elseif r.Side == "Checkers" then "Checkers" else "Any")
end

local function cycle(list, value)
	local i = table.find(list, value) or 0
	return list[(i % #list) + 1]
end

local function refreshHost()
	for key, b in hostButtons do
		if key == "Open" then
			if not ProfileController.HasPass("PartyHost") then
				b:SetText("🎊 GET PARTY HOST PASS")
				b:SetGradient("Gold")
			else
				b:SetText(if hostingOpen then "✖ CLOSE MY PARTY" else "🎉 OPEN MY PARTY")
				b:SetGradient(if hostingOpen then "Danger" else "Green")
			end
		else
			b:SetText(ruleText(key))
		end
	end
end

local function renderParties()
	if not partyList then
		return
	end
	for _, c in partyList:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local me = Players.LocalPlayer.UserId
	hostingOpen = false
	local count = 0
	for i, p in ProfileController.Parties do
		if p.HostUserId == me then
			hostingOpen = true
		end
		count += 1
		local row = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 50), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = i, Parent = partyList })
		local r = p.Rules
		UIKit.Label({
			Text = string.format("🎉 %s  ·  ⏱%ds  ·  host plays %s", p.HostName, r.TurnTime, if p.Side == "Chess" then "" elseif p.Side == "Checkers" then "" else "🎲"),
			Size = UDim2.new(1, -140, 1, -12),
			Position = UDim2.fromOffset(12, 6),
			Font = UIKit.Theme.Fonts.Bold,
			XAlign = Enum.TextXAlignment.Left,
			MaxTextSize = 17,
			Parent = row,
		})
		if p.HostUserId ~= me then
			UIKit.Button({
				Text = "JOIN",
				Size = UDim2.fromOffset(110, 38),
				Position = UDim2.new(1, -8, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Gradient = "Green",
				MaxTextSize = 20,
				OnClick = function()
					UIKit.Remote("PartyRequest"):FireServer({ Action = "Join", HostUserId = p.HostUserId })
					PlayMenu.Close()
				end,
				Parent = row,
			})
		end
	end
	if count == 0 then
		UIKit.Label({ Text = "No parties open right now. Host one or check back soon!", Size = UDim2.new(1, -10, 0, 36), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 17, Parent = partyList })
	end
	refreshHost()
end

local function buildPartyPage(parent: Instance)
	local page = UIKit.New("Frame", { Name = "Party", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = parent })
	UIKit.Label({ Text = "🎉 Crazy custom rules! Join any party for FREE.", Size = UDim2.new(1, 0, 0, 28), MaxTextSize = 22, Parent = page })
	partyList = UIKit.Scroll(page, UDim2.new(1, 0, 0, 150), UDim2.fromOffset(0, 34))
	UIKit.List(partyList, 6)
	hostPanel = UIKit.Panel({ Name = "Host", Size = UDim2.new(1, 0, 0, 200), Position = UDim2.fromOffset(0, 192), AnchorPoint = Vector2.zero, Gradient = "Purple", StrokeColor = UIKit.Colors.Gold, Parent = page })
	UIKit.Label({ Text = "🎊 HOST A PARTY", Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 6), Gradient = "Gold", MaxTextSize = 24, Parent = hostPanel })
	local grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 100), Position = UDim2.fromOffset(10, 40), Parent = hostPanel })
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(222, 44), CellPadding = UDim2.fromOffset(8, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	for i, key in { "TurnTime", "Side" } do
		hostButtons[key] = UIKit.Button({
			Text = "",
			Size = UDim2.fromOffset(222, 44),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 17,
			OnClick = function()
				if key == "TurnTime" then
					partyRules.TurnTime = cycle(GameConfig.Party.TurnTimes, partyRules.TurnTime)
				elseif key == "StartEnergy" then
					partyRules.StartEnergy = cycle(GameConfig.Party.StartEnergies, partyRules.StartEnergy)
				elseif key == "Side" then
					partyRules.Side = cycle({ "Any", "Chess", "Checkers" }, partyRules.Side)
				else
					partyRules[key] = not partyRules[key]
				end
				refreshHost()
			end,
			Parent = grid,
		})
	end
	hostButtons.Open = UIKit.Button({
		Text = "",
		Size = UDim2.fromOffset(300, 46),
		Position = UDim2.new(0.5, 0, 1, -8),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 22,
		OnClick = function()
			if not ProfileController.HasPass("PartyHost") then
				local def = GamePassConfig.PartyHost
				if def and def.Id ~= 0 then
					MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, def.Id)
				else
					Notifications.Toast("🎊 Party Host pass isn't set up yet.", "Info", 3)
				end
				return
			end
			if hostingOpen then
				UIKit.Remote("PartyRequest"):FireServer({ Action = "Cancel" })
			else
				UIKit.Remote("PartyRequest"):FireServer({ Action = "Create", Rules = partyRules, Side = partyRules.Side })
			end
		end,
		Parent = hostPanel,
	})
	refreshHost()
	ProfileController.PartiesChanged:Connect(renderParties)
	ProfileController.Changed:Connect(refreshHost)
	renderParties()
	return page
end

function PlayMenu.RefreshBoosters()
	local data = ProfileController.Get()
	local names = { EnergyDrink = "⚡ Energy Drink", BonusShield = "🛡️ Bonus Shield" }
	for id, b in boosterButtons do
		local count = data and data.Boosters[id] or 0
		if count <= 0 then
			boosterChoice[id] = false
		end
		b:SetText(string.format("%s x%d %s", names[id], count, if boosterChoice[id] then "✅" else ""))
		b:SetGradient(if boosterChoice[id] then "Green" else "Panel")
	end
end

---------------------------------------------------------------------------
-- რიგი
---------------------------------------------------------------------------
local function buildQueuePill()
	queuePill = UIKit.Panel({
		Name = "QueuePill",
		Size = UDim2.fromOffset(430, 60),
		Position = UDim2.new(0.5, 0, 0, 70),
		AnchorPoint = Vector2.new(0.5, 0),
		StrokeColor = UIKit.Colors.Green,
		Visible = false,
		Parent = screen,
	})
	queueText = UIKit.Label({
		Text = "🔎 Searching…",
		Size = UDim2.new(1, -140, 1, -14),
		Position = UDim2.new(0, 16, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 22,
		Parent = queuePill,
	})
	UIKit.Button({
		Text = "✖ Cancel",
		Size = UDim2.fromOffset(110, 42),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Danger",
		MaxTextSize = 20,
		OnClick = function()
			UIKit.Remote("QueueRequest"):FireServer({ Action = "Leave" })
		end,
		Parent = queuePill,
	})
end

local function buildOfferModal()
	offerModal = UIKit.Panel({
		Name = "OfferBot",
		Size = UDim2.fromOffset(520, 250),
		StrokeColor = UIKit.Colors.Gold,
		Visible = false,
		ZIndex = 10,
		Parent = screen,
	})
	local level = BotConfig.Levels[GameConfig.Queue.OfferBotLevel]
	UIKit.Label({ Text = "No opponents found yet", Size = UDim2.new(1, -30, 0, 44), Position = UDim2.fromOffset(15, 16), ZIndex = 11, Gradient = "Gold", Parent = offerModal })
	UIKit.Label({
		Text = "Play vs " .. level.Emoji .. " " .. level.Name .. " while you wait?\nYou stay in the queue — your next match will be vs a real player!",
		Size = UDim2.new(1, -40, 0, 70),
		Position = UDim2.fromOffset(20, 66),
		Font = UIKit.Theme.Fonts.Body,
		ZIndex = 11,
		Parent = offerModal,
	})
	UIKit.Button({
		Text = "🤖 PLAY BOT",
		Size = UDim2.fromOffset(220, 60),
		Position = UDim2.new(0.5, -10, 1, -22),
		AnchorPoint = Vector2.new(1, 1),
		Gradient = "Green",
		ZIndex = 11,
		OnClick = function()
			UIKit.Hide(offerModal)
			UIKit.Remote("BotMatchRequest"):FireServer({ Level = GameConfig.Queue.OfferBotLevel, Side = selectedQuickSide, FromQueue = true })
		end,
		Parent = offerModal,
	})
	UIKit.Button({
		Text = "KEEP WAITING",
		Size = UDim2.fromOffset(220, 60),
		Position = UDim2.new(0.5, 10, 1, -22),
		AnchorPoint = Vector2.new(0, 1),
		Gradient = "Panel",
		ZIndex = 11,
		OnClick = function()
			UIKit.Hide(offerModal)
		end,
		Parent = offerModal,
	})
end

local function onQueueStatus(payload)
	if type(payload) ~= "table" then
		return
	end
	queued = payload.InQueue == true
	if not queued then
		if queuePill.Visible then
			UIKit.Hide(queuePill)
		end
		if offerModal.Visible then
			UIKit.Hide(offerModal)
		end
		return
	end
	if payload.Busy then
		queuePill.Visible = false
		return
	end
	if not queuePill.Visible and not inMatch then
		UIKit.Show(queuePill)
	end
	local sideText = if payload.Side == "Chess" then "👑" elseif payload.Side == "Checkers" then "" else "🎲"
	queueText.Text = string.format("🔎 Searching %s  %s  •  %d in queue", sideText, Format.Time(payload.Elapsed or 0), payload.Count or 1)
	if payload.OfferBot and not inMatch then
		UIKit.Show(offerModal)
	end
end

---------------------------------------------------------------------------
-- საჯარო
---------------------------------------------------------------------------
function PlayMenu.Init()
	screen = UIKit.GetScreen("PlayMenu", 10)

	playButton = UIKit.Button({
		Name = "PlayButton",
		Text = "▶ PLAY",
		Size = UDim2.fromOffset(230, 78),
		Position = UDim2.new(0.5, 0, 1, -24),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 44,
		OnClick = function()
			if panel.Visible then
				PlayMenu.Close()
			else
				PlayMenu.Open("Quick")
			end
		end,
		Parent = screen,
	})
	-- სუნთქვის ანიმაცია
	local breathe = UIKit.New("UIScale", { Name = "Breathe", Parent = playButton.Label })
	TweenService:Create(breathe, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.08 }):Play()

	panel = UIKit.Panel({
		Name = "PlayPanel",
		Size = UDim2.fromOffset(780, 540),
		Position = UDim2.fromScale(0.5, 0.5),
		StrokeColor = UIKit.Colors.Gold,
		StrokeThickness = 4,
		Visible = false,
		Parent = screen,
	})
	UIKit.Label({ Text = "PLAY", Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, -30), Gradient = "Gold", StrokeThickness = 4, ZIndex = 5, Parent = panel })
	UIKit.CloseButton(panel, function()
		PlayMenu.Close()
	end)

	local tabRow = UIKit.New("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, -30, 0, 54), Position = UDim2.fromOffset(15, 30), Parent = panel })
	UIKit.List(tabRow, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center)
	local content = UIKit.New("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.new(1, -30, 1, -110), Position = UDim2.fromOffset(15, 96), Parent = panel })

	for i, def in { { "Quick", "⚡ QUICK" }, { "Bot", "🤖 VS BOT" }, { "Party", "🎉 PARTY" }, { "Tables", "💺 TABLES" } } do
		tabs[def[1]] = UIKit.Button({
			Name = def[1],
			Text = def[2],
			Size = UDim2.fromOffset(170, 48),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 22,
			OnClick = function()
				showTab(def[1])
			end,
			Parent = tabRow,
		})
	end
	pages.Quick = buildQuickPage(content)
	pages.Bot = buildBotPage(content)
	pages.Tables = buildTablesPage(content)
	pages.Party = buildPartyPage(content)
	ProfileController.Changed:Connect(PlayMenu.RefreshBoosters)
	showTab("Quick")

	buildQueuePill()
	buildOfferModal()

	UIKit.Remote("QueueStatus").OnClientEvent:Connect(onQueueStatus)
	UIKit.Remote("TableStatus").OnClientEvent:Connect(updateTables)
end

function PlayMenu.Open(tab: string?, options)
	if inMatch then
		return
	end
	if options and options.Level and BotConfig.Levels[options.Level] then
		selectedBot = options.Level
		refreshBots()
	end
	showTab(tab or "Quick")
	if not panel.Visible then
		UIKit.Show(panel)
	end
end

function PlayMenu.Close()
	if panel.Visible then
		UIKit.Hide(panel)
	end
end

function PlayMenu.IsOpen(): boolean
	return panel.Visible
end

function PlayMenu.SetInMatch(on: boolean)
	inMatch = on
	PlayMenu.InMatchChanged:Fire(on)
	playButton.Instance.Visible = not on
	if on then
		PlayMenu.Close()
		queuePill.Visible = false
		offerModal.Visible = false
	elseif queued then
		UIKit.Show(queuePill)
	end
end

return PlayMenu
