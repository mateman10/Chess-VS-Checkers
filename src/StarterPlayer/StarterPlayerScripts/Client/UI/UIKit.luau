--[[
	UIKit — Chess VS Checkers!
	UI-ს „აგურები“: ScreenGui, პანელები, ღილაკები (hover / press ანიმაციით და ხმით), ტექსტები, გრადიენტები.
	ყველა ეკრანი კოდით იქმნება — StarterGui ცარიელია.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UITheme = require(Shared.Config.UITheme)

local player = Players.LocalPlayer

local UIKit = {}
UIKit.Theme = UITheme
UIKit.Colors = UITheme.Colors

---------------------------------------------------------------------------
-- ხმა
---------------------------------------------------------------------------
local soundController = nil
function UIKit.PlaySound(name: string)
	if not soundController then
		local ok, module = pcall(function()
			return require(script.Parent.Parent:WaitForChild("Controllers"):WaitForChild("SoundController"))
		end)
		if not ok then
			return
		end
		soundController = module
	end
	soundController.Play(name)
end

---------------------------------------------------------------------------
-- ზოგადი
---------------------------------------------------------------------------
function UIKit.New(className: string, props, children)
	local inst = Instance.new(className)
	local parent = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function UIKit.Corner(parent: Instance, radius: UDim?)
	return UIKit.New("UICorner", { CornerRadius = radius or UITheme.Corner, Parent = parent })
end

function UIKit.Stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?)
	return UIKit.New("UIStroke", {
		Color = color or UITheme.Colors.Stroke,
		Thickness = thickness or 2,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function UIKit.TextStroke(parent: Instance, thickness: number?)
	return UIKit.New("UIStroke", {
		Color = UITheme.Colors.Outline,
		Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function UIKit.Gradient(parent: Instance, key: string | { Color3 }, rotation: number?)
	local colors = if type(key) == "string" then UITheme.Gradients[key] else key
	return UIKit.New("UIGradient", {
		Color = ColorSequence.new(colors[1], colors[2]),
		Rotation = rotation or 90,
		Parent = parent,
	})
end

function UIKit.Padding(parent: Instance, px: number)
	return UIKit.New("UIPadding", {
		PaddingTop = UDim.new(0, px),
		PaddingBottom = UDim.new(0, px),
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		Parent = parent,
	})
end

function UIKit.List(parent: Instance, padding: number?, direction: Enum.FillDirection?, hAlign: Enum.HorizontalAlignment?, vAlign: Enum.VerticalAlignment?)
	return UIKit.New("UIListLayout", {
		Padding = UDim.new(0, padding or 8),
		FillDirection = direction or Enum.FillDirection.Vertical,
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Center,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

---------------------------------------------------------------------------
-- ScreenGui (მობილურზე ავტომატური მასშტაბი)
---------------------------------------------------------------------------
local screens = {}
function UIKit.GetScreen(name: string, displayOrder: number?)
	if screens[name] and screens[name].Parent then
		return screens[name]
	end
	local gui = UIKit.New("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		-- HUD-ები Roblox-ის ზედა ზოლის ქვემოთ იწყება (მენიუ/ჩატის ღილაკები პროფილს აღარ ფარავს)
		IgnoreGuiInset = not (name == "HUD" or name == "MatchHUD"),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = displayOrder or 1,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local scale = UIKit.New("UIScale", { Name = "AutoScale", Parent = gui })
	local function update()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		scale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.55, 1.25)
	end
	update()
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	end
	screens[name] = gui
	return gui
end

---------------------------------------------------------------------------
-- ტექსტი
---------------------------------------------------------------------------
function UIKit.Label(props)
	local l = UIKit.New("TextLabel", {
		Name = props.Name or "Label",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 0, 0, 30),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Font = props.Font or UITheme.Fonts.Title,
		Text = props.Text or "",
		TextColor3 = props.Color or UITheme.Colors.Text,
		TextScaled = props.TextSize == nil,
		TextSize = props.TextSize or 14,
		TextWrapped = true,
		TextXAlignment = props.XAlign or Enum.TextXAlignment.Center,
		TextYAlignment = props.YAlign or Enum.TextYAlignment.Center,
		RichText = props.Rich or false,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Parent = props.Parent,
	})
	if props.Stroke ~= false then
		UIKit.TextStroke(l, props.StrokeThickness or 2)
	end
	if props.Gradient then
		UIKit.Gradient(l, props.Gradient)
	end
	if props.MaxTextSize then
		UIKit.New("UITextSizeConstraint", { MaxTextSize = props.MaxTextSize, Parent = l })
	end
	return l
end

---------------------------------------------------------------------------
-- პანელი
---------------------------------------------------------------------------
function UIKit.Panel(props)
	local f = UIKit.New("Frame", {
		Name = props.Name or "Panel",
		Size = props.Size or UDim2.fromOffset(400, 300),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = props.Color or Color3.new(1, 1, 1),
		BackgroundTransparency = props.Transparency or 0,
		Visible = props.Visible ~= false,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Parent = props.Parent,
	})
	UIKit.Corner(f, props.Corner)
	if props.Gradient ~= false then
		UIKit.Gradient(f, props.Gradient or "Panel")
	end
	if props.Stroke ~= false then
		UIKit.Stroke(f, props.StrokeColor or UITheme.Colors.Stroke, props.StrokeThickness or 3)
	end
	return f
end

---------------------------------------------------------------------------
-- ღილაკი
---------------------------------------------------------------------------
function UIKit.Button(props)
	local b = UIKit.New("TextButton", {
		Name = props.Name or "Button",
		Size = props.Size or UDim2.fromOffset(200, 56),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		BackgroundColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false,
		Text = "",
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder or 0,
		Visible = props.Visible ~= false,
		Parent = props.Parent,
	})
	UIKit.Corner(b, props.Corner or UITheme.SmallCorner)
	local grad = UIKit.Gradient(b, props.Gradient or "Gold")
	local stroke = UIKit.Stroke(b, UITheme.Colors.Outline, props.StrokeThickness or 3)
	local scale = UIKit.New("UIScale", { Parent = b })

	-- ქვედა „3D“ ჩრდილი
	local shadow = UIKit.New("Frame", {
		Name = "Shadow",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromOffset(0, 5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		ZIndex = (props.ZIndex or 1) - 1,
		Parent = b,
	})
	UIKit.Corner(shadow, props.Corner or UITheme.SmallCorner)

	local label = UIKit.Label({
		Name = "Text",
		Text = props.Text or "Button",
		Size = UDim2.new(1, -16, 1, -10),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = props.Font or UITheme.Fonts.Title,
		Color = props.TextColor or UITheme.Colors.Text,
		ZIndex = (props.ZIndex or 1) + 1,
		StrokeThickness = 2,
		MaxTextSize = props.MaxTextSize or 30,
		Rich = props.Rich,
		Parent = b,
	})

	local enabled = true
	local function tweenScale(s)
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = s }):Play()
	end
	b.MouseEnter:Connect(function()
		if enabled then
			tweenScale(1.06)
			UIKit.PlaySound("UIHover")
		end
	end)
	b.MouseLeave:Connect(function()
		tweenScale(1)
	end)
	b.MouseButton1Down:Connect(function()
		if enabled then
			tweenScale(0.94)
		end
	end)
	b.MouseButton1Up:Connect(function()
		tweenScale(1.06)
	end)
	b.Activated:Connect(function()
		if not enabled then
			return
		end
		UIKit.PlaySound("UIClick")
		if props.OnClick then
			task.spawn(props.OnClick)
		end
	end)

	local api = {}
	api.Instance = b
	api.Label = label
	function api.SetText(_, text: string)
		label.Text = text
	end
	function api.SetGradient(_, key)
		local colors = if type(key) == "string" then UITheme.Gradients[key] else key
		grad.Color = ColorSequence.new(colors[1], colors[2])
	end
	function api.SetEnabled(_, on: boolean)
		enabled = on
		b.BackgroundTransparency = if on then 0 else 0.45
		label.TextTransparency = if on then 0 else 0.4
		stroke.Transparency = if on then 0 else 0.5
	end
	function api.SetSelected(_, on: boolean)
		stroke.Color = if on then Color3.new(1, 1, 1) else UITheme.Colors.Outline
		stroke.Thickness = if on then 4 else (props.StrokeThickness or 3)
	end
	return api
end

-- პატარა მრგვალი "X" ღილაკი
function UIKit.CloseButton(parent: Instance, onClick)
	local btn = UIKit.Button({
		Name = "Close",
		Text = "✖",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, 10, 0, -10),
		AnchorPoint = Vector2.new(1, 0),
		Gradient = "Danger",
		Corner = UDim.new(1, 0),
		ZIndex = 20,
		OnClick = onClick,
		Parent = parent,
	})
	return btn
end

---------------------------------------------------------------------------
-- გამოჩენა / დამალვა ანიმაციით
---------------------------------------------------------------------------
function UIKit.Show(frame: GuiObject, from: number?)
	local scale = frame:FindFirstChild("PopScale") or UIKit.New("UIScale", { Name = "PopScale", Parent = frame })
	frame.Visible = true
	scale.Scale = from or 0.7
	TweenService:Create(scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

function UIKit.Hide(frame: GuiObject)
	local scale = frame:FindFirstChild("PopScale") or UIKit.New("UIScale", { Name = "PopScale", Parent = frame })
	local tween = TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.75 })
	tween:Play()
	tween.Completed:Once(function()
		if scale.Scale <= 0.8 then
			frame.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- ავატარი
---------------------------------------------------------------------------
local thumbCache = {}
function UIKit.Headshot(userId: number): string
	if userId <= 0 then
		return ""
	end
	if thumbCache[userId] then
		return thumbCache[userId]
	end
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok then
		thumbCache[userId] = content
		return content
	end
	return ""
end

---------------------------------------------------------------------------
-- ⬜ ფანჯარა (მაღაზია, ინვენტარი, Quests...) — ერთდროულად მხოლოდ ერთი ღიაა
---------------------------------------------------------------------------
local openWindow = nil

function UIKit.Window(name: string, title: string, size: Vector2, gradient: string?)
	local screen = UIKit.GetScreen("Windows", 30)
	local frame = UIKit.Panel({
		Name = name,
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = UDim2.fromScale(0.5, 0.52),
		StrokeColor = UITheme.Colors.Gold,
		StrokeThickness = 4,
		Visible = false,
		Parent = screen,
	})
	UIKit.Label({
		Name = "Title",
		Text = title,
		Size = UDim2.new(1, -120, 0, 54),
		Position = UDim2.new(0.5, 0, 0, -28),
		AnchorPoint = Vector2.new(0.5, 0),
		Gradient = gradient or "Gold",
		StrokeThickness = 4,
		ZIndex = 5,
		Parent = frame,
	})
	local content = UIKit.New("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -30, 1, -50),
		Position = UDim2.fromOffset(15, 36),
		Parent = frame,
	})
	local win = { Frame = frame, Content = content }
	function win.Open()
		if openWindow and openWindow ~= win then
			openWindow.Close()
		end
		openWindow = win
		if not frame.Visible then
			UIKit.Show(frame)
		end
		if win.OnOpen then
			task.spawn(win.OnOpen)
		end
	end
	function win.Close()
		if openWindow == win then
			openWindow = nil
		end
		if frame.Visible then
			UIKit.Hide(frame)
		end
		if win.OnClose then
			task.spawn(win.OnClose)
		end
	end
	function win.Toggle()
		if frame.Visible then
			win.Close()
		else
			win.Open()
		end
	end
	function win.IsOpen(): boolean
		return frame.Visible
	end
	UIKit.CloseButton(frame, win.Close)
	return win
end

function UIKit.CloseAllWindows()
	if openWindow then
		openWindow.Close()
	end
end

-- ჩანართების რიგი: tabs = { { Id, Text } }, onSelect(id)
function UIKit.Tabs(parent: Instance, tabs, onSelect, width: number?)
	local row = UIKit.New("ScrollingFrame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Parent = parent,
	})
	UIKit.List(row, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local buttons = {}
	local api = {}
	function api.Select(id)
		for tid, b in buttons do
			b:SetSelected(tid == id)
			b:SetGradient(if tid == id then "Gold" else "Panel")
		end
		onSelect(id)
	end
	for i, t in tabs do
		buttons[t.Id] = UIKit.Button({
			Name = t.Id,
			Text = t.Text,
			Size = UDim2.fromOffset(width or 150, 44),
			Gradient = "Panel",
			LayoutOrder = i,
			MaxTextSize = 18,
			OnClick = function()
				api.Select(t.Id)
			end,
			Parent = row,
		})
	end
	api.Row = row
	return api
end

function UIKit.Scroll(parent: Instance, size: UDim2, position: UDim2?)
	return UIKit.New("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Size = size,
		Position = position or UDim2.new(),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = UITheme.Colors.Gold,
		Parent = parent,
	})
end

function UIKit.IsMobile(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function UIKit.Remote(name: string)
	return Shared:WaitForChild("Remotes"):WaitForChild(name)
end

return UIKit
