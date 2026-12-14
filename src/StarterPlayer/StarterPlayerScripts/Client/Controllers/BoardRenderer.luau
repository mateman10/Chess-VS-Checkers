--[[
	BoardRenderer — Chess VS Checkers!
	3D დაფა და ფიგურები მატჩის დროს (ხატავს კლიენტი → გლუვი ანიმაციები, თითოეულს თავისი დაფის თემა).

	• Start(data) / Stop()                 — დაფის აგება / წაშლა მაგიდაზე
	• Enqueue(eventPayload) / EnqueueState — სერვერის მოვლენები რიგში: ჯერ ანიმაცია, მერე ზუსტი სინქრონიზაცია
	• SetLayer(name, markers)              — მონიშვნები (სვლები, BONK, ფარი, უნარის სამიზნეები...)
	• SquareAt(screenPosition)             — რომელ უჯრაზე დააჭირა მოთამაშემ
	სიგნალები: StateApplied(state), EventPlayed(event, payload)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PieceFactory = require(Shared.Visual.PieceFactory)
local BoardThemes = require(Shared.Visual.BoardThemes)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local Signal = require(Shared.Util.Signal)

local Controllers = script.Parent
local EffectsController = require(Controllers.EffectsController)
local SoundController = require(Controllers.SoundController)
local CameraController = require(Controllers.CameraController)

local BoardRenderer = {}
BoardRenderer.StateApplied = Signal.new()
BoardRenderer.EventPlayed = Signal.new()
BoardRenderer.Active = false
BoardRenderer.Speed = 1

local SIZE = BalanceConfig.BoardSize
local PIECE_Y = 0.14
local M = Enum.Material

local ctx = nil -- { MatchId, BoardCF, T, Theme, Skins, YourSide, TableModel }
local root: Folder? = nil
local tilesFolder, piecesFolder, markersFolder, specialsFolder, benchFolder, frameFolder
local tiles = {} -- [idx] = Part
local pieces = {} -- [id] = entry
local specials = {} -- [idx] = { Model, Type, Anim }
local goo = {} -- [idx] = Part
local layers = {} -- [layerName] = { markers }
local animated = {} -- { { Part, Base, Kind, Phase } }
local queue = {}
local pumping = false
local latestState = nil
local benchSignature = ""
local currentMin, currentMax = 1, SIZE
local decorHidden = {}
local renderConn = nil

local HEIGHTS = { King = 3.6, Queen = 3.1, Bishop = 3.2, Rook = 2.6, Knight = 2.4, Pawn = 2.05, Man = 0.45, Dame = 1.15 }

---------------------------------------------------------------------------
-- კოორდინატები
---------------------------------------------------------------------------
local function idxOf(x: number, y: number): number
	return (y - 1) * SIZE + x
end

local function xyOf(i: number): (number, number)
	return (i - 1) % SIZE + 1, (i - 1) // SIZE + 1
end

local function tileCF(x: number, y: number): CFrame
	local T = ctx.T
	return ctx.BoardCF * CFrame.new((x - 4.5) * T, 0, -(y - 4.5) * T)
end

local function pieceCF(x: number, y: number, side: string): CFrame
	local rot = if side == "Checkers" then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	return tileCF(x, y) * CFrame.new(0, PIECE_Y, 0) * rot
end

function BoardRenderer.TileCFrame(i: number): CFrame
	local x, y = xyOf(i)
	return tileCF(x, y)
end

function BoardRenderer.TilePosition(i: number): Vector3
	return BoardRenderer.TileCFrame(i).Position
end

---------------------------------------------------------------------------
-- ანიმაციის დამხმარეები
---------------------------------------------------------------------------
local function animate(duration: number, fn)
	duration = duration / BoardRenderer.Speed
	local t0 = os.clock()
	while true do
		local a = math.min(1, (os.clock() - t0) / duration)
		fn(a)
		if a >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
end

local function easeInOut(a: number): number
	if a < 0.5 then
		return 4 * a * a * a
	end
	return 1 - (-2 * a + 2) ^ 3 / 2
end

local function easeOut(a: number): number
	return 1 - (1 - a) ^ 3
end

local function moveModel(model: Model, fromCF: CFrame, toCF: CFrame, duration: number, arc: number, spins: number?)
	animate(duration, function(a)
		if not model.Parent then
			return
		end
		local e = easeInOut(a)
		local cf = fromCF:Lerp(toCF, e)
		local h = arc * 4 * e * (1 - e)
		local rot = if spins then CFrame.Angles(0, spins * math.pi * 2 * e, 0) else CFrame.identity
		model:PivotTo((cf + Vector3.new(0, h, 0)) * rot)
	end)
	if model.Parent then
		model:PivotTo(toCF)
	end
end

local function pop(model: Model, from: number, duration: number?)
	local base = model:GetScale()
	animate(duration or 0.25, function(a)
		if model.Parent then
			local s = from + (1 - from) * easeOut(a)
			model:ScaleTo(math.max(0.05, base * s))
		end
	end)
end

local function parallel(fns)
	local remaining = #fns
	local thread = coroutine.running()
	local waiting = false
	for _, fn in fns do
		task.spawn(function()
			pcall(fn)
			remaining -= 1
			if remaining == 0 and waiting then
				task.spawn(thread)
			end
		end)
	end
	if remaining > 0 then
		waiting = true
		coroutine.yield()
	end
end

-- 🎬 „მაგიდის“ ანიმაციები: აწევა → სრიალი → დადება (მშვიდი, ნამდვილი დაფის შეგრძნება)
local lastFromPos: Vector3? = nil

local function liftGlide(model: Model, fromCF: CFrame, toCF: CFrame, duration: number, lift: number)
	animate(duration, function(a)
		if not model.Parent then
			return
		end
		local cf = fromCF:Lerp(toCF, easeInOut(a))
		local h = lift * math.clamp(math.min(a / 0.22, (1 - a) / 0.22), 0, 1)
		model:PivotTo(cf + Vector3.new(0, h, 0))
	end)
	if model.Parent then
		model:PivotTo(toCF)
	end
end

local function settle(model: Model, cf: CFrame)
	animate(0.1, function(a)
		if model.Parent then
			model:PivotTo(cf - Vector3.new(0, math.sin(a * math.pi) * 0.06, 0))
		end
	end)
	if model.Parent then
		model:PivotTo(cf)
	end
end

-- აყვანილი ფიგურა გვერდზე ეცემა (ფუძის კიდის გარშემო)
local function topple(model: Model, dir: Vector3, duration: number)
	local base = model:GetPivot()
	local axis = Vector3.new(0, 1, 0):Cross(dir)
	if axis.Magnitude < 0.01 then
		axis = Vector3.new(1, 0, 0)
	end
	local pivot = base.Position + dir * 0.75
	animate(duration, function(a)
		if model.Parent then
			local rot = CFrame.fromAxisAngle(axis.Unit, (a * a) * math.rad(86))
			model:PivotTo(CFrame.new(pivot) * rot * CFrame.new(-pivot) * base)
		end
	end)
end

local function fadeOut(model: Model, duration: number)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(list, { d, d.Transparency })
		end
	end
	animate(duration, function(a)
		for _, item in list do
			item[1].Transparency = item[2] + (1 - item[2]) * a
		end
	end)
end

---------------------------------------------------------------------------
-- 🏰 დამხმარეები: Part-ები
---------------------------------------------------------------------------
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function surfaceIcon(p: BasePart, text: string, transparency: number?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.CanvasSize = Vector2.new(100, 100)
	gui.LightInfluence = 0
	gui.Parent = p
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Text = text
	l.TextScaled = true
	l.TextTransparency = transparency or 0
	l.Font = Enum.Font.GothamBlack
	l.Parent = gui
	return gui
end

---------------------------------------------------------------------------
-- დაფა
---------------------------------------------------------------------------
local function findTableModel(tableId: string)
	for _, d in workspace:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("TableId") == tableId then
			return d
		end
	end
	return nil
end

local hiddenGuis = {}
local signConn = nil
local function hideIfNear(d: Instance)
	if not ctx then
		return
	end
	if (d:IsA("BillboardGui") and d.Name ~= "Reaction") or d:IsA("ProximityPrompt") then -- ბოტის რეაქცია (😮) რჩება
		local adornee = if d:IsA("BillboardGui") then d.Adornee else nil
		local holder = if adornee and adornee:IsA("BasePart") then adornee else d:FindFirstAncestorWhichIsA("BasePart")
		-- მოთამაშეების სახელების წარწერებიც (თავზე) იმალება — დაფას აღარ ფარავს
		if holder and (holder.Position - ctx.BoardCF.Position).Magnitude < 60 and d.Enabled then
			hiddenGuis[d] = true
			d.Enabled = false
		end
	end
end

local function setSignsHidden(hidden: boolean)
	if hidden and ctx then
		-- ⚡ ერთხელ ვამოწმებთ ყველაფერს, შემდეგ მხოლოდ ახლად გაჩენილს (ადრე ყოველ 0.5 წამში — FPS-ს აგდებდა)
		for _, d in workspace:GetDescendants() do
			hideIfNear(d)
		end
		if not signConn then
			signConn = workspace.DescendantAdded:Connect(function(d)
				task.defer(hideIfNear, d)
			end)
		end
	else
		if signConn then
			signConn:Disconnect()
			signConn = nil
		end
		for d in hiddenGuis do
			if d.Parent then
				d.Enabled = true
			end
		end
		table.clear(hiddenGuis)
	end
end

local function setDecorHidden(hidden: boolean)
	setSignsHidden(hidden)
	if hidden and ctx and ctx.TableModel then
		local decor = ctx.TableModel:FindFirstChild("DecorBoard")
		if decor then
			for _, p in decor:GetChildren() do
				if p:IsA("BasePart") then
					decorHidden[p] = p.Transparency
					p.Transparency = 1
				end
			end
		end
	else
		for p, t in decorHidden do
			if p.Parent then
				p.Transparency = t
			end
		end
		table.clear(decorHidden)
	end
end

local function buildBoard()
	local T = ctx.T
	local theme = ctx.Theme
	local half = SIZE * T / 2
	
	-- 🟫 დაფის „სხეული“ (უჯრებს შორის მუქი ხაზები ამ ფენიდან ჩანს)
	part(frameFolder, "Base", Vector3.new(SIZE * T + 0.2, 0.36, SIZE * T + 0.2), ctx.BoardCF * CFrame.new(0, -0.1, 0), theme.Grout or theme.Frame, M.SmoothPlastic)

	-- უჯრები (ოდნავ ამოწეული, პრიალა)
	local gap = 0.03
	for y = 1, SIZE do
		for x = 1, SIZE do
			local dark = (x + y) % 2 == 0
			local t = part(tilesFolder, "Tile", Vector3.new(T - gap, 0.22, T - gap), tileCF(x, y) * CFrame.new(0, 0.03, 0),
				if dark then theme.Dark else theme.Light, if dark then theme.DarkMat else theme.LightMat)
			t.Reflectance = 0.02
			t.CanQuery = true
			t:SetAttribute("Idx", idxOf(x, y))
			tiles[idxOf(x, y)] = t
		end
	end

	-- 🖼️ ამოწეული ჩარჩო + ოქროს ზოლი + კუთხეები
	local w = 1.0
	for _, def in {
		{ Vector3.new(SIZE * T + w * 2, 0.5, w), CFrame.new(0, 0.05, half + w / 2) },
		{ Vector3.new(SIZE * T + w * 2, 0.5, w), CFrame.new(0, 0.05, -half - w / 2) },
		{ Vector3.new(w, 0.5, SIZE * T), CFrame.new(half + w / 2, 0.05, 0) },
		{ Vector3.new(w, 0.5, SIZE * T), CFrame.new(-half - w / 2, 0.05, 0) },
	} do
		part(frameFolder, "Frame", def[1], ctx.BoardCF * def[2], theme.Frame, theme.FrameMat)
	end


	-- 💡 რბილი, თანაბარი სინათლე დაფაზე (ჩრდილების და ბრწყინვის გარეშე)
	local lamp = part(frameFolder, "BoardLight", Vector3.new(0.2, 0.2, 0.2), ctx.BoardCF * CFrame.new(0, 10, 0), Color3.new(1, 1, 1), M.SmoothPlastic)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Range = 20
	glow.Brightness = 0.9
	glow.Color = Color3.fromRGB(255, 242, 224)
	glow.Shadows = false
	glow.Parent = lamp

	-- კოორდინატები (ჩარჩოზე)
	local letters = "ABCDEFGH"
	for i = 1, SIZE do
		for _, spec in {
			{ string.sub(letters, i, i), CFrame.new((i - 4.5) * T, 0.32, half + w / 2) },
			{ tostring(i), CFrame.new(-half - w / 2, 0.32, -(i - 4.5) * T) },
		} do
			local p = part(frameFolder, "Coord", Vector3.new(0.6, 0.02, 0.6), ctx.BoardCF * spec[2], theme.Frame, M.SmoothPlastic)
			p.Transparency = 1
			local gui = surfaceIcon(p, spec[1])
			local label = gui:FindFirstChildOfClass("TextLabel")
			label.TextColor3 = theme.Coord or Color3.fromRGB(236, 236, 236)
			label.Font = Enum.Font.GothamBlack
		end
	end
end

---------------------------------------------------------------------------
-- ✨ მაგიური უჯრები
---------------------------------------------------------------------------
local TILE_STYLE = {
	Crown = { Color = Color3.fromRGB(150, 150, 150), Icon = "♛", Transparency = 0.5 },
	Crystal = { Color = Color3.fromRGB(200, 200, 200), Icon = "", Transparency = 0.55 },
	Portal = { Color = Color3.fromRGB(110, 110, 110), Icon = "◎", Transparency = 0.35 },
	Ice = { Color = Color3.fromRGB(215, 215, 215), Icon = "❄", Transparency = 0.35 },
	Mystery = { Color = Color3.fromRGB(130, 130, 130), Icon = "?", Transparency = 0.5 },
}

local function removeSpecial(i: number)
	local s = specials[i]
	if s then
		s.Model:Destroy()
		specials[i] = nil
	end
	for k = #animated, 1, -1 do
		if animated[k].Idx == i then
			table.remove(animated, k)
		end
	end
end

local function createSpecial(i: number, tileType: string, active: boolean)
	removeSpecial(i)
	local T = ctx.T
	local style = TILE_STYLE[tileType]
	if not style then
		return
	end
	local m = Instance.new("Model")
	m.Name = tileType
	local cf = BoardRenderer.TileCFrame(i)
	local inset
	if tileType == "Crown" then
		-- 👑 ცენტრი: მხოლოდ ოქროს ჩარჩო + მკრთალი გვირგვინი (უჯრის ფერი ჩანს)
		local L, bw = T * 0.86, 0.09
		for _, o in {
			{ Vector3.new(L, 0.03, bw), CFrame.new(0, 0, L / 2 - bw / 2) },
			{ Vector3.new(L, 0.03, bw), CFrame.new(0, 0, -L / 2 + bw / 2) },
			{ Vector3.new(bw, 0.03, L), CFrame.new(L / 2 - bw / 2, 0, 0) },
			{ Vector3.new(bw, 0.03, L), CFrame.new(-L / 2 + bw / 2, 0, 0) },
		} do
			part(m, "Edge", o[1], cf * CFrame.new(0, 0.155, 0) * o[2], style.Color, M.SmoothPlastic).Transparency = 0.25
		end
		inset = part(m, "Inset", Vector3.new(T * 0.7, 0.02, T * 0.7), cf * CFrame.new(0, 0.15, 0), style.Color, M.SmoothPlastic)
		inset.Transparency = 1
		surfaceIcon(inset, "👑", 0.55)
	else
		inset = part(m, "Inset", Vector3.new(T * 0.9, 0.04, T * 0.9), cf * CFrame.new(0, 0.15, 0), style.Color, M.SmoothPlastic)
		inset.Transparency = style.Transparency
		if style.Icon ~= "" then
			surfaceIcon(inset, style.Icon, 0.15)
		end
	end
	if tileType == "Crystal" then
		local c = part(m, "Gem", Vector3.new(0.7, 0.7, 0.7), cf * CFrame.new(0, 1.1, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), style.Color, M.SmoothPlastic)
		local l = Instance.new("PointLight")
		l.Color = style.Color
		l.Range = 8
		l.Brightness = 1.5
		l.Parent = c
		table.insert(animated, { Idx = i, Part = c, Base = cf * CFrame.new(0, 1.1, 0), Kind = "Spin", Phase = math.random() * 6 })
	elseif tileType == "Mystery" then
		local box = part(m, "Box", Vector3.new(0.9, 0.9, 0.9), cf * CFrame.new(0, 1.1, 0), style.Color, M.SmoothPlastic)
		for _, face in Enum.NormalId:GetEnumItems() do
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.CanvasSize = Vector2.new(60, 60)
			gui.Parent = box
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, 1)
			l.Text = "?"
			l.TextScaled = true
			l.Font = Enum.Font.GothamBlack
			l.TextColor3 = Color3.new(1, 1, 1)
			l.Parent = gui
		end
		table.insert(animated, { Idx = i, Part = box, Base = cf * CFrame.new(0, 1.1, 0), Kind = "Spin", Phase = math.random() * 6 })
	elseif tileType == "Portal" then
		local ring = part(m, "Ring", Vector3.new(0.12, T * 0.8, T * 0.8), cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), style.Color, M.SmoothPlastic, Enum.PartType.Cylinder)
		ring.Transparency = 0.2
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(style.Color)
		e.LightEmission = 1
		e.Rate = 8
		e.Lifetime = NumberRange.new(0.6, 1)
		e.Speed = NumberRange.new(1, 2)
		e.Size = NumberSequence.new(0.35, 0)
		e.EmissionDirection = Enum.NormalId.Right
		e.Parent = ring
	end
	m.Parent = specialsFolder
	specials[i] = { Model = m, Type = tileType, Active = active }
	BoardRenderer.SetSpecialActive(i, active)
end

function BoardRenderer.SetSpecialActive(i: number, active: boolean)
	local s = specials[i]
	if not s then
		return
	end
	s.Active = active
	for _, p in s.Model:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Gem" or p.Name == "Box") then
			p.Transparency = if active then 0 else 0.85
			local l = p:FindFirstChildOfClass("PointLight")
			if l then
				l.Enabled = active
			end
		end
	end
end

local function setGoo(i: number, on: boolean)
	if on and not goo[i] then
		local cf = BoardRenderer.TileCFrame(i)
		local g = part(specialsFolder, "Goo", Vector3.new(ctx.T * 0.85, 0.35, ctx.T * 0.85), cf * CFrame.new(0, 0.2, 0), Color3.fromRGB(205, 205, 205), M.Glass)
		g.Transparency = 0.25
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = g
		goo[i] = g
	elseif not on and goo[i] then
		goo[i]:Destroy()
		goo[i] = nil
	end
end

---------------------------------------------------------------------------
-- 🎯 მონიშვნები
---------------------------------------------------------------------------
local MARKER = {
	Move = { Color = Color3.fromRGB(30, 34, 36), Style = "Dot", Transparency = 0.45 },
	Capture = { Color = Color3.fromRGB(150, 36, 48), Style = "Outline" },
	Shield = { Color = Color3.fromRGB(235, 228, 210), Style = "Outline" },
	Ability = { Color = Color3.fromRGB(40, 92, 98), Style = "Outline" },
	From = { Color = Color3.fromRGB(40, 92, 98), Style = "Outline" },
	Select = { Color = Color3.fromRGB(64, 132, 128), Style = "Fill", Transparency = 0.35 },
	Hover = { Color = Color3.fromRGB(255, 255, 255), Style = "Fill", Transparency = 0.8 },
	LastMove = { Color = Color3.fromRGB(96, 150, 140), Style = "Fill", Transparency = 0.55 },
	Danger = { Color = Color3.fromRGB(165, 40, 45), Style = "Fill", Transparency = 0.45 },
	Warning = { Color = Color3.fromRGB(150, 60, 50), Style = "Fill", Transparency = 0.6 },
}

local function makeMarker(kind: string, i: number)
	local def = MARKER[kind] or MARKER.Move
	local T = ctx.T
	local cf = BoardRenderer.TileCFrame(i) * CFrame.new(0, 0.17, 0)
	local m = Instance.new("Model")
	m.Name = "Marker_" .. kind
	if def.Style == "Dot" then
		local dot = part(m, "Dot", Vector3.new(0.06, T * 0.32, T * 0.32), cf * CFrame.Angles(0, 0, math.rad(90)), def.Color, M.SmoothPlastic, Enum.PartType.Cylinder)
		dot.Transparency = def.Transparency or 0
	elseif def.Style == "Fill" then
		local p = part(m, "Fill", Vector3.new(T * 0.96, 0.03, T * 0.96), cf, def.Color, M.SmoothPlastic)
		p.Transparency = def.Transparency or 0.5
	else
		local b = 0.14
		local L = T * 0.94
		for _, o in {
			{ Vector3.new(L, 0.1, b), CFrame.new(0, 0, L / 2 - b / 2) },
			{ Vector3.new(L, 0.1, b), CFrame.new(0, 0, -L / 2 + b / 2) },
			{ Vector3.new(b, 0.1, L), CFrame.new(L / 2 - b / 2, 0, 0) },
			{ Vector3.new(b, 0.1, L), CFrame.new(-L / 2 + b / 2, 0, 0) },
		} do
			part(m, "Edge", o[1], cf * o[2], def.Color, M.SmoothPlastic)
		end
		local fill = part(m, "Fill", Vector3.new(L, 0.02, L), cf, def.Color, M.SmoothPlastic)
		fill.Transparency = 0.75
	end
	m.Parent = markersFolder
	return m
end

-- markers = { { Idx = n, Kind = "Move" }, ... }
function BoardRenderer.SetLayer(name: string, markers)
	local old = layers[name]
	if old then
		for _, m in old do
			m:Destroy()
		end
	end
	layers[name] = {}
	if not ctx or not markers then
		return
	end
	for _, mk in markers do
		local x, y = xyOf(mk.Idx)
		if x >= currentMin and x <= currentMax and y >= currentMin and y <= currentMax then
			table.insert(layers[name], makeMarker(mk.Kind, mk.Idx))
		end
	end
end

local function clearLayers()
	for name in layers do
		BoardRenderer.SetLayer(name, nil)
	end
end

---------------------------------------------------------------------------
-- ♟️ ფიგურები
---------------------------------------------------------------------------
local function skinFor(side: string): string
	return ctx.Skins and ctx.Skins[side] or "Classic"
end

local function heightOf(kind: string, stack: number): number
	if kind == "Man" then
		return 0.45 * stack
	elseif kind == "Dame" then
		return 0.45 * stack + 0.7
	end
	return HEIGHTS[kind] or 2
end

local function setShield(entry, on: boolean)
	if on and not entry.Bubble then
		local h = heightOf(entry.Kind, entry.Stack)
		local root = entry.Model.PrimaryPart
		local b = Instance.new("Part")
		b.Name = "ShieldBubble"
		b.Size = Vector3.new(2.1, h + 0.7, 2.1)
		b.CFrame = root.CFrame * CFrame.new(0, (h + 0.7) / 2 - 0.1, 0)
		b.Color = Color3.fromRGB(179, 179, 179)
		b.Material = M.ForceField
		b.Anchored = false
		b.CanCollide = false
		b.CanQuery = false
		b.CanTouch = false
		b.Massless = true
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = b
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = b
		w.Parent = b
		b.Parent = entry.Model
		entry.Bubble = b
	elseif not on and entry.Bubble then
		entry.Bubble:Destroy()
		entry.Bubble = nil
	end
end

local function setFrozen(entry, on: boolean)
	if on and not entry.Ice then
		local h = heightOf(entry.Kind, entry.Stack)
		local root = entry.Model.PrimaryPart
		local c = Instance.new("Part")
		c.Name = "IceCube"
		c.Size = Vector3.new(1.95, h + 0.35, 1.95)
		c.CFrame = root.CFrame * CFrame.new(0, (h + 0.35) / 2, 0)
		c.Color = Color3.fromRGB(227, 227, 227)
		c.Material = M.Glass
		c.Transparency = 0.45
		c.Anchored = false
		c.CanCollide = false
		c.CanQuery = false
		c.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = c
		w.Parent = c
		c.Parent = entry.Model
		entry.Ice = c
	elseif not on and entry.Ice then
		entry.Ice:Destroy()
		entry.Ice = nil
	end
end

local function createPiece(p)
	local model = PieceFactory.Build(p.Kind, skinFor(p.Side), { Stack = p.Stack })
	model:SetAttribute("PieceId", p.Id)
	model:PivotTo(pieceCF(p.X, p.Y, p.Side))
	model.Parent = piecesFolder
	local entry = { Model = model, Kind = p.Kind, Stack = p.Stack, Side = p.Side, X = p.X, Y = p.Y, HP = p.HP }
	pieces[p.Id] = entry
	return entry
end

local function rebuildPiece(id: number, kind: string?, stack: number?)
	local entry = pieces[id]
	if not entry then
		return nil
	end
	local cf = entry.Model:GetPivot()
	local hadShield = entry.Bubble ~= nil
	local hadIce = entry.Ice ~= nil
	entry.Model:Destroy()
	local p = { Id = id, Kind = kind or entry.Kind, Stack = stack or entry.Stack, Side = entry.Side, X = entry.X, Y = entry.Y, HP = entry.HP }
	local fresh = createPiece(p)
	fresh.Model:PivotTo(cf)
	setShield(fresh, hadShield and fresh.Stack == 1)
	setFrozen(fresh, hadIce)
	return fresh
end

local function destroyPiece(id: number)
	local entry = pieces[id]
	if entry then
		entry.Model:Destroy()
		pieces[id] = nil
	end
end

---------------------------------------------------------------------------
-- 💺 სკამი (Bench) — BONK-ებული ფიგურები დაფის გვერდით
---------------------------------------------------------------------------
local function benchCF(side: string, index: number): CFrame
	local T = ctx.T
	local col = (index - 1) // 8
	local row = (index - 1) % 8
	local x = (SIZE / 2 * T + 2.2 + col * 1.5) * (if side == "Chess" then -1 else 1)
	local z = (row - 3.5) * T * 0.9
	return ctx.BoardCF * CFrame.new(x, -0.2, z) * (if side == "Checkers" then CFrame.Angles(0, math.pi, 0) else CFrame.identity)
end

local function syncBench(bench)
	local sig = table.concat(bench.Chess, ",") .. "|" .. table.concat(bench.Checkers, ",")
	if sig == benchSignature then
		return
	end
	benchSignature = sig
	benchFolder:ClearAllChildren()
	for _, side in { "Chess", "Checkers" } do
		for i, kind in bench[side] do
			if i > 16 then
				break
			end
			local m = PieceFactory.Build(kind, skinFor(side), nil)
			m:ScaleTo(0.5)
			m:PivotTo(benchCF(side, i))
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.CanQuery = false
				end
			end
			m.Parent = benchFolder
		end
	end
end

---------------------------------------------------------------------------
-- 💥 Collapse
---------------------------------------------------------------------------
local function applyBounds(minV: number, maxV: number, animated_: boolean)
	if minV == currentMin and maxV == currentMax then
		return
	end
	currentMin, currentMax = minV, maxV
	local falling = {}
	for i, t in tiles do
		local x, y = xyOf(i)
		if x < minV or x > maxV or y < minV or y > maxV then
			tiles[i] = nil
			removeSpecial(i)
			setGoo(i, false)
			table.insert(falling, t)
		end
	end
	for _, p in frameFolder:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "Base" and p.Name ~= "BoardLight" then
			if animated_ then
				TweenService:Create(p, TweenInfo.new(0.6), { Transparency = 1 }):Play()
			else
				p.Transparency = 1
			end
		end
	end
	if animated_ then
		for _, t in falling do
			t.Color = Color3.fromRGB(70, 70, 70)
			local delayT = math.random() * 0.35
			task.delay(delayT, function()
				TweenService:Create(t, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					CFrame = t.CFrame * CFrame.new(0, -18, 0) * CFrame.Angles(math.rad(math.random(-60, 60)), 0, math.rad(math.random(-60, 60))),
					Transparency = 1,
				}):Play()
				task.wait(1)
				t:Destroy()
			end)
		end
	else
		for _, t in falling do
			t:Destroy()
		end
	end
	-- ახალი მანათობელი კიდე
	local T = ctx.T
	local n = maxV - minV + 1
	local cx = ((minV + maxV) / 2 - 4.5) * T
	local half = n * T / 2
	local glow = Color3.fromRGB(60, 60, 60)
	for _, def in {
		{ Vector3.new(n * T + 0.4, 0.2, 0.2), CFrame.new(cx, 0.1, -cx + half) },
		{ Vector3.new(n * T + 0.4, 0.2, 0.2), CFrame.new(cx, 0.1, -cx - half) },
		{ Vector3.new(0.2, 0.2, n * T + 0.4), CFrame.new(cx + half, 0.1, -cx) },
		{ Vector3.new(0.2, 0.2, n * T + 0.4), CFrame.new(cx - half, 0.1, -cx) },
	} do
		part(frameFolder, "CollapseEdge", def[1], ctx.BoardCF * def[2], glow, M.SmoothPlastic)
	end
