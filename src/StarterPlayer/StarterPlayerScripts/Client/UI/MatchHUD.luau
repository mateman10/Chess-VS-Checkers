--[[
	MatchHUD — Chess VS Checkers!  (ეტაპი 3)
	მატჩის ეკრანი და მატჩის „ტვინი“ კლიენტზე:
	  • იღებს სერვერის მოვლენებს → BoardRenderer (3D ანიმაციები) → InputController (დაწკაპუნება)
	  • VS ეკრანი, მოთამაშეების ბარათები (Army HP, ⚡ ენერგია), ვისი სვლაა, ⏱️ ტაიმერი, რაუნდი, Collapse-ის ათვლა
	  • ⚡ უნარების ბარათები (1–4 ღილაკები), ✋ END TURN (Space), პაიკის გარდაქმნის არჩევანი
	  • ⚠️ „KING IN DANGER!“, მოვლენების ჟურნალი, ემოციები, ❓ წესები, კამერის ბრუნვა (Q / E), 🏳️ დანებება
	  • შედეგი → ResultsUI
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local PieceConfig = require(Shared.Config.PieceConfig)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local RulesEngine = require(Shared.Rules.RulesEngine)
local MoveGenerator = require(Shared.Rules.MoveGenerator)

local Client = script.Parent.Parent
local UI = script.Parent
local Controllers = Client:WaitForChild("Controllers")
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local PlayMenu = require(UI.PlayMenu)
local ResultsUI = require(UI.ResultsUI)
local CameraController = require(Controllers:WaitForChild("CameraController"))
local BoardRenderer = require(Controllers:WaitForChild("BoardRenderer"))
local InputController = require(Controllers:WaitForChild("InputController"))
local SoundController = require(Controllers:WaitForChild("SoundController"))
local SettingsUI = require(UI.SettingsUI)
local ProfileController = require(Controllers:WaitForChild("ProfileController"))
local ShopCatalog = require(Shared.Config.ShopCatalog)

local player = Players.LocalPlayer

local MatchHUD = {}
MatchHUD.Current = nil

local screen: ScreenGui
local root: Frame
local vsFrame: Frame
local cards = {}
local turnLabel: TextLabel
local timerLabel: TextLabel
local timerFill: Frame
local roundLabel: TextLabel
local logFrame: Frame
local abilityBar: Frame
local abilityCards = {}
local endTurnButton
local autoButton, resignButton, stopButton
local emoteRow: Frame
local emotePopup: Frame
local hintButton, undoButton
local confirmFrame: Frame
local promoFrame: Frame
local helpFrame: Frame
local dangerLabel: TextLabel
local hintLabel: TextLabel
local lastTick = 0

local SIDES = { "Chess", "Checkers" }

---------------------------------------------------------------------------
-- მოვლენების ტექსტი (ჟურნალისთვის)
---------------------------------------------------------------------------
local function kindName(kind: string?): string
	local k = kind and PieceConfig.Kinds[kind]
	return k and k.DisplayName or (kind or "piece")
end

local function describe(e): string?
	local t = e.Type
	if t == "Bonk" then
		return "💥 BONK! " .. kindName(e.Kind) .. (if e.Layer then " (tower layer)" else "")
	elseif t == "ShieldCrack" then
		return "🛡️ CRACK! A shield broke"
	elseif t == "Squeeze" then
		return "⚔️ CRUSH! Trapped between two checkers"
	elseif t == "SwarmStrike" then
		return "🐝 SWARM STRIKE! The swarm hit back"
	elseif t == "Bounce" then
		return "🛡️ BLOCKED! The attack bounced off"
	elseif t == "Combo" then
		return if e.Count >= 4 then ("🔥 MEGA COMBO x" .. e.Count .. "!!!") elseif e.Count == 3 then "⚡ COMBO x3!!" else "✨ COMBO x2!"
	elseif t == "Crown" then
		return "👑 KING ME! A new Dame"
	elseif t == "Promote" then
		return "🌟 Pawn promoted to " .. kindName(e.Kind)
	elseif t == "Ability" then
		local def = AbilityConfig.Abilities[e.Id]
		return if def then def.Icon .. " " .. def.Name .. "!" else nil
	elseif t == "Crystal" then
		return "⚡ Energy Crystal +" .. BalanceConfig.CrystalEnergy
	elseif t == "Mystery" then
		return "❓ Mystery Box: " .. tostring(e.Effect)
	elseif t == "CollapseWarning" then
		return "⚠️ The edge collapses in " .. tostring(e.InRounds) .. " rounds!"
	elseif t == "Collapse" then
		return "💥 BOARD COLLAPSE!"
	elseif t == "FloatAway" then
		return "💥 " .. kindName(e.Kind) .. " fell into the void"
	elseif t == "Freeze" then
		return "❄️ Frozen!"
	elseif t == "Stuck" then
		return "🕸️ Trapped!"
	elseif t == "Spawn" then
		return if e.Side == "Checkers" then "♻️ A checker respawned!" else "♟️ Reinforcements!"
	elseif t == "Stack" then
		return "🏰 Tower built!"
	end
	return nil
end

local function addLog(text: string, side: string?)
	local color = if side == "Chess" then UIKit.Colors.Chess elseif side == "Checkers" then UIKit.Colors.Checkers else UIKit.Colors.Gold
	local row = UIKit.Panel({
		Name = "Log",
		Size = UDim2.new(1, 0, 0, 30),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = color,
		StrokeThickness = 2,
		Parent = logFrame,
	})
	row.LayoutOrder = -math.floor(os.clock() * 1000)
	UIKit.Label({
		Text = text,
		Size = UDim2.new(1, -14, 1, -8),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 16,
		Parent = row,
	})
	local rows = {}
	for _, c in logFrame:GetChildren() do
		if c:IsA("Frame") then
			table.insert(rows, c)
		end
	end
	table.sort(rows, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 5, #rows do
		rows[i]:Destroy()
	end
end

local function hint(text: string, kind: string?)
	hintLabel.Text = text
	hintLabel.TextColor3 = if kind == "Error" then Color3.fromRGB(220, 110, 110) else Color3.new(1, 1, 1)
	hintLabel.Visible = true
	local stamp = os.clock()
	hintLabel:SetAttribute("Stamp", stamp)
	task.delay(2.6, function()
		if hintLabel:GetAttribute("Stamp") == stamp then
			hintLabel.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- მოთამაშის ბარათი
---------------------------------------------------------------------------
local function buildCard(side: string)
	local isChess = side == "Chess"
	local card = UIKit.Panel({
		Name = side .. "Card",
		Size = UDim2.fromOffset(320, 78),
		Position = if isChess then UDim2.new(0, 14, 0, 14) else UDim2.new(1, -14, 0, 14),
		AnchorPoint = if isChess then Vector2.new(0, 0) else Vector2.new(1, 0),
		Gradient = { UIKit.Colors[side]:Lerp(Color3.new(0, 0, 0), 0.35), UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.5) },
		StrokeColor = UIKit.Colors[side],
		Parent = root,
	})
	local avatar = UIKit.New("ImageLabel", {
		Name = "Avatar",
		-- ბარათის სიმაღლე 78 → ხატულა 58 და ზუსტად შუაში (ქვემოთ აღარ გადადის)
		Size = UDim2.fromOffset(58, 58),
		Position = if isChess then UDim2.fromOffset(12, 10) else UDim2.new(1, -70, 0, 10),
		BackgroundColor3 = UIKit.Colors.Panel,
		Parent = card,
	})
	UIKit.Corner(avatar, UDim.new(1, 0))
	UIKit.Stroke(avatar, Color3.new(1, 1, 1), 2)
	local emoji = UIKit.Label({ Name = "Emoji", Text = "", Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, Parent = avatar })
	local textX = if isChess then 90 else 12
	local align = if isChess then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
	local name = UIKit.Label({ Name = "Name", Text = "", Size = UDim2.new(1, -104, 0, 24), Position = UDim2.fromOffset(textX, 8), XAlign = align, MaxTextSize = 22, Parent = card })
	UIKit.Label({
		Text = GameConfig.Sides[side].Emoji .. " " .. GameConfig.Sides[side].Name,
		Size = UDim2.new(1, -104, 0, 15),
		Position = UDim2.fromOffset(textX, 32),
		Font = UIKit.Theme.Fonts.Bold,
		Color = UIKit.Colors.TextDim,
		XAlign = align,
		MaxTextSize = 13,
		Parent = card,
	})
	local hpBack = UIKit.New("Frame", { Size = UDim2.new(1, -104, 0, 16), Position = UDim2.fromOffset(textX, 50), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = card })
	UIKit.Corner(hpBack, UDim.new(1, 0))
	local hpFill = UIKit.New("Frame", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = if isChess then Vector2.zero else Vector2.new(1, 0),
		Position = if isChess then UDim2.new() else UDim2.fromScale(1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = hpBack,
	})
	UIKit.Corner(hpFill, UDim.new(1, 0))
	UIKit.Gradient(hpFill, "Green", 0)
	local hpText = UIKit.Label({ Text = "", Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 13, ZIndex = 2, Parent = hpBack })
	local energy = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -104, 0, 14), Position = UDim2.fromOffset(textX, 70), Visible = false, Parent = card })
	UIKit.List(energy, 3, Enum.FillDirection.Horizontal, if isChess then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local pips = {}
	for i = 1, BalanceConfig.MaxEnergy do
		local pip = UIKit.New("Frame", { Size = UDim2.fromOffset(19, 12), BackgroundColor3 = Color3.fromRGB(43, 43, 43), LayoutOrder = if isChess then i else -i, Parent = energy })
		UIKit.Corner(pip, UDim.new(0, 4))
		pips[i] = pip
	end
	local bubble = UIKit.Label({
		Text = "",
		Size = UDim2.fromOffset(64, 64),
		Position = if isChess then UDim2.new(1, 8, 0.5, 0) else UDim2.new(0, -8, 0.5, 0),
		AnchorPoint = if isChess then Vector2.new(0, 0.5) else Vector2.new(1, 0.5),
		Stroke = false,
		Parent = card,
	})
	bubble.Visible = false
	-- ⏱️ საათი (დარჩენილი დრო მთელ მატჩზე)
	local clock = UIKit.Label({
		Name = "Clock",
		Visible = false, -- დრო ჩანს მხოლოდ ზედა ცენტრალურ პანელზე (ბარათზე სახელს ფარავდა)
		Text = "",
		Size = UDim2.fromOffset(84, 26),
		Position = if isChess then UDim2.new(1, -10, 0, 8) else UDim2.new(0, 10, 0, 8),
		AnchorPoint = if isChess then Vector2.new(1, 0) else Vector2.new(0, 0),
		Font = UIKit.Theme.Fonts.Black,
		XAlign = if isChess then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
		MaxTextSize = 22,
		Parent = card,
	})
	clock.Visible = false -- დრო მხოლოდ ზედა ცენტრალურ პანელზე
	cards[side] = { Frame = card, Avatar = avatar, Emoji = emoji, Name = name, HPFill = hpFill, HPText = hpText, Pips = pips, Bubble = bubble, LastHP = nil, Clock = clock }
end

local function setCard(side: string, info)
	local c = cards[side]
	if info.IsBot then
		c.Avatar.Image = ""
		c.Emoji.Text = info.Emoji or "🤖"
		c.Name.Text = info.Name
	else
		-- სურათი თუ ვერ ჩაიტვირთა (მაგ. Studio-ს სატესტო მოთამაშე) → სახელის პირველი ასო
		c.Emoji.Text = string.upper(string.sub(info.Name or "?", 1, 1))
		c.Avatar.Image = ""
		c.Name.Text = info.Name .. (if info.UserId == player.UserId then " (You)" else "")
		task.spawn(function()
			local img = UIKit.Headshot(info.UserId)
			c.Avatar.Image = img
			if img ~= "" then
				c.Emoji.Text = ""
			end
		end)
	end
	c.LastHP = nil
	c.StartHP = nil
end

local function updateCards(state)
	for _, side in SIDES do
		local c = cards[side]
		local hp = state.ArmyHP[side]
		c.StartHP = c.StartHP or math.max(hp, 1)
		if BalanceConfig.BreakthroughEnabled then
			-- 🎯 მიზნის პროგრესი: ჭადრაკი — აყვანილი შაშები, შაში — გარღვევები
			local esc = state.Breakthroughs or 0
			local startCheckers = (state.StartHP and state.StartHP.Checkers) or 24
			local progress, goal, label
			if side == "Chess" then
				progress = math.max(0, startCheckers - (state.ArmyHP.Checkers or 0) - esc)
				goal = if (BalanceConfig.ChessCaptureGoal or 0) > 0 then BalanceConfig.ChessCaptureGoal else startCheckers
				label = "captured"
			else
				progress = esc
				goal = BalanceConfig.BreakthroughGoal
				label = "broke through"
			end
			TweenService:Create(c.HPFill, TweenInfo.new(0.3), { Size = UDim2.fromScale(math.clamp(progress / math.max(1, goal), 0, 1), 1) }):Play()
			c.HPText.Text = string.format("%d / %d %s", progress, goal, label)
			hp = -progress -- „დარტყმის“ ანიმაცია, როცა მოწინააღმდეგე მიზანს უახლოვდება
		else
			TweenService:Create(c.HPFill, TweenInfo.new(0.3), { Size = UDim2.fromScale(math.clamp(hp / c.StartHP, 0, 1), 1) }):Play()
			c.HPText.Text = hp .. (if hp == 1 then " piece left" else " pieces left")
		end
		if c.LastHP and hp < c.LastHP then
			local f = c.Frame
			local base = f.Position
			task.spawn(function()
				for i = 1, 6 do
					f.Position = base + UDim2.fromOffset(if i % 2 == 0 then 6 else -6, 0)
					task.wait(0.03)
				end
				f.Position = base
			end)
		end
		c.LastHP = hp
		for i, pip in c.Pips do
			pip.BackgroundColor3 = if i <= state.Energy[side] then UIKit.Colors.Energy else Color3.fromRGB(43, 43, 43)
		end
		local stroke = c.Frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Thickness = if state.Turn == side then 5 else 2
			stroke.Color = if state.Turn == side then Color3.new(1, 1, 1) else UIKit.Colors[side]
		end
	end
end

---------------------------------------------------------------------------
-- ⚡ უნარების ბარათები
---------------------------------------------------------------------------
local function buildAbilityBar(loadout, side: string)
	for _, c in abilityBar:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	table.clear(abilityCards)
	for i, id in loadout do
		local def = AbilityConfig.Abilities[id]
		local color = if def.Ultimate then UIKit.Colors.Gold else UIKit.Colors[side]
		local card = UIKit.New("TextButton", {
			Name = id,
			Size = UDim2.fromOffset(230, 56),
			BackgroundColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			Parent = abilityBar,
		})
		UIKit.Corner(card)
		local grad = UIKit.Gradient(card, side)
		local stroke = UIKit.Stroke(card, UIKit.Colors.Outline, 3)
		local scale = UIKit.New("UIScale", { Parent = card })
		-- ⭐ კომპაქტური ღილაკი: [ხატულა] სახელი / „ONCE PER MATCH · key 1“
		UIKit.Label({ Text = def.Icon, Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(6, 6), Stroke = false, Parent = card })
		UIKit.Label({ Text = def.Name, Size = UDim2.new(1, -62, 0, 26), Position = UDim2.fromOffset(54, 5), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 20, Parent = card })
		local sub = UIKit.Label({ Text = "ONCE PER MATCH  ·  key " .. i, Size = UDim2.new(1, -62, 0, 16), Position = UDim2.fromOffset(54, 33), XAlign = Enum.TextXAlignment.Left, Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 12, ZIndex = 6, Parent = card })
		local cost = UIKit.Label({ Text = "", Size = UDim2.fromOffset(1, 1), Parent = card })
		local uses = UIKit.Label({ Text = "", Size = UDim2.fromOffset(1, 1), Parent = card })
		cost.Visible = false
		uses.Visible = false
		local dim = UIKit.New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 5, Visible = false, Parent = card })
		UIKit.Corner(dim)

		card.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.07 }):Play()
			hint(def.Icon .. " " .. def.Name .. ": " .. def.Description, "Info")
		end)
		card.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		card.Activated:Connect(function()
			UIKit.PlaySound("UIClick")
			InputController.StartAbility(id)
		end)
		abilityCards[id] = { Card = card, Stroke = stroke, Dim = dim, Uses = uses, Cost = cost, Def = def, Grad = grad, Color = color, Sub = sub, Key = i }
	end
