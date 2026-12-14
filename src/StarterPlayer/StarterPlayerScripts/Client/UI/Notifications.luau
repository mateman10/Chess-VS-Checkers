--[[
	Notifications — Chess VS Checkers!
	• Toast-ები (მარჯვნივ ზემოთ): ინფორმაცია / შეცდომა / წარმატება
	• Banner (ეკრანის ცენტრში დიდი ტექსტი): „YOUR TURN!“, „VICTORY!“, „MEGA COMBO!!!“
]]

local TweenService = game:GetService("TweenService")

local UI = script.Parent
local UIKit = require(UI.UIKit)

local Notifications = {}

local screen: ScreenGui
local toastHolder: Frame
local bannerHolder: Frame

local KIND = {
	Info = { Icon = "💬", Color = UIKit.Colors.Chess },
	Success = { Icon = "✅", Color = UIKit.Colors.Green },
	Error = { Icon = "⛔", Color = UIKit.Colors.Danger },
	Warning = { Icon = "⚠️", Color = UIKit.Colors.Gold },
	Reward = { Icon = "🎁", Color = UIKit.Colors.Gold },
}

function Notifications.Init()
	screen = UIKit.GetScreen("Notifications", 50)

	toastHolder = UIKit.New("Frame", {
		Name = "Toasts",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 360, 1, -120),
		Position = UDim2.new(1, -16, 0, 90),
		AnchorPoint = Vector2.new(1, 0),
		Parent = screen,
	})
	UIKit.List(toastHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right)

	bannerHolder = UIKit.New("Frame", {
		Name = "Banner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 150),
		Position = UDim2.fromScale(0.5, 0.36),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = screen,
	})

	UIKit.Remote("Notify").OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then
			Notifications.Toast(payload.Text, payload.Kind, payload.Duration)
		end
	end)
end

function Notifications.Toast(text: string, kind: string?, duration: number?)
	local k = KIND[kind or "Info"] or KIND.Info
	local toast = UIKit.Panel({
		Name = "Toast",
		Size = UDim2.fromOffset(340, 58),
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		StrokeColor = k.Color,
		StrokeThickness = 3,
		Parent = toastHolder,
	})
	toast.LayoutOrder = math.floor(os.clock() * 100)
	UIKit.Label({
		Text = k.Icon,
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(0, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Stroke = false,
		Parent = toast,
	})
	UIKit.Label({
		Text = text,
		Size = UDim2.new(1, -66, 1, -12),
		Position = UDim2.new(0, 56, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Font = UIKit.Theme.Fonts.Bold,
		XAlign = Enum.TextXAlignment.Left,
		MaxTextSize = 20,
		Parent = toast,
	})
	UIKit.Show(toast, 0.5)
	UIKit.PlaySound("Notify")
	task.delay(duration or 3, function()
		if toast.Parent then
			local t = TweenService:Create(toast, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
			t:Play()
			UIKit.Hide(toast)
			task.wait(0.3)
			toast:Destroy()
		end
	end)
end

-- დიდი ტექსტი ეკრანის ცენტრში
function Notifications.Banner(text: string, gradient: string?, duration: number?, subtitle: string?)
	bannerHolder:ClearAllChildren()
	local holder = UIKit.New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = bannerHolder,
	})
	local title = UIKit.Label({
		Text = text,
		Size = UDim2.new(0.8, 0, 0, 96),
		Position = UDim2.fromScale(0.5, 0.35),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Gradient = gradient or "Gold",
		StrokeThickness = 4,
		Parent = holder,
	})
	if subtitle then
		UIKit.Label({
			Text = subtitle,
			Size = UDim2.new(0.7, 0, 0, 36),
			Position = UDim2.fromScale(0.5, 0.85),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Font = UIKit.Theme.Fonts.Bold,
			StrokeThickness = 2,
			Parent = holder,
		})
	end
	UIKit.Show(holder, 0.3)
	local rot = TweenService:Create(title, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = -3 })
	title.Rotation = 6
	rot:Play()
	task.delay(duration or 1.6, function()
		if holder.Parent then
			UIKit.Hide(holder)
			task.wait(0.25)
			holder:Destroy()
		end
	end)
end

return Notifications