end

---------------------------------------------------------------------------
-- 🔄 ზუსტი სინქრონიზაცია სერვერის მდგომარეობასთან
---------------------------------------------------------------------------
local function sync(state)
	latestState = state
	applyBounds(state.Min, state.Max, false)

	local seen = {}
	for _, p in state.Pieces do
		seen[p.Id] = true
		local entry = pieces[p.Id]
		if entry and (entry.Kind ~= p.Kind or entry.Stack ~= p.Stack or entry.Side ~= p.Side) then
			destroyPiece(p.Id)
			entry = nil
		end
		if not entry then
			entry = createPiece(p)
		end
		if entry.X ~= p.X or entry.Y ~= p.Y then
			entry.X, entry.Y = p.X, p.Y
			entry.Model:PivotTo(pieceCF(p.X, p.Y, p.Side))
		end
		entry.HP = p.HP
		setShield(entry, p.HP > 1 and p.Stack == 1)
		setFrozen(entry, p.Frozen == true)
	end
	for id in pieces do
		if not seen[id] then
			destroyPiece(id)
		end
	end

	local tileSeen = {}
	for _, t in state.Tiles do
		local i = idxOf(t.X, t.Y)
		tileSeen[i] = true
		local s = specials[i]
		if not s or s.Type ~= t.Type then
			createSpecial(i, t.Type, t.Active)
		elseif s.Active ~= t.Active then
			BoardRenderer.SetSpecialActive(i, t.Active)
		end
	end
	for i, s in specials do
		if not tileSeen[i] and s.Type ~= "Crown" then
			removeSpecial(i)
		end
	end
	local gooSeen = {}
	for _, g in state.Goo do
		local i = idxOf(g.X, g.Y)
		gooSeen[i] = true
		setGoo(i, true)
	end
	for i in goo do
		if not gooSeen[i] then
			setGoo(i, false)
		end
	end
	syncBench(state.Bench)