end

local function updateAbilities()
	local cur = MatchHUD.Current
	local state = InputController.GetLocalState()
	if not cur or not state or cur.YourSide == "Spectator" then
		return
	end
	local side = cur.YourSide
	local mode, activeId = InputController.GetMode()
	local myTurn = InputController.IsMyTurn()
	for id, c in abilityCards do
		local ok = myTurn and RulesEngine.CanUseAbility(state, side, id)
		-- ⭐ გამოყენების შემდეგ: სამუდამოდ ჩაქრალი + „USED“
		local used = (state.Stats[side].Abilities or 0) >= 1
		c.Dim.Visible = not ok or used
		c.Dim.BackgroundTransparency = if used then 0.3 else 0.45
		if c.Sub then
			c.Sub.Text = if used then "✔ USED" else ("ONCE PER MATCH  ·  key " .. (c.Key or 1))
		end
		local def = c.Def
		if def.Ultimate then
			c.Uses.Text = string.format("%d/%d", BalanceConfig.UltimateMaxUses - (state.UltUses[side] or 0), BalanceConfig.UltimateMaxUses)
		elseif def.MaxUses then
			c.Uses.Text = string.format("%d/%d", def.MaxUses - (state.AbilityUses[side][id] or 0), def.MaxUses)
		else
			c.Uses.Text = ""
		end
		c.Cost.TextColor3 = if state.Energy[side] >= def.Cost then UIKit.Colors.Energy else Color3.fromRGB(220, 110, 110)
		local isActive = activeId == id and mode ~= "Idle" and mode ~= "Piece"
		c.Stroke.Color = if isActive then Color3.new(1, 1, 1) elseif ok then UIKit.Colors.Gold else UIKit.Colors.Outline
		c.Stroke.Thickness = if isActive then 5 elseif ok then 3 else 2
	end
