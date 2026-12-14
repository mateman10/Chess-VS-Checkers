--[[
	SettingsUI — Chess VS Checkers!
	⚙️ 🎵 მუსიკა · 🔊 ხმები · 💡 Assist (მეფის საფრთხე) · 🎥 Reduced Motion (კამერის რყევა) · 📉 Low Graphics (ეფექტები)
	ინახება სერვერზე (DataStore) და მოქმედებს მაშინვე.
]]

local UI = script.Parent
local Client = UI.Parent
local Controllers = Client:WaitForChild("Controllers")
local UIKit = require(UI.UIKit)
local ProfileController = require(Controllers:WaitForChild("ProfileController"))
local SoundController = require(Controllers:WaitForChild("SoundController"))
local EffectsController = require(Controllers:WaitForChild("EffectsController"))
local CameraController = require(Controllers:WaitForChild("CameraController"))

local SettingsUI = {}
SettingsUI.Current = { Music = 0.5, SFX = 0.8, Assist = true, ReducedMotion = false, LowGraphics = false }

local win
local rows = {}
local applied = false

function SettingsUI.Apply(s)
	SettingsUI.Current = s
	SoundController.Volume = s.SFX * 1.25
	SoundController.SetMusicVolume(s.Music)
	EffectsController.Enabled = not s.LowGraphics
	CameraController.ReducedMotion = s.ReducedMotion
end

local function save()
	SettingsUI.Apply(SettingsUI.Current)
	UIKit.Remote("SaveSettings"):FireServer(SettingsUI.Current)
end

local function refresh()
	local s = SettingsUI.Current
	for key, r in rows do
		if r.Kind == "Slider" then
			r.Label.Text = string.format("%s  %d%%", r.Title, math.floor(s[key] * 100 + 0.5))
		else
			r.Button:SetText(if s[key] then "ON" else "OFF")
			r.Button:SetGradient(if s[key] then "Green" else "Panel")
		end
	end
end

local function sliderRow(parent: Instance, key: string, title: string, order: number)
	local r = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 62), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = order, Parent = parent })
	local label = UIKit.Label({ Text = title, Size = UDim2.new(1, -200, 1, -16), Position = UDim2.fromOffset(16, 8), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	for i, delta in { -0.1, 0.1 } do
		UIKit.Button({
			Text = if delta < 0 then "−" else "+",
			Size = UDim2.fromOffset(70, 46),
			Position = UDim2.new(1, if i == 1 then -160 else -84, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Gradient = if delta < 0 then "Danger" else "Green",
			MaxTextSize = 28,
			OnClick = function()
				SettingsUI.Current[key] = math.clamp(math.floor((SettingsUI.Current[key] + delta) * 10 + 0.5) / 10, 0, 1)
				refresh()
				save()
			end,
			Parent = r,
		})
	end
	rows[key] = { Kind = "Slider", Label = label, Title = title }
end

local function toggleRow(parent: Instance, key: string, title: string, desc: string, order: number)
	local r = UIKit.Panel({ Size = UDim2.new(1, -10, 0, 70), AnchorPoint = Vector2.zero, Position = UDim2.new(), StrokeThickness = 2, LayoutOrder = order, Parent = parent })
	UIKit.Label({ Text = title, Size = UDim2.new(1, -160, 0, 30), Position = UDim2.fromOffset(16, 6), XAlign = Enum.TextXAlignment.Left, MaxTextSize = 22, Parent = r })
	UIKit.Label({ Text = desc, Size = UDim2.new(1, -160, 0, 20), Position = UDim2.fromOffset(16, 40), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, XAlign = Enum.TextXAlignment.Left, MaxTextSize = 15, Parent = r })
	local b = UIKit.Button({
		Text = "ON",
		Size = UDim2.fromOffset(110, 48),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Gradient = "Green",
		MaxTextSize = 22,
		OnClick = function()
			SettingsUI.Current[key] = not SettingsUI.Current[key]
			refresh()
			save()
		end,
		Parent = r,
	})
	rows[key] = { Kind = "Toggle", Button = b }
end

function SettingsUI.Init()
	win = UIKit.Window("Settings", "⚙️ SETTINGS", Vector2.new(640, 520), "Chess")
	local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = win.Content })
	UIKit.List(list, 10)
	UIKit.Padding(list, 8)
	sliderRow(list, "Music", "🎵 Music", 1)
	sliderRow(list, "SFX", "🔊 Sounds", 2)
	toggleRow(list, "Assist", "💡 Assist Mode", "Show ⚠️ when your King is in danger", 3)
	toggleRow(list, "ReducedMotion", "🎥 Reduced Motion", "No camera shake", 4)
	toggleRow(list, "LowGraphics", "📉 Low Graphics", "Fewer particles & effects (faster on old phones)", 5)
	win.OnOpen = refresh
	ProfileController.Observe(function(data)
		if not applied and data.Settings then
			applied = true
			SettingsUI.Apply(data.Settings)
			refresh()
		end
	end)
end

function SettingsUI.Open()
	win.Open()
end

return SettingsUI
