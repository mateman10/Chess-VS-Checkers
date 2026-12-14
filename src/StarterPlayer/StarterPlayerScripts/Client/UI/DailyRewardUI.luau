--[[
	DailyRewardUI — Chess VS Checkers!
	🎁 7 დღის კალენდარი. დღევანდელი ჯილდო ბზინავს → CLAIM. 👑 VIP-ს დამატებითი ბონუსი.
	თუ ჯილდო ხელმისაწვდომია, ფანჯარა თამაშში შესვლისას ავტომატურად იხსნება.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))
local EffectsController = require(Client:WaitForChild("Controllers"):WaitForChild("EffectsController"))

local DailyRewardUI = {}

local win
local grid: Frame
local claimButton
local info: TextLabel
local autoOpened = false

local function render()
	local data = ProfileController.Get()
	if not data or not data.Daily then
		return
	end
	local d = data.Daily
	for _, c in grid:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	for i, reward in d.Rewards do
		local isToday = i == d.Index
		local claimed = (i < d.Index) or (isToday and not d.CanClaim)
		local tile = UIKit.Panel({
			Name = "Day" .. i,
			Size = UDim2.fromOffset(110, 150),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = if i == 7 then "Purple" elseif isToday and d.CanClaim then "Gold" else "Panel",
			StrokeColor = if isToday then Color3.new(1, 1, 1) else UIKit.Colors.Stroke,
			StrokeThickness = if isToday then 5 else 2,
			LayoutOrder = i,
			Parent = grid,
		})
		UIKit.Label({ Text = "DAY " .. i, Size = UDim2.new(1, -10, 0, 24), Position = UDim2.fromOffset(5, 8), MaxTextSize = 20, Parent = tile })
		UIKit.Label({ Text = if reward.Gems then "💎" else "💰", Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, 36), Stroke = false, Parent = tile })
		UIKit.Label({ Text = if reward.Gems then ("+" .. reward.Gems) else ("+" .. reward.Coins), Size = UDim2.new(1, -10, 0, 28), Position = UDim2.fromOffset(5, 92), Gradient = "Gold", MaxTextSize = 24, Parent = tile })
		if claimed then
			local done = UIKit.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 4, Parent = tile })
			UIKit.Corner(done)
			UIKit.Label({ Text = "✅", Size = UDim2.fromScale(0.6, 0.4), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = false, ZIndex = 5, Parent = done })
		end
	end
	claimButton:SetEnabled(d.CanClaim)
	claimButton:SetText(if d.CanClaim then "🎁 CLAIM DAY " .. d.Index else "⏰ Come back tomorrow!")
	local vip = if ProfileController.HasPass("VIP") then string.format("   👑 VIP bonus: +%d 💰 +%d 💎", d.VIPBonus.Coins, d.VIPBonus.Gems) else "   👑 VIP gets +50 💰 +1 💎 every day!"
	info.Text = "🔥 Streak: " .. d.Streak .. " day(s) — don't miss a day or it resets!" .. vip
end

function DailyRewardUI.Init()
	win = UIKit.Window("Daily", "🎁 DAILY REWARDS", Vector2.new(900, 380), "Gold")
	grid = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 160), Position = UDim2.fromOffset(0, 10), Parent = win.Content })
	UIKit.List(grid, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	info = UIKit.Label({ Text = "", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 180), Font = UIKit.Theme.Fonts.Bold, MaxTextSize = 18, Parent = win.Content })
	claimButton = UIKit.Button({
		Text = "🎁 CLAIM",
		Size = UDim2.fromOffset(320, 62),
		Position = UDim2.new(0.5, 0, 1, -10),
		AnchorPoint = Vector2.new(0.5, 1),
		Gradient = "Green",
		MaxTextSize = 28,
		OnClick = function()
			local r = ProfileController.Invoke("ClaimDaily")
			Notifications.Toast(r.Message or "", if r.Ok then "Reward" else "Error", 4)
			if r.Ok then
				local cam = workspace.CurrentCamera
				EffectsController.Confetti(cam.CFrame.Position + cam.CFrame.LookVector * 12, 30)
			end
		end,
		Parent = win.Content,
	})
	win.OnOpen = render
	ProfileController.Changed:Connect(function(data)
		if win.IsOpen() then
			render()
		end
		if not autoOpened and data.Daily and data.Daily.CanClaim and data.TutorialDone then
			autoOpened = true
			task.delay(2, function()
				DailyRewardUI.Open()
			end)
		end
	end)
end

function DailyRewardUI.Open()
	win.Open()
end

return DailyRewardUI
