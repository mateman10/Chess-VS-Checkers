--[[
	LobbyController — Chess VS Checkers!
	• დეკორაციების ანიმაცია (CollectionService თეგები): "Spin" (ტრიალი), "Bob" (ზემოთ-ქვემოთ), "JumpPad" (ახტომა)
	• ProximityPrompt-ები: ⚡ Quick Match პორტალი, 🤖 ბოტის კარები, 🛒 მაღაზია, 🎟️ Codes, 🎁 Daily
	• Expert კარის ბოქლომი ქრება, როცა OMEGA გაიხსნება
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Client = script.Parent.Parent
local UI = Client:WaitForChild("UI")
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local PlayMenu = require(UI.PlayMenu)

local player = Players.LocalPlayer

local LobbyController = {}

local spinners = {} -- [inst] = { Base = CFrame, Speed = deg/s }
local bobbers = {} -- [inst] = { Base = CFrame, Height, Speed, Phase }
local padCooldown = 0

local function pivotOf(inst: Instance): CFrame?
	if inst:IsA("Model") then
		return inst:GetPivot()
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end
	return nil
end

local function setPivot(inst: Instance, cf: CFrame)
	if inst:IsA("Model") then
		inst:PivotTo(cf)
	elseif inst:IsA("BasePart") then
		inst.CFrame = cf
	end
end

local function addSpin(inst: Instance)
	local base = pivotOf(inst)
	if base then
		spinners[inst] = { Base = base, Speed = inst:GetAttribute("SpinSpeed") or 30 }
	end
end

local function addBob(inst: Instance)
	local base = pivotOf(inst)
	if base then
		bobbers[inst] = {
			Base = base,
			Height = inst:GetAttribute("BobHeight") or 1,
			Speed = inst:GetAttribute("BobSpeed") or 1,
			Phase = math.random() * math.pi * 2,
		}
	end
end

local function onPrompt(prompt: ProximityPrompt)
	local action = prompt:GetAttribute("Action")
	if action == "QuickMatch" then
		PlayMenu.Open("Quick")
	elseif action == "BotDoor" then
		PlayMenu.Open("Bot", { Level = prompt:GetAttribute("Level") })
	elseif action == "VIPLounge" then
		if player:GetAttribute("Pass_VIP") then
			UIKit.Remote("LobbyAction"):FireServer({ Action = "VIPLounge" })
		else
			local ok, ShopUI = pcall(require, UI:FindFirstChild("ShopUI"))
			if ok and ShopUI then
				ShopUI.PromptPass("VIP")
			end
		end
	elseif action == "LeaveLounge" then
		UIKit.Remote("LobbyAction"):FireServer({ Action = "LeaveLounge" })
	elseif action == "Shop" or action == "Codes" or action == "Daily" then
		local map = { Shop = "ShopUI", Codes = "CodesUI", Daily = "DailyRewardUI" }
		local module = UI:FindFirstChild(map[action])
		local opened = false
		if module then
			local ok, ui = pcall(require, module)
			if ok and type(ui) == "table" and type(ui.Open) == "function" then
				ui.Open()
				opened = true
			end
		end
		if not opened then
			Notifications.Toast("🚧 Coming in the next update!", "Info", 2.5)
		end
	end
end

local function setupJumpPad(pad: BasePart)
	pad.Touched:Connect(function(hit)
		local char = player.Character
		if not char or not hit:IsDescendantOf(char) then
			return
		end
		if os.clock() - padCooldown < 0.8 then
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		padCooldown = os.clock()
		local power = pad:GetAttribute("Power") or 90
		local push = pad:GetAttribute("Push") or 20
		local dir = Vector3.new(pad:GetAttribute("DirX") or 0, 0, pad:GetAttribute("DirZ") or 0)
		root.AssemblyLinearVelocity = dir * push + Vector3.new(0, power, 0)
		UIKit.PlaySound("JumpPad")
	end)
end

local function updateExpertLock()
	local lobby = workspace:FindFirstChild("Lobby")
	local arena = lobby and lobby:FindFirstChild("BotArena")
	local door = arena and arena:FindFirstChild("DoorExpert")
	local lock = door and door:FindFirstChild("Lock")
	if lock then
		local unlocked = player:GetAttribute("ExpertUnlocked") == true
		for _, p in lock:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if unlocked then 1 else 0
			end
		end
		for _, p in lock:GetChildren() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if unlocked then 1 else 0
			end
		end
	end
end

function LobbyController.Init()
	for _, inst in CollectionService:GetTagged("Spin") do
		addSpin(inst)
	end
	for _, inst in CollectionService:GetTagged("Bob") do
		addBob(inst)
	end
	for _, pad in CollectionService:GetTagged("JumpPad") do
		if pad:IsA("BasePart") then
			setupJumpPad(pad)
		end
	end
	CollectionService:GetInstanceAddedSignal("Spin"):Connect(function(inst)
		task.wait(0.1)
		addSpin(inst)
	end)
	CollectionService:GetInstanceAddedSignal("Bob"):Connect(function(inst)
		task.wait(0.1)
		addBob(inst)
	end)
	CollectionService:GetInstanceRemovedSignal("Spin"):Connect(function(inst)
		spinners[inst] = nil
	end)
	CollectionService:GetInstanceRemovedSignal("Bob"):Connect(function(inst)
		bobbers[inst] = nil
	end)
	CollectionService:GetInstanceAddedSignal("JumpPad"):Connect(function(pad)
		if pad:IsA("BasePart") then
			setupJumpPad(pad)
		end
	end)

	ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
		if who == player then
			onPrompt(prompt)
		end
	end)

	player:GetAttributeChangedSignal("ExpertUnlocked"):Connect(updateExpertLock)
	task.delay(2, updateExpertLock)
end

function LobbyController.Start()
	local t = 0
	RunService.RenderStepped:Connect(function(dt)
		t += dt
		-- ⚡ შორს მყოფ ობიექტებს არ ვამოძრავებთ (FPS-ისთვის — გრაფიკა მაღალ ხარისხზე რჩება)
		local camPos = workspace.CurrentCamera.CFrame.Position
		local function far(base: CFrame): boolean
			return (base.Position - camPos).Magnitude > 160
		end
		for inst, s in spinners do
			if not inst.Parent then
				spinners[inst] = nil
				continue
			end
			if far(s.Base) then
				continue
			end
			if not bobbers[inst] then
				setPivot(inst, s.Base * CFrame.Angles(0, math.rad(s.Speed * t), 0))
			end
		end
		for inst, b in bobbers do
			if not inst.Parent then
				bobbers[inst] = nil
				continue
			end
			if far(b.Base) then
				continue
			end
			local offset = Vector3.new(0, math.sin(t * b.Speed * math.pi + b.Phase) * b.Height, 0)
			local spin = spinners[inst]
			local rot = if spin then CFrame.Angles(0, math.rad(spin.Speed * t), 0) else CFrame.identity
			setPivot(inst, (b.Base + offset) * rot)
		end
	end)
end

return LobbyController