end

---------------------------------------------------------------------------
-- სვლის მდგომარეობის განახლება
---------------------------------------------------------------------------
local function updateTurn(state)
	local cur = MatchHUD.Current
	if not cur then
		return
	end
	local side = cur.YourSide
	local myTurn = state.Turn == side and not state.Winner
	if side == "Spectator" then
		turnLabel.Text = GameConfig.Sides[state.Turn].Emoji .. " " .. GameConfig.Sides[state.Turn].Short .. "'s turn"
	elseif myTurn then
		if state.Phase == "Chain" then
			turnLabel.Text = if state.Chain and state.Chain.Kind == "Storm" then "🌪️ Move the Queen again!" else "🔥 Keep the combo going!"
		elseif state.Phase == "Extra" then
			turnLabel.Text = "➕ Extra move!"
		else
			turnLabel.Text = "🟢 YOUR TURN!"
		end
	else
		turnLabel.Text = "⏳ Opponent's turn…"
	end

	local collapseText = ""
	if state.CollapseEnabled then
		local nextRound = if state.CollapseLevel == 0 then state.Collapse1Round elseif state.CollapseLevel == 1 then state.Collapse2Round else nil
		if nextRound and nextRound - state.Round <= 4 then
			collapseText = string.format("   💥 Collapse in %d!", nextRound - state.Round)
		end
	end
	roundLabel.Text = if BalanceConfig.FinalRound < 1000 then (string.format("Round %d / %d", state.Round, state.FinalRound or BalanceConfig.FinalRound) .. collapseText) else ""
	roundLabel.TextColor3 = if collapseText ~= "" then Color3.fromRGB(220, 110, 110) else UIKit.Colors.TextDim

	endTurnButton.Instance.Visible = myTurn and (state.Phase == "Chain" or state.Phase == "Extra")
	endTurnButton:SetText(if state.Phase == "Chain" and state.Chain and state.Chain.Kind == "Hop" then "✋ END COMBO" else "✋ END TURN")

	-- ⚠️ მეფე საფრთხეშია
	local danger = false
	local local_ = InputController.GetLocalState()
	if local_ and side == "Chess" and SettingsUI.Current.Assist then
		local king = RulesEngine.BoardState.FindKing(local_)
		if king and MoveGenerator.CheckerThreatsOn(local_, king) > 0 then
			danger = true
			BoardRenderer.SetLayer("Danger", { { Idx = RulesEngine.BoardState.Idx(king.X, king.Y), Kind = "Danger" } })
		end
	end
	if not danger then
		BoardRenderer.SetLayer("Danger", nil)
	end
	dangerLabel.Visible = danger

	autoButton.Instance.Visible = GameConfig.DebugAutoMove and side ~= "Spectator"
	autoButton:SetEnabled(myTurn)
	updateAbilities()
