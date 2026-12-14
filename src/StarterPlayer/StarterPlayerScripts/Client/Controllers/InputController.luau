--[[
	InputController — Chess VS Checkers!
	მაუსით / თითით თამაში:
	  1. დააჭირე შენს ფიგურას → გამოჩნდება მონიშვნები:
	     🟢 სვლა · 🔴 BONK · 🔵 ფარის გატეხვა
	  2. დააჭირე მონიშნულ უჯრას → სვლა იგზავნება სერვერზე (სერვერი ამოწმებს)
	  3. უნარის ბარათი → მონიშნე სამიზნე (💜) — ან ჯერ ფიგურა (💙), მერე ადგილი
	  ჯაჭვის დროს ფიგურა ავტომატურად არჩეულია. Esc / მარჯვენა ღილაკი = გაუქმება.

	ლეგალურ სვლებს კლიენტიც ითვლის იმავე RulesEngine-ით, რომელსაც სერვერი იყენებს.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RulesEngine = require(Shared.Rules.RulesEngine)
local AbilityConfig = require(Shared.Config.AbilityConfig)
local Signal = require(Shared.Util.Signal)

local Controllers = script.Parent
local BoardRenderer = require(Controllers.BoardRenderer)
local SoundController = require(Controllers.SoundController)

local InputController = {}
InputController.ModeChanged = Signal.new() -- (mode, abilityId)
InputController.Message = Signal.new() -- (text, kind)
-- MatchHUD აყენებს: function(callback(kind))
InputController.OnPromotion = nil

local REASONS = {
	Energy = "Not enough ⚡ energy!",
	UltLimit = "Ultimate already used (max 2 per match, 1 per turn)!",
	QuickUsed = "You already used a Quick ability this turn!",
	MaxUses = "No uses left for this ability!",
	AfterMove = "Abilities can only be used at the start of your turn!",
	NotYourTurn = "Wait for your turn!",
	Active = "Already active!",
	NotEquipped = "This ability isn't equipped.",
}

local side: string? = nil
local active = false
local localState = nil
local legal = {}
local selected: number? = nil
local mode = "Idle" -- "Idle" | "Piece" | "AbilityTarget" | "AbilityFrom" | "AbilityTo"
local abilityId: string? = nil
local abilityActions = {}
local abilityFrom: number? = nil
local pending = false
local pendingSince = 0
local hoverIdx: number? = nil

local function remote()
	return Shared:WaitForChild("Remotes"):WaitForChild("MatchAction")
end

local function myTurn(): boolean
	if not active or not localState or pending then
		return false
	end
	if BoardRenderer.IsBusy() then
		return false
	end
	return localState.Turn == side and localState.Winner == nil
end

local function setMode(m: string, id: string?)
	mode = m
	abilityId = id
	InputController.ModeChanged:Fire(m, id)
end

local function clearSelection()
	selected = nil
	abilityFrom = nil
	abilityActions = {}
	setMode("Idle", nil)
	BoardRenderer.SetLayer("Interaction", nil)
end

local function movesFrom(i: number)
	local list = {}
	for _, a in legal do
		if a.Type == "Move" and a.From == i then
			table.insert(list, a)
		end
	end
	return list
end

local function moveKind(a): string
	if a.Over or a.Capture then
		local victim = a.Capture and localState.Pieces[a.Capture]
		if victim and victim.HP > 1 then
			return "Shield"
		end
		return "Capture"
	end
	return "Move"
end

local function showPiece(i: number)
	local list = { { Idx = i, Kind = "Select" } }
	for _, a in movesFrom(i) do
		table.insert(list, { Idx = a.To, Kind = moveKind(a) })
	end
	BoardRenderer.SetLayer("Interaction", list)
end

local function send(action)
	pending = true
	pendingSince = os.clock()
	BoardRenderer.SetLayer("Interaction", nil)
	remote():FireServer(action)
	selected = nil
	abilityFrom = nil
	setMode("Idle", nil)
end

local function sendMove(a)
	if a.Promotion and InputController.OnPromotion then
		InputController.OnPromotion(function(kind)
			send({ Type = "Move", From = a.From, To = a.To, Promote = kind })
		end)
		return
	end
	send({ Type = "Move", From = a.From, To = a.To })
end

local function selectPiece(i: number): boolean
	if #movesFrom(i) == 0 then
		return false
	end
	selected = i
	setMode("Piece", nil)
	SoundController.Play("Select")
	showPiece(i)
	return true
end

-- ჯაჭვის დროს: ფიგურა ავტომატურად არჩეულია
local function autoSelectChain()
	if localState and localState.Chain and myTurn() then
		local p = localState.Pieces[localState.Chain.PieceId]
		if p then
			selectPiece(RulesEngine.BoardState.Idx(p.X, p.Y))
		end
	end
end

---------------------------------------------------------------------------
-- უნარები
---------------------------------------------------------------------------
local function showAbility()
	local list = {}
	if mode == "AbilityTarget" then
		for _, a in abilityActions do
			table.insert(list, { Idx = a.Target, Kind = "Ability" })
		end
	elseif mode == "AbilityFrom" then
		local seen = {}
		for _, a in abilityActions do
			if not seen[a.From] then
				seen[a.From] = true
				table.insert(list, { Idx = a.From, Kind = "From" })
			end
		end
	elseif mode == "AbilityTo" then
		table.insert(list, { Idx = abilityFrom, Kind = "Select" })
		for _, a in abilityActions do
			if a.From == abilityFrom then
				table.insert(list, { Idx = a.To, Kind = "Ability" })
			end
		end
	end
	BoardRenderer.SetLayer("Interaction", list)
end

function InputController.StartAbility(id: string)
	if not active or not localState then
		return
	end
	if mode ~= "Idle" and mode ~= "Piece" and abilityId == id then
		clearSelection()
		return
	end
	if not myTurn() then
		InputController.Message:Fire(REASONS.NotYourTurn, "Error")
		return
	end
	local ok, reason = RulesEngine.CanUseAbility(localState, side, id)
	if not ok then
		InputController.Message:Fire(REASONS[reason] or "Can't use that now!", "Error")
		SoundController.Play("Error")
		return
	end
	local actions = RulesEngine.GetAbilityActions(localState, side, id)
	if #actions == 0 then
		InputController.Message:Fire("No valid targets right now!", "Error")
		SoundController.Play("Error")
		return
	end
	local first = actions[1]
	if not first.Target and not first.From then
		send({ Type = "Ability", Id = id })
		return
	end
	selected = nil
	abilityActions = actions
	abilityFrom = nil
	SoundController.Play("Select", nil, 1.2)
	if first.Target then
		setMode("AbilityTarget", id)
	else
		setMode("AbilityFrom", id)
	end
	showAbility()
	local def = AbilityConfig.Abilities[id]
	InputController.Message:Fire(def.Icon .. " " .. def.Name .. ": choose a target (Esc to cancel)", "Info")
end

function InputController.CancelAbility()
	if mode == "AbilityTarget" or mode == "AbilityFrom" or mode == "AbilityTo" then
		clearSelection()
		autoSelectChain()
	end
end

function InputController.EndTurn()
	if myTurn() and localState and (localState.Phase == "Chain" or localState.Phase == "Extra") then
		send({ Type = "EndTurn" })
	end
end

---------------------------------------------------------------------------
-- დაწკაპუნება
---------------------------------------------------------------------------
local dragFrom: number? = nil

-- მაუსის ქვეშ მხოლოდ „საინტერესო“ უჯრა ნათდება: შენი ფიგურა, რომელსაც სვლა აქვს, ან სვლის ადგილი
local function isHoverable(i: number): boolean
	if #movesFrom(i) > 0 then
		return true
	end
	if selected then
		for _, a in movesFrom(selected) do
			if a.To == i then
				return true
			end
		end
	end
	for _, a in abilityActions do
		if a.Target == i or a.From == i or a.To == i then
			return true
		end
	end
	return false
end

-- 🖱️ რომელ უჯრას გულისხმობს მოთამაშე: თუ მაღალი ფიგურა ფარავს უჯრას, რომელზეც შეიძლება სვლა — ვირჩევთ იმ უჯრას
local function pickSquare(screenPos: Vector2): number?
	local pieceIdx, planeIdx = BoardRenderer.SquaresAt(screenPos)
	if pieceIdx ~= planeIdx and planeIdx then
		local function isTarget(i)
			if mode == "AbilityTarget" then
				for _, a in abilityActions do
					if a.Target == i then
						return true
					end
				end
			elseif mode == "AbilityTo" then
				for _, a in abilityActions do
					if a.From == abilityFrom and a.To == i then
						return true
					end
				end
			elseif selected then
				for _, a in movesFrom(selected) do
					if a.To == i then
						return true
					end
				end
			end
			return false
		end
		if isTarget(planeIdx) and not (pieceIdx and isTarget(pieceIdx)) then
			return planeIdx
		end
	end
	return pieceIdx
end

local function onClick(screenPos: Vector2)
	if not active then
		return
	end
	if not myTurn() then
		if localState and not localState.Winner and localState.Turn ~= side and not BoardRenderer.IsBusy() then
			InputController.Message:Fire(REASONS.NotYourTurn, "Info")
		end
		return
	end
	local i = pickSquare(screenPos)
	if not i then
		if mode == "Piece" and not (localState and localState.Chain) then
			clearSelection()
		end
		return
	end

	if mode == "AbilityTarget" then
		for _, a in abilityActions do
			if a.Target == i then
				send({ Type = "Ability", Id = abilityId, Target = i })
				return
			end
		end
		SoundController.Play("Error")
		return
	elseif mode == "AbilityFrom" or mode == "AbilityTo" then
		if mode == "AbilityTo" then
			for _, a in abilityActions do
				if a.From == abilityFrom and a.To == i then
					send({ Type = "Ability", Id = abilityId, From = a.From, To = a.To })
					return
				end
			end
		end
		for _, a in abilityActions do
			if a.From == i then
				abilityFrom = i
				mode = "AbilityTo"
				SoundController.Play("Select")
				showAbility()
				return
			end
		end
		SoundController.Play("Error")
		return
	end

	if selected then
		for _, a in movesFrom(selected) do
			if a.To == i then
				sendMove(a)
				return
			end
		end
		if i == selected and not (localState and localState.Chain) then
			clearSelection() -- იგივე ფიგურაზე მეორე კლიკი = გაუქმება
			return
		end
	end
	if not selectPiece(i) then
		local p = localState and RulesEngine.BoardState.PieceAt(localState, RulesEngine.BoardState.XY(i))
		if p and p.Side == side then
			SoundController.Play("Error")
			InputController.Message:Fire("That piece can't move right now", "Info")
		end
		if localState.Chain then
			autoSelectChain()
		else
			clearSelection()
		end
	end
end

---------------------------------------------------------------------------
-- საჯარო
---------------------------------------------------------------------------
function InputController.Init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if not active then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape or input.UserInputType == Enum.UserInputType.MouseButton2 then
			if mode ~= "Idle" then
				InputController.CancelAbility()
				if mode == "Piece" and not (localState and localState.Chain) then
					clearSelection()
				end
			end
			return
		end
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			onClick(Vector2.new(input.Position.X, input.Position.Y))
			dragFrom = if mode == "Piece" then selected else nil
		end
	end)

	-- ✋ გადათრევა: ფიგურას დააჭირე, გადაიტანე და გაუშვი სასურველ უჯრაზე
	UserInputService.InputEnded:Connect(function(input)
		if not active or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local from = dragFrom
		dragFrom = nil
		if not from or selected ~= from or mode ~= "Piece" or not myTurn() then
			return
		end
		local i = pickSquare(Vector2.new(input.Position.X, input.Position.Y))
		if i and i ~= from then
			for _, a in movesFrom(from) do
				if a.To == i then
					sendMove(a)
					return
				end
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not active or input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local i = if myTurn() then pickSquare(Vector2.new(input.Position.X, input.Position.Y)) else nil
		if i and not isHoverable(i) then
			i = nil
		end
		if i ~= hoverIdx then
			hoverIdx = i
			BoardRenderer.SetLayer("Hover", if i then { { Idx = i, Kind = "Hover" } } else nil)
		end
	end)

	BoardRenderer.StateApplied:Connect(function(state)
		InputController.Refresh(state)
	end)

	-- თუ სერვერმა არ უპასუხა 4 წამში — ვხსნით ბლოკს
	task.spawn(function()
		while true do
			task.wait(1)
			if pending and os.clock() - pendingSince > 4 then
				pending = false
			end
		end
	end)
end

function InputController.Begin(yourSide: string)
	side = yourSide
	active = yourSide == "Chess" or yourSide == "Checkers"
	pending = false
	clearSelection()
end

function InputController.End()
	active = false
	localState = nil
	legal = {}
	pending = false
	hoverIdx = nil
	clearSelection()
end

function InputController.Refresh(serialized)
	if not side then
		return
	end
	localState = RulesEngine.Deserialize(serialized)
	pending = false
	legal = if active and localState.Turn == side and not localState.Winner then RulesEngine.GetLegalActions(localState) else {}
	clearSelection()
	BoardRenderer.SetLayer("Hover", nil)
	hoverIdx = nil
	if localState.Chain then
		-- ანიმაციების დასრულებას ველოდებით, მერე ავტომატურად ვირჩევთ ჯაჭვის ფიგურას
		local token = localState
		task.spawn(function()
			local t0 = os.clock()
			while BoardRenderer.IsBusy() and os.clock() - t0 < 3 do
				task.wait(0.05)
			end
			if localState == token and mode == "Idle" then
				autoSelectChain()
			end
		end)
	end
end

function InputController.GetLocalState()
	return localState
end

function InputController.IsMyTurn(): boolean
	return myTurn()
end

function InputController.GetMode(): (string, string?)
	return mode, abilityId
end

return InputController