end

---------------------------------------------------------------------------
-- 🎬 მოვლენების ანიმაციები
---------------------------------------------------------------------------
local Play = {}

local function entryPos(entry): Vector3
	return entry.Model:GetPivot().Position
end

function Play.Move(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	lastFromPos = from.Position
	if entry.Kind == "Knight" then
		moveModel(entry.Model, from, to, 0.4, 1.5)
	else
		local dist = (to.Position - from.Position).Magnitude
		liftGlide(entry.Model, from, to, math.clamp(0.2 + dist * 0.022, 0.24, 0.48), if entry.Side == "Checkers" then 0.3 else 0.55)
	end
	settle(entry.Model, to)
	SoundController.Play(if entry.Side == "Checkers" then "Land" else "Move", to.Position)
end

function Play.Jump(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	lastFromPos = from.Position
	moveModel(entry.Model, from, to, 0.34, 1.2)
	settle(entry.Model, to)
	SoundController.Play("Land", to.Position)
end

-- 💥 BONK ეფექტი თავდამსხმელის არჩეული სტილით
local function bonkFx(pos: Vector3, attackerSide: string)
	local style = ctx.Bonk and ctx.Bonk[attackerSide] or "Stars"
	if style == "Stars" then
		return -- 🎯 სტანდარტული: სუფთა დაცემა, ეფექტების გარეშე
	end
	local p = pos + Vector3.new(0, 1, 0)
	if style == "Confetti" then -- 💥 Sparks
		EffectsController.Shards(p)
		EffectsController.FloatText(pos, "BONK!", "Pink", 6)
	elseif style == "Bubbles" then -- 💨 Smoke
		EffectsController.Burst(p, "Poof", 1.4)
		EffectsController.FloatText(pos, "BONK!", "Cyan", 6)
	elseif style == "Rainbow" then -- 💫 Shockwave
		EffectsController.Burst(p, "Swirl", 1.5)
		EffectsController.FloatText(pos, "BONK!", "Purple", 6)
	elseif style == "Fireworks" then
		EffectsController.Burst(p + Vector3.new(0, 2, 0), "Stars", 1.6)
		EffectsController.Burst(p + Vector3.new(0, 2, 0), "Swirl", 1.4)
		EffectsController.FloatText(pos, "KABOOM!", "Red", 6.5)
	elseif style == "GoldenBonk" then
		EffectsController.Burst(p, "Stars", 1.5)
		EffectsController.Beam(pos, Color3.fromRGB(205, 205, 205), 8)
		EffectsController.FloatText(pos, "GOLDEN BONK!", "Gold", 7)
	else
		EffectsController.Burst(p, "Stars")
		EffectsController.FloatText(pos, "BONK!", "Gold", 6)
	end
end

function Play.Bonk(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	bonkFx(pos, if e.Side == "Chess" then "Checkers" else "Chess")
	SoundController.Play("Bonk", pos)
	CameraController.Shake(0.12)
	if e.Layer then
		rebuildPiece(e.PieceId, nil, 1)
		return
	end
	pieces[e.PieceId] = nil
	local flat = if lastFromPos then (pos - lastFromPos) * Vector3.new(1, 0, 1) else Vector3.zero
	if flat.Magnitude < 0.05 then
		flat = (pos - ctx.BoardCF.Position) * Vector3.new(1, 0, 1)
	end
	if flat.Magnitude < 0.05 then
		flat = Vector3.new(0, 0, 1)
	end
	local model = entry.Model
	task.spawn(function()
		topple(model, flat.Unit, 0.26)
		fadeOut(model, 0.28)
		model:Destroy()
	end)
	task.wait(0.18)
end

function Play.ShieldCrack(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	EffectsController.Shards(pos)
	EffectsController.FloatText(pos, "CRACK!", "Cyan", 5.5)
	SoundController.Play("Crack", pos)
	entry.HP = e.HP
	setShield(entry, false)
	task.wait(0.15)
end

function Play.Shield(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	entry.HP = e.HP
	setShield(entry, entry.Stack == 1)
	local pos = entryPos(entry)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Sparkle")
	EffectsController.FloatText(pos, "SHIELD!", "Blue", 5)
	if entry.Bubble then
		local size = entry.Bubble.Size
		entry.Bubble.Size = size * 0.3
		TweenService:Create(entry.Bubble, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = size }):Play()
	end
	task.wait(0.25)
end

function Play.Squeeze(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	EffectsController.FloatText(pos, "SURROUNDED", "Red", 4.2, 0.9)
	SoundController.Play("Squish", pos)
	pop(entry.Model, 0.85, 0.2)
end

function Play.SwarmStrike(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else BoardRenderer.TilePosition(idxOf(e.X, e.Y))
	EffectsController.FloatText(pos, "SWARM STRIKE!", "Red", 7)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Bees", 1.2)
	SoundController.Play("Boing", pos)
	CameraController.Shake(0.8)
	task.wait(0.2)
end

function Play.Bounce(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local home = entry.Model:GetPivot()
	local tx, ty = xyOf(e.Target)
	local target = pieceCF(tx, ty, entry.Side)
	local mid = home:Lerp(target, 0.65)
	moveModel(entry.Model, home, mid, 0.22, 0.8)
	EffectsController.FloatText(mid.Position, "BLOCKED!", "Blue", 5.5)
	SoundController.Play("Boing", mid.Position)
	moveModel(entry.Model, mid, home, 0.25, 1.2)
end

-- 🚀 გარღვევა: ქვა დაფის კიდიდან გადის და ქრება
function Play.Breakthrough(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	pieces[e.PieceId] = nil
	local model = entry.Model
	local from = model:GetPivot()
	-- გასვლის მიმართულება: ჭადრაკის მხარე (−Y დაფაზე = +Z ლოკალურად)
	local out = ctx.BoardCF:VectorToWorldSpace(Vector3.new(0, 0, 1)) * (ctx.T * 1.6)
	SoundController.Jingle("Crown")
	task.spawn(function()
		liftGlide(model, from, from + out, 0.45, 1.2)
		fadeOut(model, 0.3)
		model:Destroy()
	end)
	task.wait(0.35)
end

function Play.Combo(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else ctx.BoardCF.Position
	EffectsController.FloatText(pos + Vector3.new(0, 1, 0), "×" .. e.Count, "Gold", 4.5, 0.9)
	SoundController.Jingle("Combo")
end

function Play.Crown(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	SoundController.Jingle("Crown")
	local fresh = rebuildPiece(e.PieceId, "Dame", entry.Stack)
	if fresh then
		local cf = fresh.Model:GetPivot()
		moveModel(fresh.Model, cf + Vector3.new(0, 1.4, 0), cf, 0.3, 0)
		settle(fresh.Model, cf)
	end
	EffectsController.FloatText(pos, "KING", "Gold", 4.2, 0.9)
end

function Play.Promote(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local pos = entryPos(entry)
	SoundController.Jingle("Crown")
	local fresh = rebuildPiece(e.PieceId, e.Kind, 1)
	if fresh then
		local cf = fresh.Model:GetPivot()
		moveModel(fresh.Model, cf + Vector3.new(0, 1.4, 0), cf, 0.3, 0)
		settle(fresh.Model, cf)
	end
	EffectsController.FloatText(pos, string.upper(e.Kind), "Gold", 4.2, 0.9)
end

function Play.Teleport(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local fromPos = entryPos(entry)
	EffectsController.Burst(fromPos + Vector3.new(0, 0.8, 0), "Swirl")
	SoundController.Play("Teleport", fromPos)
	local base = entry.Model:GetScale()
	animate(0.18, function(a)
		entry.Model:ScaleTo(math.max(0.05, base * (1 - a)))
	end)
	local x, y = xyOf(e.To)
	entry.X, entry.Y = x, y
	entry.Model:PivotTo(pieceCF(x, y, entry.Side))
	EffectsController.Burst(entryPos(entry) + Vector3.new(0, 0.8, 0), "Swirl")
	SoundController.Play("Teleport", entryPos(entry), 1.6)
	animate(0.22, function(a)
		entry.Model:ScaleTo(math.max(0.05, base * easeOut(a)))
	end)
end

function Play.Slide(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	local x, y = xyOf(e.To)
	local from = entry.Model:GetPivot()
	local to = pieceCF(x, y, entry.Side)
	entry.X, entry.Y = x, y
	SoundController.Play("Slide", from.Position)
	EffectsController.Burst(from.Position, "Ice", 0.6)
	moveModel(entry.Model, from, to, 0.25, 0)
	EffectsController.FloatText(to.Position, "SLIDE!", "Cyan", 4.5)
end

function Play.Crystal(e)
	local pos = BoardRenderer.TilePosition(e.Tile)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Energy", 1.2)
	EffectsController.FloatText(pos, "+" .. BalanceConfig.CrystalEnergy .. " ⚡", "Cyan", 4.5)
	SoundController.Jingle("Crystal")
	BoardRenderer.SetSpecialActive(e.Tile, false)
end

function Play.Mystery(e)
	local entry = pieces[e.PieceId]
	local pos = if entry then entryPos(entry) else ctx.BoardCF.Position
	local names = { Energy = "+3 ⚡ ENERGY!", Shield = "FREE SHIELD!", Teleport = "TELEPORT!", Confetti = "🎉 CONFETTI!" }
	EffectsController.FloatText(pos, "❓ " .. (names[e.Effect] or tostring(e.Effect)), "Pink", 6.5, 1.6)
	EffectsController.Burst(pos + Vector3.new(0, 1, 0), "Sparkle", 1.2)
	if e.Effect == "Confetti" then
		EffectsController.Confetti(pos + Vector3.new(0, 1, 0), 30)
	end
	for i, s in specials do
		if s.Type == "Mystery" and entry and i == idxOf(entry.X, entry.Y) then
			BoardRenderer.SetSpecialActive(i, false)
		end
	end
end

function Play.Freeze(e)
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	setFrozen(entry, true)
	local pos = entryPos(entry)
	EffectsController.Burst(pos + Vector3.new(0, 0.8, 0), "Ice", 1.2)
	EffectsController.FloatText(pos, "FROZEN!", "Cyan", 5.5)
	SoundController.Play("Freeze", pos)
	task.wait(0.2)
end

function Play.Goo(e)
	setGoo(e.Tile, true)
	local pos = BoardRenderer.TilePosition(e.Tile)
	EffectsController.Burst(pos + Vector3.new(0, 0.5, 0), "Goo", 1)
	SoundController.Play("Goo", pos)
	if goo[e.Tile] then
		local size = goo[e.Tile].Size
		goo[e.Tile].Size = size * 0.2
		TweenService:Create(goo[e.Tile], TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = size }):Play()
	end
	task.wait(0.25)
end

function Play.GooGone(e)
	setGoo(e.Tile, false)
end

function Play.Stuck(e)
	local entry = pieces[e.PieceId]
	if entry then
		EffectsController.FloatText(entryPos(entry), "TRAPPED!", "Purple", 5)
		SoundController.Play("Goo", entryPos(entry))
	end
end

function Play.Spawn(e)
	local x, y = xyOf(e.To)
	local p = { Id = e.PieceId, Kind = e.Kind, Stack = 1, Side = e.Side, X = x, Y = y, HP = 1 }
	destroyPiece(e.PieceId)
	local entry = createPiece(p)
	local to = pieceCF(x, y, e.Side)
	local from = to + Vector3.new(0, 9, 0)
	local color = if e.Side == "Chess" then Color3.fromRGB(156, 156, 156) else Color3.fromRGB(135, 135, 135)
	EffectsController.Beam(to.Position, color, 12)
	entry.Model:PivotTo(from)
	moveModel(entry.Model, from, to, 0.45, 0)
	EffectsController.Burst(to.Position + Vector3.new(0, 0.5, 0), "Energy", 0.9)
	EffectsController.FloatText(to.Position, if e.Balloon then "RESPAWN!" else "REINFORCEMENTS!", if e.Side == "Chess" then "Blue" else "Red", 6)
	SoundController.Play("Land", to.Position)
end

function Play.Stack(e)
	local top = pieces[e.Removed]
	local base = pieces[e.PieceId]
	if top and base then
		local to = base.Model:GetPivot() * CFrame.new(0, 0.45, 0)
		moveModel(top.Model, top.Model:GetPivot(), to, 0.35, 1.2)
		destroyPiece(e.Removed)
		local fresh = rebuildPiece(e.PieceId, nil, 2)
		if fresh then
			pop(fresh.Model, 0.7, 0.2)
			EffectsController.FloatText(entryPos(fresh), "TOWER!", "Red", 5.5)
		end
		SoundController.Play("Land", to.Position)
	end
end

function Play.Swap(e)
	local a, b = pieces[e.A], pieces[e.B]
	if not a or not b then
		return
	end
	local ax, ay = xyOf(e.BFrom)
	local bx, by = xyOf(e.AFrom)
	local aTo, bTo = pieceCF(ax, ay, a.Side), pieceCF(bx, by, b.Side)
	local aFrom, bFrom = a.Model:GetPivot(), b.Model:GetPivot()
	a.X, a.Y, b.X, b.Y = ax, ay, bx, by
	SoundController.Play("Teleport", aFrom.Position, 1.3)
	parallel({
		function()
			moveModel(a.Model, aFrom, aTo, 0.45, 2.2)
		end,
		function()
			moveModel(b.Model, bFrom, bTo, 0.45, 1.2)
		end,
	})
	EffectsController.FloatText(aTo.Position, "SWAP!", "Purple", 5)
end

function Play.Ability(e)
	SoundController.Jingle("Ultimate")
	task.wait(0.1)
end

function Play.CollapseWarning(e)
	local level = e.Level
	local minV, maxV = 1 + level, SIZE - level
	local list = {}
	for i in tiles do
		local x, y = xyOf(i)
		if x < minV or x > maxV or y < minV or y > maxV then
			table.insert(list, { Idx = i, Kind = "Warning" })
		end
	end
	BoardRenderer.SetLayer("Collapse", list)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "⚠️ EDGE COLLAPSES SOON!", "Red", 9, 1.8)
end

function Play.Collapse(e)
	BoardRenderer.SetLayer("Collapse", nil)
	SoundController.Play("Collapse", ctx.BoardCF.Position)
	CameraController.Shake(2.5)
	applyBounds(e.Min, e.Max, true)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "💥 BOARD COLLAPSE!", "Red", 10, 1.8)
	task.wait(0.6)
end

function Play.FloatAway(e)
	-- 💥 Collapse: ფიგურა სიცარიელეში ვარდება და ქრება
	local entry = pieces[e.PieceId]
	if not entry then
		return
	end
	pieces[e.PieceId] = nil
	local model = entry.Model
	local base = model:GetPivot()
	EffectsController.FloatText(base.Position, "OUT!", "Red", 5)
	EffectsController.Burst(base.Position + Vector3.new(0, 0.8, 0), "Swirl", 0.7)
	local flat = (base.Position - ctx.BoardCF.Position) * Vector3.new(1, 0, 1)
	local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)
	task.spawn(function()
		animate(1.1, function(a)
			if model.Parent then
				model:PivotTo((base + dir * a * 3 + Vector3.new(0, -a * a * 18, 0)) * CFrame.Angles(a * 1.8, 0, a * 0.9))
			end
		end)
		model:Destroy()
	end)
	task.wait(0.06)
end

function Play.GameOver(e)
	local winner = e.Winner
	task.spawn(function()
		if winner == "Draw" then
			return
		end
		local style = ctx and ctx.Dance and ctx.Dance[winner] or "Spin"
		local dancers = {}
		for _, entry in pieces do
			if entry.Side == winner and entry.Model.Parent then
				table.insert(dancers, entry)
			end
		end
		table.sort(dancers, function(a, b)
			return a.X + a.Y * 10 < b.X + b.Y * 10
		end)
		if style == "Spin" then
			-- 🎯 სტანდარტული: მშვიდი „ტალღა“ — ფიგურები რიგრიგობით იწევა და ჯდება
			local jobs = {}
			for i, entry in dancers do
				local m = entry.Model
				table.insert(jobs, function()
					task.wait(i * 0.045)
					if m.Parent then
						local base = m:GetPivot()
						liftGlide(m, base, base, 0.45, 0.9)
						settle(m, base)
					end
				end)
			end
			parallel(jobs)
			return
		end
		for round = 1, 3 do
			local jobs = {}
			for i, entry in dancers do
				local m = entry.Model
				table.insert(jobs, function()
					if not m.Parent then
						return
					end
					local base = m:GetPivot()
					if style == "Bounce" then
						task.wait(math.random() * 0.1)
						moveModel(m, base, base, 0.3, 2.2)
						moveModel(m, base, base, 0.25, 1)
					elseif style == "Moonwalk" then
						local back = base * CFrame.new(0, 0, 0.8)
						moveModel(m, base, back, 0.35, 0.2)
						moveModel(m, back, base, 0.35, 0.2, 1)
					elseif style == "Conga" then
						task.wait(i * 0.07)
						moveModel(m, base, base * CFrame.new(0.5, 0, 0), 0.2, 1)
						moveModel(m, base * CFrame.new(0.5, 0, 0), base, 0.2, 1)
					else
						task.wait(math.random() * 0.15)
						moveModel(m, base, base, 0.45, 1.6, if round == 2 then 1 else 0)
					end
				end)
			end
			parallel(jobs)
		end
	end)
end

-- 💡 Hint (საუკეთესო სვლის მინიშნება)
function Play.Hint(e)
	local list = {}
	if e.From then
		table.insert(list, { Idx = e.From, Kind = "From" })
	end
	if e.To then
		table.insert(list, { Idx = e.To, Kind = "Select" })
	end
	if e.Target then
		table.insert(list, { Idx = e.Target, Kind = "Ability" })
	end
	BoardRenderer.SetLayer("Hint", list)
	local where = e.To or e.Target or e.From
	if where then
		EffectsController.FloatText(BoardRenderer.TilePosition(where), if e.ActionType == "Ability" then ("💡 Use " .. tostring(e.Id)) elseif e.ActionType == "EndTurn" then "💡 End your turn" else "💡 HINT", "Gold", 5, 2)
	end
	task.delay(8, function()
		if ctx then
			BoardRenderer.SetLayer("Hint", nil)
		end
	end)
end

function Play.Undo(e)
	BoardRenderer.SetLayer("LastMove", nil)
	BoardRenderer.SetLayer("Hint", nil)
	EffectsController.FloatText(ctx.BoardCF.Position + Vector3.new(0, 3, 0), "↩️ UNDO!", "Blue", 7)
	SoundController.Play("Teleport", ctx.BoardCF.Position, 0.8)
end

local function reorder(events)
	-- ჯერ თავდამსხმელი მოძრაობს, მერე მსხვერპლი „BONK“-დება
	local list = table.clone(events)
	local i = 1
	while i < #list do
		local a, b = list[i], list[i + 1]
		if (a.Type == "Bonk" or a.Type == "ShieldCrack") and ((b.Type == "Move" and b.Capture) or b.Type == "Bounce") then
			list[i], list[i + 1] = b, a
			i += 2
		else
			i += 1
		end
	end
	return list
end

local function playEvents(payload)
	local events = reorder(payload.Events or {})
	local i = 1
	local lastFrom, lastTo = nil, nil
	while i <= #events do
		local e = events[i]
		if e.Type == "Move" and e.Rainbow then
			local batch = {}
			while i <= #events and events[i].Type == "Move" and events[i].Rainbow do
				local ev = events[i]
				table.insert(batch, function()
					Play.Move(ev)
				end)
				i += 1
			end
			parallel(batch)
		else
			local handler = Play[e.Type]
			if handler then
				local ok, err = pcall(handler, e)
				if not ok then
					warn("[BoardRenderer] " .. e.Type .. ": " .. tostring(err))
				end
			end
			if e.Type == "Move" or e.Type == "Jump" then
				lastFrom = lastFrom or e.From
				lastTo = e.To
			end
			BoardRenderer.EventPlayed:Fire(e, payload)
			i += 1
		end
	end
	if lastTo then
		BoardRenderer.SetLayer("LastMove", { { Idx = lastFrom, Kind = "LastMove" }, { Idx = lastTo, Kind = "LastMove" } })
	end
end

local function pump()
	if pumping then
		return
	end
	pumping = true
	while #queue > 0 and ctx do
		local item = table.remove(queue, 1)
		if item.Kind == "Events" then
			playEvents(item.Payload)
		else
			sync(item.State)
			if #queue == 0 then
				-- რიგი ცარიელია → შეყვანა (დაწკაპუნება) უკვე შეიძლება
				pumping = false
				BoardRenderer.StateApplied:Fire(item.State)
				return
			end
			BoardRenderer.StateApplied:Fire(item.State)
		end
	end
	pumping = false
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function BoardRenderer.Init() end

function BoardRenderer.Start(data, boardThemeId: string?)
	BoardRenderer.Stop()
	ctx = {
		MatchId = data.MatchId,
		BoardCF = data.BoardCFrame,
		T = data.TileSize or 2,
		Theme = BoardThemes.Get(boardThemeId or (data.Cosmetics and data.Cosmetics.YourBoard)),
		Skins = {
			Chess = data.Cosmetics and data.Cosmetics.Chess or "Classic",
			Checkers = data.Cosmetics and data.Cosmetics.Checkers or "Classic",
		},
		YourSide = data.YourSide,
		TableModel = findTableModel(data.TableId),
		Bonk = data.Cosmetics and data.Cosmetics.Bonk or { Chess = "Stars", Checkers = "Stars" },
		Dance = data.Cosmetics and data.Cosmetics.Dance or { Chess = "Spin", Checkers = "Spin" },
	}
	root = Instance.new("Folder")
	root.Name = "CvCBoard"
	tilesFolder = Instance.new("Folder")
	tilesFolder.Name = "Tiles"
	tilesFolder.Parent = root
	frameFolder = Instance.new("Folder")
	frameFolder.Name = "Frame"
	frameFolder.Parent = root
	specialsFolder = Instance.new("Folder")
	specialsFolder.Name = "Specials"
	specialsFolder.Parent = root
	markersFolder = Instance.new("Folder")
	markersFolder.Name = "Markers"
	markersFolder.Parent = root
	piecesFolder = Instance.new("Folder")
	piecesFolder.Name = "Pieces"
	piecesFolder.Parent = root
	benchFolder = Instance.new("Folder")
	benchFolder.Name = "Bench"
	benchFolder.Parent = root
	root.Parent = workspace

	currentMin, currentMax = 1, SIZE
	benchSignature = ""
	setDecorHidden(true)
	buildBoard()
	if BalanceConfig.MagicTilesEnabled ~= false then
		for _, c in { { 4, 4 }, { 5, 4 }, { 4, 5 }, { 5, 5 } } do
			createSpecial(idxOf(c[1], c[2]), "Crown", true)
		end
	end
	sync(data.State)
	BoardRenderer.Active = true

	renderConn = RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for _, a in animated do
			if a.Part.Parent then
				a.Part.CFrame = a.Base * CFrame.new(0, math.sin(t * 2 + a.Phase) * 0.15, 0) * CFrame.Angles(0, t * 1.5 + a.Phase, 0)
					* (if a.Part.Name == "Gem" then CFrame.Angles(math.rad(45), 0, math.rad(45)) else CFrame.identity)
			end
		end
	end)
	BoardRenderer.StateApplied:Fire(data.State)
end

function BoardRenderer.Stop()
	BoardRenderer.Active = false
	table.clear(queue)
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	setDecorHidden(false)
	if root then
		root:Destroy()
		root = nil
	end
	table.clear(tiles)
	table.clear(pieces)
	table.clear(specials)
	table.clear(goo)
	table.clear(layers)
	table.clear(animated)
	latestState = nil
	ctx = nil
end

function BoardRenderer.Enqueue(payload)
	if not ctx or payload.MatchId ~= ctx.MatchId then
		return
	end
	table.insert(queue, { Kind = "Events", Payload = payload })
	task.spawn(pump)
end

function BoardRenderer.EnqueueState(matchId: number, state)
	if not ctx or matchId ~= ctx.MatchId then
		return
	end
	table.insert(queue, { Kind = "State", State = state })
	task.spawn(pump)
end

function BoardRenderer.IsBusy(): boolean
	return pumping or #queue > 0
end

function BoardRenderer.GetState()
	return latestState
end

function BoardRenderer.GetContext()
	return ctx
end

-- ეკრანის წერტილი → უჯრის ინდექსი (ან nil)
-- 🖱️ ეკრანის წერტილი → უჯრა. აბრუნებს: (ფიგურის უჯრა ან სიბრტყის უჯრა, სიბრტყის უჯრა)
function BoardRenderer.SquaresAt(screenPos: Vector2): (number?, number?)
	if not ctx or not root then
		return nil, nil
	end
	local function toIdx(point: Vector3): number?
		local lp = ctx.BoardCF:PointToObjectSpace(point)
		local x = math.floor(lp.X / ctx.T + 4) + 1
		local y = math.floor(-lp.Z / ctx.T + 4) + 1
		if x < currentMin or x > currentMax or y < currentMin or y > currentMax then
			return nil
		end
		return idxOf(x, y)
	end
	local cam = workspace.CurrentCamera
	-- ⚠️ InputObject.Position არ შეიცავს ზედა ზოლს (GUI inset) → ScreenPointToRay (და არა ViewportPointToRay), თორემ კლიკი ქვემოთ „სცდება“
	local ray = cam:ScreenPointToRay(screenPos.X, screenPos.Y)
	-- 1) დაფის სიბრტყე (უჯრების ზედაპირი)
	local planeIdx = nil
	local n = ctx.BoardCF.UpVector
	local denom = ray.Direction:Dot(n)
	if math.abs(denom) > 1e-4 then
		local t = (ctx.BoardCF.Position + n * 0.14 - ray.Origin):Dot(n) / denom
		if t > 0 then
			planeIdx = toIdx(ray.Origin + ray.Direction * t)
		end
	end
	-- 2) ფიგურა, რომელსაც მაუსი ეხება
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { piecesFolder }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		while model and model.Parent ~= piecesFolder do
			model = model:FindFirstAncestorOfClass("Model")
		end
		if model then
			local pieceIdx = toIdx(model:GetPivot().Position)
			if pieceIdx then
				return pieceIdx, planeIdx
			end
		end
	end
	return planeIdx, planeIdx
end

function BoardRenderer.SquareAt(screenPos: Vector2): number?
	local a = BoardRenderer.SquaresAt(screenPos)
	return a
end

return BoardRenderer