end

---------------------------------------------------------------------------
-- VS ეკრანი
---------------------------------------------------------------------------
local vsHide: (() -> ())? = nil
local waitLabel: TextLabel

local function playVS(data)
	vsFrame:ClearAllChildren()
	vsFrame.Visible = true
	vsFrame.BackgroundTransparency = 0.35
	for i, side in SIDES do
		local info = data.Players[side]
		local left = i == 1
		local half = UIKit.New("Frame", {
			Name = side,
			Size = UDim2.fromScale(0.5, 1),
			Position = if left then UDim2.fromScale(-0.5, 0) else UDim2.fromScale(1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = vsFrame,
		})
		UIKit.Gradient(half, { UIKit.Colors[side], UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.4) }, if left then 0 else 180)
		local img = UIKit.New("ImageLabel", {
			Size = UDim2.fromOffset(180, 180),
			Position = UDim2.fromScale(0.5, 0.3),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = UIKit.Colors.Panel,
			Parent = half,
		})
		UIKit.Corner(img, UDim.new(1, 0))
		UIKit.Stroke(img, Color3.new(1, 1, 1), 5)
		if info.IsBot then
			UIKit.Label({ Text = info.Emoji, Size = UDim2.fromScale(0.75, 0.75), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, Parent = img })
		else
			local initial = UIKit.Label({ Text = string.upper(string.sub(info.Name or "?", 1, 1)), Size = UDim2.fromScale(0.7, 0.7), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = img })
			task.spawn(function()
				img.Image = UIKit.Headshot(info.UserId)
				if img.Image ~= "" then
					initial.Visible = false
				end
			end)
		end
		UIKit.Label({ Text = info.Name, Size = UDim2.new(0.8, 0, 0, 50), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), StrokeThickness = 3, Parent = half })
		UIKit.Label({
			Text = GameConfig.Sides[side].Emoji .. " " .. string.upper(GameConfig.Sides[side].Name),
			Size = UDim2.new(0.7, 0, 0, 30),
			Position = UDim2.fromScale(0.5, 0.57),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			Parent = half,
		})
		TweenService:Create(half, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromScale(if left then 0 else 0.5, 0) }):Play()
	end
	-- 📜 მთავარი წესები მატჩის დაწყებამდე (მარტივი ინგლისურით)
	local you = data.YourSide
	-- ⭐ შენი შემთხვევითი სპეციალური ტაქტიკა
	local specialLine = ""
	local myLoadout = data.State and data.State.Loadouts and data.State.Loadouts[you]
	local special = myLoadout and AbilityConfig.Abilities[myLoadout[1]]
	if special then
		specialLine = "<b>" .. special.Icon .. " Your special (once): " .. special.Name .. "</b> — " .. special.Description
	end
	local minutes = math.max(1, math.floor((data.TurnTime or 300) / 60 + 0.5))
	local rules = UIKit.Panel({
		Name = "Rules",
		Size = UDim2.fromOffset(660, 300),
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeColor = UIKit.Colors.Gold,
		ZIndex = 6,
		Parent = vsFrame,
	})
	UIKit.Label({
		Text = if you == "Chess" then "YOU PLAY WHITE (CHESS)" elseif you == "Checkers" then "YOU PLAY BLACK (CHECKERS)" else "HOW TO WIN",
		Size = UDim2.new(1, -30, 0, 34),
		Position = UDim2.fromOffset(15, 10),
		Gradient = "Gold",
		MaxTextSize = 28,
		ZIndex = 7,
		Parent = rules,
	})
	UIKit.Label({
		Text = table.concat({
			"<b>Chess goal:</b> capture <b>ALL</b> the checkers.",
			"<b>Checkers goal:</b> get <b>one disc</b> to the last row — or capture the <b>KING</b>.",
			"Checkers move <b>2 discs</b> per turn and capture by <b>jumping</b>.",
			"<b>⏱️ Chess " .. minutes .. " min · Checkers " .. (minutes + 1) .. " min, +3 sec every move</b> — run out of time and you lose!",
			specialLine,
		}, "\n"),
		Rich = true,
		Size = UDim2.new(1, -40, 0, 172),
		Position = UDim2.fromOffset(20, 48),
		Font = UIKit.Theme.Fonts.Body,
		YAlign = Enum.TextYAlignment.Top,
		MaxTextSize = 21,
		ZIndex = 7,
		Parent = rules,
	})

	local vs = UIKit.Label({ Text = "VS", Size = UDim2.fromOffset(220, 160), Position = UDim2.fromScale(0.5, 0.4), AnchorPoint = Vector2.new(0.5, 0.5), Gradient = "Gold", StrokeThickness = 6, ZIndex = 5, Parent = vsFrame })
	task.delay(0.35, function()
		UIKit.Show(vs, 2.5)
		UIKit.PlaySound("MatchFound")
	end)
	-- ✅ READY / ↩️ LOBBY (მატჩი იწყება, როცა ორივე მზადაა)
	local readyBtn
	readyBtn = UIKit.Button({
		Name = "Ready",
		Text = "✅ READY",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, -8, 1, -14),
		AnchorPoint = Vector2.new(1, 1),
		Gradient = "Chess",
		MaxTextSize = 24,
		ZIndex = 7,
		Visible = you == "Chess" or you == "Checkers",
		OnClick = function()
			UIKit.Remote("MatchAction"):FireServer({ Type = "Ready" })
			readyBtn.Instance.Visible = false
			waitLabel.Visible = true
		end,
		Parent = rules,
	})
	UIKit.Button({
		Name = "Back",
		Text = "↩️ BACK TO LOBBY",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, 8, 1, -14),
		AnchorPoint = Vector2.new(0, 1),
		Gradient = "Panel",
		MaxTextSize = 20,
		ZIndex = 7,
		OnClick = function()
			UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
		end,
		Parent = rules,
	})
	waitLabel = UIKit.Label({
		Text = "⏳ Waiting for opponent…",
		Size = UDim2.fromOffset(250, 52),
		Position = UDim2.new(0.5, -8, 1, -14),
		AnchorPoint = Vector2.new(1, 1),
		MaxTextSize = 20,
		ZIndex = 7,
		Parent = rules,
	})
	waitLabel.Visible = false
	vsHide = function()
		vsHide = nil
		for _, c in vsFrame:GetChildren() do
			if c:IsA("Frame") and c.Name ~= "Rules" then
				TweenService:Create(c, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(if c.Name == "Chess" then -0.5 else 1, 0) }):Play()
			end
		end
		UIKit.Hide(vs)
		rules.Visible = false
		TweenService:Create(vsFrame, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		task.delay(0.4, function()
			vsFrame.Visible = false
		end)
	end
end

---------------------------------------------------------------------------
-- სერვერის მოვლენები
---------------------------------------------------------------------------
local function setPlayerList(on: boolean)
	pcall(function()
		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, on)
	end)
