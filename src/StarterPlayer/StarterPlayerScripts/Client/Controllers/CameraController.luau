--[[
	CameraController — Chess VS Checkers!
	• ლობი: ჩვეულებრივი Roblox კამერა
	• მატჩი: ფიქსირებული, მშვიდი ხედი ზემოდან (შენი მხრიდან).
	  ავტომატურად ერგება ეკრანის ზომას — დაფა ყოველთვის მთლიანად ჩანს, HUD-ს არ ეფარება.
	  ბრუნვა / ზუმი / რყევა არ არის — მხოლოდ მაუსის კლიკით თამაში.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local CameraController = {}

local mode = "Lobby" -- "Lobby" | "Intro" | "Board"
local boardCF: CFrame = CFrame.new()
local sideSign = 1 -- Chess = +1 (ქვემოთ, +Z), Checkers = -1
local introToken = 0
local renderConn = nil

local PITCH = math.rad(56) -- დახრა: ფიგურების ფორმა კარგად ჩანს და ყველა უჯრა ადვილად დასაწკაპუნებელია
local HALF = 9.3 -- დაფის ნახევარი + ჩარჩო (სტადი)
local PIECE_TOP = 3.8 -- ყველაზე მაღალი ფიგურა
local TOP_UI = 104 -- ზედა პანელების სიმაღლე (პიქსელი)
local BOTTOM_UI = 80 -- ქვედა ღილაკის სიმაღლე (პიქსელი)

CameraController.ReducedMotion = false

local function camera(): Camera
	return workspace.CurrentCamera
end

-- 📐 ზუსტი მორგება: ვეძებთ უმცირეს მანძილს, რომლითაც დაფის ყველა კუთხე (ფიგურების სიმაღლითაც)
-- ეკრანის თავისუფალ ზონაში ჩანს (ზედა/ქვედა პანელებს არ ეფარება)
local cache = { Key = "", CF = CFrame.new() }

local function boardViewCFrame(): CFrame
	local cam = camera()
	local vp = cam.ViewportSize
	local w, h = math.max(vp.X, 1), math.max(vp.Y, 1)
	local key = string.format("%d|%d|%.2f|%d|%s", w, h, cam.FieldOfView, sideSign, tostring(boardCF))
	if cache.Key == key then
		return cache.CF
	end
	local tanV = math.tan(math.rad(cam.FieldOfView) / 2)
	local aspect = w / h
	local inset = game:GetService("GuiService"):GetGuiInset().Y -- Roblox-ის ზედა ზოლი
	local topLimit = 1 - 2 * math.min(TOP_UI + inset, h * 0.3) / h
	local bottomLimit = -1 + 2 * math.min(BOTTOM_UI, h * 0.2) / h
	local xLimit = 0.96

	local rot = boardCF * CFrame.Angles(0, if sideSign > 0 then 0 else math.pi, 0)
	local back = rot:VectorToWorldSpace(Vector3.new(0, math.sin(PITCH), math.cos(PITCH)))
	local points = {}
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			for _, y in { 0, PIECE_TOP } do
				table.insert(points, rot:PointToWorldSpace(Vector3.new(sx * HALF, y, sz * HALF)))
			end
		end
	end
	-- ფოკუსი: ზონის ცენტრი (ზედა და ქვედა პანელები სხვადასხვა სიმაღლისაა)
	local focusBase = boardCF.Position + Vector3.new(0, 0.8, 0)

	local function fits(d: number, focus: Vector3): (boolean, number, number)
		local cf = CFrame.lookAt(focus + back * d, focus)
		local minY, maxY = math.huge, -math.huge
		for _, p in points do
			local lp = cf:PointToObjectSpace(p)
			local z = -lp.Z
			if z <= 0.5 then
				return false, 0, 0
			end
			local nx = lp.X / (z * tanV * aspect)
			local ny = lp.Y / (z * tanV)
			if math.abs(nx) > xLimit then
				return false, 0, 0
			end
			minY = math.min(minY, ny)
			maxY = math.max(maxY, ny)
		end
		return minY >= bottomLimit and maxY <= topLimit, minY, maxY
	end

	local focus = focusBase
	local lo, hi = 6, 160
	for _ = 1, 2 do
		lo, hi = 6, 160
		for _ = 1, 24 do
			local mid = (lo + hi) / 2
			if fits(mid, focus) then
				hi = mid
			else
				lo = mid
			end
		end
		-- ვერტიკალური ცენტრირება: დაფის პროექცია ზონის შუაში
		local _, minY, maxY = fits(hi, focus)
		local wantMid = (topLimit + bottomLimit) / 2
		local haveMid = (minY + maxY) / 2
		local worldPerNdc = hi * tanV -- სიბრტყეზე ~ერთეული NDC
		focus = focus + rot.LookVector * ((wantMid - haveMid) * worldPerNdc * -1 / math.sin(PITCH))
	end
	local d = hi * 1.03
	local result = CFrame.lookAt(focus + back * d, focus)
	cache.Key = key
	cache.CF = result
	return result
end

-- 👤 საკუთარი პერსონაჟი მატჩის დროს უხილავია (დაფას არ ეფარება)
local function setCharacterHidden(hidden: boolean)
	local char = player.Character
	if not char then
		return
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

local function step()
	if mode ~= "Board" then
		return
	end
	camera().CFrame = boardViewCFrame()
	-- ⚡ პერსონაჟის დამალვა წამში ერთხელ (არა ყოველ კადრზე)
	local now = os.clock()
	if now - (CameraController._lastHide or 0) > 1 then
		CameraController._lastHide = now
		setCharacterHidden(true)
	end
end

local function ensureRender()
	if renderConn then
		return
	end
	renderConn = RunService.RenderStepped:Connect(step)
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function CameraController.Init() end

-- ძველი ღილაკებისთვის (ბრუნვა აღარ არის)
function CameraController.Rotate(_delta: number) end
function CameraController.ResetView() end

function CameraController.GetMode(): string
	return mode
end

function CameraController.SetBoard(cf: CFrame, side: string)
	boardCF = cf
	sideSign = if side == "Checkers" then -1 else 1
end

-- 🎬 მოკლე, რბილი შემოსვლა: ზემოდან ეშვება შენს ხედზე (1 წამი)
function CameraController.PlayIntro(cf: CFrame, side: string, duration: number)
	CameraController.SetBoard(cf, side)
	introToken += 1
	local token = introToken
	local cam = camera()
	mode = "Intro"
	cam.CameraType = Enum.CameraType.Scriptable
	local target = boardViewCFrame()
	local start = CFrame.lookAt(cf.Position + Vector3.new(0, 42, 0) + target.LookVector * -6, cf.Position)
	cam.CFrame = start
	local value = Instance.new("CFrameValue")
	value.Value = start
	local conn = value.Changed:Connect(function(v)
		if token == introToken then
			cam.CFrame = v
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(math.clamp(duration * 0.4, 0.6, 1.4), Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Value = target })
	tween:Play()
	task.spawn(function()
		tween.Completed:Wait()
		conn:Disconnect()
		value:Destroy()
		if token == introToken then
			CameraController.SetBoardView(cf, side)
		end
	end)
end

function CameraController.SetBoardView(cf: CFrame, side: string)
	introToken += 1
	CameraController.SetBoard(cf, side)
	mode = "Board"
	camera().CameraType = Enum.CameraType.Scriptable
	ensureRender()
end

function CameraController.Shake(_power: number?) end

function CameraController.Reset()
	introToken += 1
	mode = "Lobby"
	CameraController._lastHide = 0
	setCharacterHidden(false)
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	local cam = camera()
	cam.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

return CameraController
