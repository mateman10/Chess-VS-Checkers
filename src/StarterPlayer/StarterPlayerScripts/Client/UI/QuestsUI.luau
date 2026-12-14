--[[
	QuestsUI — Chess VS Checkers!
	📜 ყოველდღიური (3) და ყოველკვირეული დავალებები: პროგრესის ზოლი, ჯილდო, CLAIM ღილაკი, დრო განახლებამდე.
]]

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local QuestsUI = {}

local win
local list: Frame
local timerLabel: TextLabel

local function row(q, order: number, weekly: boolean)
	local done = q.Progress >= q.Goal
	local r = UIKit.Panel({
		Name = q.Id,
		Size = UDim2.new(1, -10, 0, 92),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Gradient = if weekly then "Purple" else "Panel",
		StrokeColor = if done and not q.Claimed then UIKit.Colors.Gold else UIKit.Colors.Stroke,
		LayoutOrder = order,
		Parent = list,
	})
	UIKit.Label({ Text = (if weekly then "📅 WEEKLY: " else "📜 ") .. q.Text, Size = UDim2.new(1, -230, 0, 30), Position = UDim2.fromOffset(16, 10), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	local back = UIKit.New("Frame", { Size = UDim2.new(1, -250, 0, 18), Position = UDim2.fromOffset(16, 50), BackgroundColor3 = Color3.fromRGB(11, 11, 11), Parent = r })
	UIKit.Corner(back, UDim.new(1, 0))
	local fill = UIKit.New("Frame", { Size = UDim2.fromScale(math.clamp(q.Progress / q.Goal, 0, 1), 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = back })
	UIKit.Corner(fill, UDim.new(1, 0))
	UIKit.Gradient(fill, if done then "Gold" else "Green", 0)
	UIKit.Label({ Text = q.Progress .. " / " .. q.Goal, Size = UDim2.fromScale(1, 1), Font = UIKit.Theme.Fonts.Black, MaxTextSize = 14, ZIndex = 2, Parent = back })
	local reward = if q.Gems then ("💎 " .. q.Gems) else ("💰 " .. (q.Coins or 0))
	UIKit.Label({ Text = reward, Size = UDim2.fromOffset(90, 30), Position = UDim2.new(1, -220, 0, 44), Gradient = "Gold", MaxTextSize = 22, Parent = r })
	local b = UIKit.Button({
		Text = if q.Claimed then "✅ DONE" elseif done then "CLAIM!" else "…",
		Size = UDim2.fromOffset(120, 50),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = if done and not q.Claimed then "Green" else "Panel",
		MaxTextSize = 22,
		OnClick = function()
			local res = ProfileController.Invoke("ClaimQuest", q.Id)
			Notifications.Toast(res.Message or "", if res.Ok then "Reward" else "Error", 2.5)
		end,
		Parent = r,
	})
	b:SetEnabled(done and not q.Claimed)
end

local function render()
	if not win.IsOpen() then
		return
	end
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local data = ProfileController.Get()
	if not data or not data.Quests then
		return
	end
	for i, q in data.Quests.Daily do
		row(q, i, false)
	end
	row(data.Quests.Weekly, 10, true)
end

function QuestsUI.Init()
	win = UIKit.Window("Quests", "📜 QUESTS", Vector2.new(760, 520), "Green")
	timerLabel = UIKit.Label({ Text = "", Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 4), Font = UIKit.Theme.Fonts.Bold, Color = UIKit.Colors.TextDim, MaxTextSize = 18, Parent = win.Content })
	list = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -40), UDim2.fromOffset(0, 36))
	UIKit.List(list, 10)
	UIKit.Padding(list, 4)
	win.OnOpen = render
	ProfileController.Changed:Connect(render)
	task.spawn(function()
		while true do
			task.wait(1)
			local data = ProfileController.Get()
			if win.IsOpen() and data and data.Quests then
				data.Quests.ResetsIn = math.max(0, data.Quests.ResetsIn - 1)
				timerLabel.Text = string.format("⏰ New daily quests in %dh %dm", data.Quests.ResetsIn // 3600, (data.Quests.ResetsIn % 3600) // 60)
			end
		end
	end)
end

function QuestsUI.Open()
	win.Open()
end

return QuestsUI