end

local function finish()
	setPlayerList(true)
	MatchHUD.Current = nil
	root.Visible = false
	confirmFrame.Visible = false
	promoFrame.Visible = false
	helpFrame.Visible = false
	ResultsUI.Hide()
	BoardRenderer.Stop()
	InputController.End()
	CameraController.Reset()
	SoundController.SetMusicDucked(false)
	PlayMenu.SetInMatch(false)
end

local function leaveToLobby()
	local cur = MatchHUD.Current
	if cur and cur.YourSide == "Spectator" then
		UIKit.Remote("Spectate"):FireServer({ Stop = true })
	else
		UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
	end
	finish()
end

local function onStarted(data)
	if MatchHUD.Current then
		BoardRenderer.Stop()
		InputController.End()
		ResultsUI.Hide()
	end
	MatchHUD.Current = {
		MatchId = data.MatchId,
		YourSide = data.YourSide,
		Players = data.Players,
		Deadline = data.Deadline,
		Mode = data.Mode,
		BotLevel = data.BotLevel,
		BoardCFrame = data.BoardCFrame,
	}
	PlayMenu.SetInMatch(true)
	SoundController.SetMusicDucked(true)
	for _, c in logFrame:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for _, side in SIDES do
		setCard(side, data.Players[side])
	end
	local spectator = data.YourSide == "Spectator"
	abilityBar.Visible = not spectator
	if not spectator then
		buildAbilityBar(data.State.Loadouts[data.YourSide], data.YourSide)
	end
	resignButton.Instance.Visible = not spectator
	stopButton.Instance.Visible = spectator
	emoteRow.Visible = not spectator
	turnLabel.Text = "Get ready…"
	root.Visible = true

	setPlayerList(false) -- Roblox-ის მოთამაშეების სია (ზედა მარჯვენა) მატჩში არ ფარავს ბარათს
	InputController.Begin(data.YourSide)
	BoardRenderer.Start(data)
	MatchHUD.RefreshBoosters()

	local viewSide = if spectator then "Chess" else data.YourSide
	if (data.IntroSeconds or 0) > 0 then
		playVS(data)
		CameraController.PlayIntro(data.BoardCFrame, viewSide, data.IntroSeconds)
	else
		CameraController.SetBoardView(data.BoardCFrame, viewSide)
	end
	if not spectator then
		addLog("You play " .. GameConfig.Sides[data.YourSide].Emoji .. " " .. GameConfig.Sides[data.YourSide].Name .. "!", data.YourSide)
	end
end

local function onState(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId then
		return
	end
	if vsHide then
		vsHide() -- მატჩი დაიწყო → წესების ეკრანი იხურება
	end
	cur.Deadline = payload.Deadline
	cur.TurnTime = payload.TurnTime
	cur.Clock = payload.Clock
	cur.ClockSide = payload.ClockSide
	cur.ClockServerTime = payload.ServerTime
	BoardRenderer.EnqueueState(payload.MatchId, payload.State)
end

local function onEvent(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId then
		return
	end
	BoardRenderer.Enqueue(payload)
end

local function onEnded(data)
	local cur = MatchHUD.Current
	if not cur then
		return
	end
	if data.YourResult == "Stopped" or data.YourResult == "Cancelled" then
		if vsHide then
			vsHide()
		end
		vsFrame.Visible = false
		finish()
		return
	end
	if data.MatchId ~= cur.MatchId then
		return
	end
	cur.Ended = true
	MatchHUD.RefreshBoosters()
	emotePopup.Visible = false
	endTurnButton.Instance.Visible = false
	autoButton.Instance.Visible = false
	resignButton.Instance.Visible = false
	abilityBar.Visible = false
	dangerLabel.Visible = false
	local id = cur.MatchId
	task.spawn(function()
		local t0 = os.clock()
		while BoardRenderer.IsBusy() and os.clock() - t0 < 4 do
			task.wait(0.1)
		end
		task.wait(1.2)
		if not MatchHUD.Current or MatchHUD.Current.MatchId ~= id then
			return
		end
		local options = { OnLobby = leaveToLobby }
		if cur.Mode == "Bot" and cur.BotLevel then
			options.OnPlayAgain = function()
				UIKit.Remote("BotMatchRequest"):FireServer({ Level = cur.BotLevel, Side = cur.YourSide, FromQueue = false })
			end
			options.PlayAgainText = "🔁 REMATCH"
		elseif cur.Mode == "Quick" then
			options.OnPlayAgain = function()
				UIKit.Remote("MatchAction"):FireServer({ Type = "Leave" })
				finish()
				UIKit.Remote("QueueRequest"):FireServer({ Action = "Join", Side = "Any" })
			end
			options.PlayAgainText = "⚡ FIND NEW MATCH"
		end
		ResultsUI.Show(data, options)
	end)
	task.delay((data.ResultsSeconds or 8) + 2.5, function()
		if MatchHUD.Current and MatchHUD.Current.MatchId == id then
			finish()
		end
	end)
end

local function onEmote(payload)
	local cur = MatchHUD.Current
	if not cur or payload.MatchId ~= cur.MatchId or not payload.Side then
		return
	end
	local c = cards[payload.Side]
	if not c then
		return
	end
	c.Bubble.Text = ShopCatalog.EmoteEmoji(payload.Emote)
	c.Bubble.Visible = true
	UIKit.Show(c.Bubble, 0.3)
	task.delay(2, function()
		c.Bubble.Visible = false
	end)
end

local function onEventPlayed(e, payload)
	local text = describe(e)
	if text then
		addLog(text, if e.Type == "Ability" then e.Side else payload.Side)
	end
	if e.Type == "Combo" and e.Count >= 3 then
		Notifications.Banner(if e.Count >= 4 then "MEGA COMBO!!!" else "COMBO x3!!", "Checkers", 1.2)
	elseif e.Type == "Collapse" then
		Notifications.Banner("BOARD COLLAPSE!", "Danger", 1.6)
	elseif e.Type == "Ability" and AbilityConfig.Abilities[e.Id] and AbilityConfig.Abilities[e.Id].Ultimate then
		local def = AbilityConfig.Abilities[e.Id]
		Notifications.Banner(def.Icon .. " " .. string.upper(def.Name), e.Side, 1.4)
	elseif e.Type == "TurnStart" then
		local cur = MatchHUD.Current
		if cur and e.Side == cur.YourSide then
			SoundController.Jingle("YourTurn")
			Notifications.Banner("YOUR TURN!", cur.YourSide, 1)
		end
	end
end

---------------------------------------------------------------------------
-- აწყობა
---------------------------------------------------------------------------
local function buildPromotion()
	promoFrame = UIKit.Panel({ Name = "Promotion", Size = UDim2.fromOffset(560, 230), StrokeColor = UIKit.Colors.Gold, Visible = false, ZIndex = 60, Parent = screen })
	UIKit.Label({ Text = "🌟 Promote your Pawn!", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 14), Gradient = "Gold", ZIndex = 61, Parent = promoFrame })
	local row = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -30, 0, 120), Position = UDim2.fromOffset(15, 80), ZIndex = 61, Parent = promoFrame })
	UIKit.List(row, 12, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local icons = { Queen = "👑", Rook = "🏰", Bishop = "⛪", Knight = "🐴" } -- ♕♖♗♘ Roblox-ის შრიფტში არ ჩანს
	for i, kind in BalanceConfig.PromotionChoices do
		UIKit.Button({
			Name = kind,
			Text = icons[kind] .. "\n" .. kind,
			Size = UDim2.fromOffset(118, 110),
			Gradient = if kind == "Queen" then "Gold" else "Chess",
			LayoutOrder = i,
			ZIndex = 62,
			MaxTextSize = 28,
			OnClick = function()
				promoFrame.Visible = false
				local cb = promoFrame:GetAttribute("Waiting") and MatchHUD._promoCallback
				MatchHUD._promoCallback = nil
				promoFrame:SetAttribute("Waiting", false)
				if cb then
					cb(kind)
				end
			end,
			Parent = row,
		})
	end
	InputController.OnPromotion = function(callback)
		MatchHUD._promoCallback = callback
		promoFrame:SetAttribute("Waiting", true)
		UIKit.Show(promoFrame)
	end
end

local function buildHelp()
	helpFrame = UIKit.Panel({ Name = "Help", Size = UDim2.fromOffset(700, 500), StrokeColor = UIKit.Colors.Gold, Visible = false, ZIndex = 70, Parent = screen })
	UIKit.Label({ Text = "❓ HOW TO PLAY", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 12), Gradient = "Gold", ZIndex = 71, Parent = helpFrame })
	UIKit.CloseButton(helpFrame, function()
		UIKit.Hide(helpFrame)
	end)
	local text = table.concat({
		"<b>🖱️ Click your piece</b> → dark dot = move  ·  red frame = capture",
		"",
		"<b>WHITE (Chess)</b> — 16 pieces, normal chess moves (castling too). Win by capturing <b>ALL</b> the checkers.",
		"<b>BLACK (Checkers)</b> — 24 discs. Win by getting <b>one disc to the last row</b> — or by capturing the <b>King</b>.",
		"",
		"<b>Checkers</b> step diagonally (forward or back) and capture by <b>jumping</b>. Keep jumping for a combo!",
		"<b>Two moves:</b> Checkers move 2 discs every turn.",
		"",
		"<b>⭐ Special (once per match):</b> you get 1 random special out of 5. Press it (or key 1) to use it.",
		"<b>⏱️ Chess 3 min · Checkers 4 min</b>, +3 sec every move — if your time runs out, you lose.",
	}, "\n")
	UIKit.Label({
		Text = text,
		Rich = true,
		Size = UDim2.new(1, -40, 1, -90),
		Position = UDim2.fromOffset(20, 72),
		Font = UIKit.Theme.Fonts.Body,
		XAlign = Enum.TextXAlignment.Left,
		YAlign = Enum.TextYAlignment.Top,
		MaxTextSize = 19,
		ZIndex = 71,
		Parent = helpFrame,
	})
end

function MatchHUD.RefreshEmotes()
	local grid = emotePopup and emotePopup:FindFirstChild("Grid")
	if not grid then
		return
	end
	for _, c in grid:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	for i, item in ShopCatalog.Items.Emotes do
		if ProfileController.Owns("Emotes", item.Id) then
			UIKit.Button({ Name = item.Id, Text = item.Emoji, Size = UDim2.fromOffset(72, 56), Gradient = "Panel", LayoutOrder = i, ZIndex = 22, MaxTextSize = 30, OnClick = function()
				UIKit.Remote("PlayEmote"):FireServer(item.Id)
				UIKit.Hide(emotePopup)
			end, Parent = grid })
		end
	end
end

function MatchHUD.RefreshBoosters()
	local cur = MatchHUD.Current
	local data = ProfileController.Get()
	local show = cur ~= nil and not cur.Ended and cur.Mode == "Bot" and cur.YourSide ~= "Spectator"
	hintButton.Instance.Visible = show
	undoButton.Instance.Visible = show
	if data then
		hintButton:SetText("💡 HINT x" .. (data.Boosters.Hint or 0))
		undoButton:SetText("↩️ UNDO x" .. (data.Boosters.Undo or 0))
	end
end

function MatchHUD.Init()
	screen = UIKit.GetScreen("MatchHUD", 20)
	root = UIKit.New("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = screen })

	buildCard("Chess")
	buildCard("Checkers")

	local center = UIKit.Panel({ Name = "TurnPanel", Size = UDim2.fromOffset(260, 86), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0), StrokeColor = UIKit.Colors.Gold, Parent = root })
	turnLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 6), MaxTextSize = 22, Parent = center })
	timerLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 36), MaxTextSize = 18, Parent = center })
	local timerBack = UIKit.New("Frame", { Size = UDim2.new(1, -30, 0, 6), Position = UDim2.fromOffset(15, 58), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = center })
	UIKit.Corner(timerBack, UDim.new(1, 0))
	timerFill = UIKit.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = timerBack })
	UIKit.Corner(timerFill, UDim.new(1, 0))
	UIKit.Gradient(timerFill, "Gold", 0)
	roundLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 68), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 14, Parent = center })

	dangerLabel = UIKit.Label({ Text = "⚠️ KING IN DANGER", Size = UDim2.fromOffset(260, 26), Position = UDim2.new(0.5, 0, 0, 104), AnchorPoint = Vector2.new(0.5, 0), Gradient = "Danger", StrokeThickness = 3, Parent = root })
	dangerLabel.Visible = false

	logFrame = UIKit.New("Frame", { Name = "Log", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(330, 150), Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Parent = root })
	UIKit.List(logFrame, 5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom)

	abilityBar = UIKit.New("Frame", { Name = "Abilities", BackgroundTransparency = 1, Size = UDim2.fromOffset(520, 60), Position = UDim2.new(0.5, 0, 1, -12), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
	UIKit.List(abilityBar, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom)

	hintLabel = UIKit.Label({ Text = "", Size = UDim2.fromOffset(600, 24), Position = UDim2.new(0.5, 0, 1, -132), AnchorPoint = Vector2.new(0.5, 1), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 20, Parent = root })
	hintLabel.Visible = false

	endTurnButton = UIKit.Button({
		Name = "EndTurn",
		Text = "✋ END TURN",
		Size = UDim2.fromOffset(200, 44),
		Position = UDim2.new(0.5, 0, 1, -80),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Danger",
		Visible = false,
		MaxTextSize = 26,
		OnClick = function()
			InputController.EndTurn()
		end,
		Parent = root,
	})

	local buttons = UIKit.New("Frame", { Name = "Buttons", BackgroundTransparency = 1, Size = UDim2.fromOffset(210, 300), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), Parent = root })
	UIKit.List(buttons, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
	UIKit.Button({ Name = "Help", Text = "❓ RULES", Size = UDim2.fromOffset(140, 38), Gradient = "Panel", LayoutOrder = 2, MaxTextSize = 17, OnClick = function()
		UIKit.Show(helpFrame)
	end, Parent = buttons })
	autoButton = UIKit.Button({ Name = "Auto", Text = "🤖 AUTO MOVE", Size = UDim2.fromOffset(200, 44), Gradient = "Green", LayoutOrder = 3, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Auto" })
	end, Parent = buttons })
	resignButton = UIKit.Button({ Name = "Resign", Text = "🏳️ RESIGN", Size = UDim2.fromOffset(140, 38), Gradient = "Panel", LayoutOrder = 4, MaxTextSize = 17, OnClick = function()
		UIKit.Show(confirmFrame)
	end, Parent = buttons })
	stopButton = UIKit.Button({ Name = "StopWatching", Text = "👀 STOP WATCHING", Size = UDim2.fromOffset(200, 44), Gradient = "Purple", LayoutOrder = 5, Visible = false, MaxTextSize = 18, OnClick = function()
		UIKit.Remote("Spectate"):FireServer({ Stop = true })
	end, Parent = buttons })

	emoteRow = UIKit.New("Frame", { Name = "Emotes", BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 50), Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Parent = root })
	UIKit.List(emoteRow, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	UIKit.Button({ Name = "Emotes", Text = "😀", Size = UDim2.fromOffset(52, 44), Gradient = "Panel", LayoutOrder = 1, MaxTextSize = 24, OnClick = function()
		if emotePopup.Visible then
			UIKit.Hide(emotePopup)
		else
			MatchHUD.RefreshEmotes()
			UIKit.Show(emotePopup)
		end
	end, Parent = emoteRow })
	emotePopup = UIKit.Panel({ Name = "EmotePopup", Size = UDim2.fromOffset(330, 200), Position = UDim2.new(0, 14, 1, -70), AnchorPoint = Vector2.new(0, 1), StrokeColor = UIKit.Colors.Purple, Visible = false, ZIndex = 20, Parent = root })
	local emoteGrid = UIKit.New("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), ZIndex = 21, Parent = emotePopup })
	UIKit.New("UIGridLayout", { CellSize = UDim2.fromOffset(72, 56), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = emoteGrid })

	hintButton = UIKit.Button({ Name = "Hint", Text = "💡 HINT", Size = UDim2.fromOffset(200, 44), Gradient = "Gold", LayoutOrder = 0, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Hint" })
	end, Parent = buttons })
	undoButton = UIKit.Button({ Name = "Undo", Text = "↩️ UNDO", Size = UDim2.fromOffset(200, 44), Gradient = "Chess", LayoutOrder = 0, Visible = false, MaxTextSize = 20, OnClick = function()
		UIKit.Remote("MatchAction"):FireServer({ Type = "Undo" })
	end, Parent = buttons })
	ProfileController.Changed:Connect(function()
		MatchHUD.RefreshBoosters()
	end)

	vsFrame = UIKit.New("Frame", { Name = "VS", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, ZIndex = 30, Parent = screen })

	confirmFrame = UIKit.Panel({ Name = "ConfirmResign", Size = UDim2.fromOffset(440, 200), StrokeColor = UIKit.Colors.Danger, Visible = false, ZIndex = 50, Parent = screen })
	UIKit.Label({ Text = "Resign this match?", Size = UDim2.new(1, -30, 0, 50), Position = UDim2.fromOffset(15, 20), ZIndex = 51, Parent = confirmFrame })
	UIKit.Button({ Text = "YES, RESIGN", Size = UDim2.fromOffset(190, 56), Position = UDim2.new(0.5, -8, 1, -24), AnchorPoint = Vector2.new(1, 1), Gradient = "Danger", ZIndex = 51, OnClick = function()
		confirmFrame.Visible = false
		UIKit.Remote("MatchAction"):FireServer({ Type = "Resign" })
	end, Parent = confirmFrame })
	UIKit.Button({ Text = "KEEP PLAYING", Size = UDim2.fromOffset(190, 56), Position = UDim2.new(0.5, 8, 1, -24), AnchorPoint = Vector2.new(0, 1), Gradient = "Green", ZIndex = 51, OnClick = function()
		UIKit.Hide(confirmFrame)
	end, Parent = confirmFrame })

	buildPromotion()
	buildHelp()

	UIKit.Remote("MatchStarted").OnClientEvent:Connect(onStarted)
	UIKit.Remote("MatchState").OnClientEvent:Connect(onState)
	UIKit.Remote("MatchEvent").OnClientEvent:Connect(onEvent)
	UIKit.Remote("MatchEnded").OnClientEvent:Connect(onEnded)
	UIKit.Remote("PlayEmote").OnClientEvent:Connect(onEmote)

	BoardRenderer.StateApplied:Connect(function(state)
		if MatchHUD.Current then
			updateCards(state)
			-- InputController.Refresh უკვე გაეშვა (იმავე სიგნალით) — ვაახლებთ ტექსტს / ღილაკებს
			task.defer(updateTurn, state)
		end
	end)
	BoardRenderer.EventPlayed:Connect(onEventPlayed)
	InputController.ModeChanged:Connect(updateAbilities)
	InputController.Message:Connect(function(text, kind)
		hint(text, kind)
	end)

	-- ⌨️ კლავიატურა
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not MatchHUD.Current or MatchHUD.Current.Ended then
			return
		end
		local cur = MatchHUD.Current
		local key = input.KeyCode
		if key == Enum.KeyCode.Space then
			InputController.EndTurn()
		elseif cur.YourSide ~= "Spectator" then
			local map = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
			local n = map[key]
			local state = InputController.GetLocalState()
			if n and state then
				local id = state.Loadouts[cur.YourSide][n]
				if id then
					InputController.StartAbility(id)
				end
			end
		end
	end)
end

function MatchHUD.Start()
	RunService.Heartbeat:Connect(function()
		local cur = MatchHUD.Current
		if not cur or cur.Ended then
			return
		end
		local function fmt(sec: number): string
			sec = math.max(0, math.ceil(sec))
			return string.format("%d:%02d", sec // 60, sec % 60)
		end
		-- ⏱️ ორივე მოთამაშის საათი ბარათებზე
		if cur.Clock then
			local serverNow = workspace:GetServerTimeNow()
			for _, sd in SIDES do
				local left = cur.Clock[sd] or 0
				if sd == cur.ClockSide and cur.ClockServerTime then
					left -= serverNow - cur.ClockServerTime
				end
				local c = cards[sd]
				if c and c.Clock then
					c.Clock.Text = "⏱️ " .. fmt(left)
					c.Clock.TextColor3 = if left <= 20 then UIKit.Colors.Danger elseif sd == cur.ClockSide then Color3.new(1, 1, 1) else UIKit.Colors.TextDim
				end
			end
		end
		if cur.Deadline then
			local left = math.max(0, cur.Deadline - workspace:GetServerTimeNow())
			timerLabel.Text = "⏱️ " .. fmt(left)
			timerLabel.TextColor3 = if left <= 20 then UIKit.Colors.Danger else Color3.new(1, 1, 1)
			local total = cur.TurnTime or 300
			timerFill.Size = UDim2.fromScale(math.clamp(left / math.max(1, total), 0, 1), 1)
			local whole = math.ceil(left)
			if left <= 10 and left > 0 and whole ~= lastTick and InputController.IsMyTurn() then
				lastTick = whole
				SoundController.Play("Tick")
			end
		elseif cur.ClockSide and cards[cur.ClockSide] and cards[cur.ClockSide].Clock.Text ~= "" then
			timerLabel.Text = cards[cur.ClockSide].Clock.Text
			timerLabel.TextColor3 = Color3.new(1, 1, 1)
		else
			timerLabel.Text = "⏱️ ∞"
			timerFill.Size = UDim2.fromScale(1, 1)
		end
	end)
end

return MatchHUD
