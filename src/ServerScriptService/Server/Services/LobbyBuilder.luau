--[[
	LobbyBuilder — Chess VS Checkers!
	„The Grand Game Hall“ — მცურავი კუნძული, რომელიც მთლიანად კოდით იქმნება:
	  • გიგანტური ჭადრაკის დაფის იატაკი + ნეონის კიდე და ღობე
	  • ცენტრში შადრევანი, მის თავზე ტრიალებს ჰოლოგრამა-ლოგო, მეფე და დამკა
	  • 8 სათამაშო მაგიდა (სკამები, ნათურები, სტატუსის დაფა)
	  • ⚡ Quick Match პორტალი (ჩრდილოეთი), 🤖 Bot Arena — 4 კარი (სამხრეთი)
	  • 🛒 მაღაზია მცველი ქანდაკებებით (აღმოსავლეთი), 🏆 ლიდერბორდები (დასავლეთი)
	  • 🎁 Daily სკივრი, 🎟️ Codes დაფა, 🎈 Jump Pad-ები, ფანრები, მცურავი კუნძულები
	ასევე ქმნის „არენებს“ (Arena) — ცალკე პლატფორმებს Quick Match და Bot მატჩებისთვის.

	CollectionService თეგები (კლიენტი ანიმირებს): "Spin", "Bob", "JumpPad"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BotConfig = require(Shared.Config.BotConfig)
local PieceFactory = require(Shared.Visual.PieceFactory)

local LobbyBuilder = {}

local LOBBY = GameConfig.Lobby
local BOARD = GameConfig.Board
local M = Enum.Material

local C = {
	-- 🎨 კლასიკური: ქვა + ხე, სპილოს ძვალი და შავი; მცირე აქცენტები — მუქი ზღვისფერი და ღვინისფერი
	TileLight = Color3.fromRGB(214, 204, 186),
	TileDark = Color3.fromRGB(62, 50, 42),
	Marble = Color3.fromRGB(226, 220, 208),
	Gold = Color3.fromRGB(150, 118, 84), -- ხე / ბრინჯაო (ჩამქრალი)
	Indigo = Color3.fromRGB(30, 28, 28),
	Rock = Color3.fromRGB(88, 84, 80),
	RockDark = Color3.fromRGB(52, 50, 48),
	NeonPurple = Color3.fromRGB(40, 92, 98), -- მუქი ზღვისფერი აქცენტი
	NeonBlue = Color3.fromRGB(70, 96, 108),
	NeonPink = Color3.fromRGB(120, 36, 46), -- ღვინისფერი აქცენტი
	Chess = Color3.fromRGB(236, 228, 210), -- თეთრი სკამი
	Checkers = Color3.fromRGB(32, 28, 28), -- შავი სკამი
	Warm = Color3.fromRGB(255, 228, 190),
	Water = Color3.fromRGB(86, 128, 138),
}

---------------------------------------------------------------------------
-- 🏰 დამხმარეები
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
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

-- ვერტიკალური ცილინდრი: center = ცენტრის პოზიცია
local function cylinder(parent, name, height, diameter, center: CFrame, color, material)
	return part(parent, name, Vector3.new(height, diameter, diameter), center * UPRIGHT, color, material, Enum.PartType.Cylinder)
end

local function ballPart(parent, name, diameter, pos: Vector3, color, material)
	return part(parent, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function folder(parent: Instance, name: string)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function model(parent: Instance, name: string)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function noCollide(p: BasePart)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

local function light(p: BasePart, color: Color3, range: number, brightness: number)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Parent = p
	return l
end

local function sparkles(p: BasePart, color: Color3, rate: number, size: number?)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Rate = rate
	e.Lifetime = NumberRange.new(1.5, 3)
	e.Speed = NumberRange.new(0.5, 2)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, size or 0.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0.1)
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Parent = p
	e.Enabled = false -- ✂️ ნაპერწკლები გამორთულია (ზედმეტი)
	return e
end

local function gradient(parent: Instance, c1: Color3, c2: Color3, rotation: number?)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local function stroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local function label(parent: Instance, name: string, text: string, size: UDim2, pos: UDim2, font: Enum.Font?)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Size = size
	t.Position = pos
	t.Font = font or Enum.Font.GothamBlack
	t.Text = text
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Parent = parent
	return t
end

-- BillboardGui ორხაზიანი სათაურით (studs-ში)
local function billboard(adornee: BasePart, title: string, subtitle: string?, width: number, height: number, c1: Color3, c2: Color3, offsetY: number?)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Sign"
	bb.Size = UDim2.new(width, 0, height, 0)
	bb.StudsOffset = Vector3.new(0, offsetY or 0, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 260
	bb.AlwaysOnTop = false
	bb.Adornee = adornee
	bb.Parent = adornee
	local t = label(bb, "Title", title, UDim2.fromScale(1, if subtitle then 0.62 else 1), UDim2.fromScale(0, 0))
	gradient(t, c1, c2)
	stroke(t, Color3.fromRGB(21, 21, 21), 3)
	if subtitle then
		local s = label(bb, "Subtitle", subtitle, UDim2.fromScale(1, 0.34), UDim2.fromScale(0, 0.64), Enum.Font.GothamBold)
		stroke(s, Color3.fromRGB(21, 21, 21), 2)
	end
	return bb
end

local function prompt(parent: Instance, action: string, actionText: string, objectText: string, distance: number?)
	local p = Instance.new("ProximityPrompt")
	p.Name = "Prompt"
	p.ActionText = actionText
	p.ObjectText = objectText
	p.HoldDuration = 0
	p.MaxActivationDistance = distance or 12
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p:SetAttribute("Action", action)
	p.Parent = parent
	return p
end

local function tag(inst: Instance, tagName: string, attrs)
	CollectionService:AddTag(inst, tagName)
	if attrs then
		for k, v in attrs do
			inst:SetAttribute(k, v)
		end
	end
end

local function decorPiece(parent: Instance, kind: string, skin: string?, scale: number, cf: CFrame, stack: number?)
	local m = PieceFactory.Build(kind, skin, { Decor = true, Stack = stack or 1 })
	m:ScaleTo(scale)
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

-- ნეონის რგოლი სეგმენტებით (ცილინდრი ღრუ ვერ იქნება)
local function ring(parent: Instance, name: string, center: Vector3, radius: number, segments: number, thickness: number, height: number, color: Color3, material: Enum.Material?)
	local m = model(parent, name)
	local segLen = 2 * math.pi * radius / segments * 1.04
	for i = 0, segments - 1 do
		local a = (i + 0.5) / segments * math.pi * 2
		local pos = center + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
		local cf = CFrame.lookAt(pos, center)
		noCollide(part(m, "Seg", Vector3.new(segLen, height, thickness), cf, color, material or M.SmoothPlastic))
	end
	return m
end

---------------------------------------------------------------------------
-- 🏝️ კუნძული
---------------------------------------------------------------------------
local function buildIsland(lobby: Instance)
	local island = folder(lobby, "Island")
	local floor = folder(island, "Floor")
	local R = LOBBY.Radius
	local T = LOBBY.FloorTile
	local n = math.ceil(R / T)
	for gx = -n, n - 1 do
		for gz = -n, n - 1 do
			local cx, cz = gx * T + T / 2, gz * T + T / 2
			if math.sqrt(cx * cx + cz * cz) <= R - T * 0.45 then
				local dark = (gx + gz) % 2 == 0
				local tile = part(floor, "Tile", Vector3.new(T, 1, T), CFrame.new(cx, -0.5, cz),
					if dark then C.TileDark else C.TileLight, M.SmoothPlastic)
				tile.Reflectance = if dark then 0.08 else 0.02
			end
		end
	end

	-- ქვედა ფენა (ბრტყელი დისკო კიდეების შესავსებად)
	cylinder(island, "Slab", 3, R * 2 + 2, CFrame.new(0, -2.4, 0), C.Marble, M.SmoothPlastic)

	-- მცურავი კუნძულის კლდოვანი ქვედა მხარე
	local layers = {
		{ 8, 0.95, C.Rock }, { 10, 0.82, C.Rock }, { 12, 0.66, C.RockDark },
		{ 14, 0.48, C.RockDark }, { 14, 0.3, C.Rock }, { 12, 0.14, C.RockDark },
	}
	local y = -3.9
	for _, l in layers do
		local h = l[1]
		cylinder(island, "Rock", h, R * 2 * l[2], CFrame.new(0, y - h / 2, 0), l[3], M.Slate)
		y -= h - 1
	end
	-- მანათობელი კრისტალები ქვემოთ
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		local r = R * (0.35 + (i % 3) * 0.15)
		local c = if i % 2 == 0 then C.NeonPurple else C.NeonBlue
		local crystal = part(island, "Crystal", Vector3.new(4, 10, 4), CFrame.new(math.cos(a) * r, -18 - (i % 4) * 5, math.sin(a) * r)
			* CFrame.Angles(math.rad(180 + (i % 3) * 8), a, math.rad(12)), c, M.SmoothPlastic)
		noCollide(crystal)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Parent = crystal
	end

	-- კიდე: ნეონის რგოლი + დაბალი ღობე
	ring(island, "EdgeGlow", Vector3.new(0, 0.05, 0), R + 0.6, 96, 1.4, 0.3, C.NeonPurple)
	local fence = model(island, "Fence")
	local segs = 80
	local segLen = 2 * math.pi * (R + 1.5) / segs * 1.02
	for i = 0, segs - 1 do
		local a = (i + 0.5) / segs * math.pi * 2
		local pos = Vector3.new(math.cos(a) * (R + 1.5), 1.6, math.sin(a) * (R + 1.5))
		local cf = CFrame.lookAt(pos, Vector3.new(0, 1.6, 0))
		part(fence, "Rail", Vector3.new(segLen, 3.2, 1.2), cf, C.Marble, M.SmoothPlastic)
		noCollide(part(fence, "RailGlow", Vector3.new(segLen, 0.25, 1.3), cf * CFrame.new(0, 1.7, 0), C.NeonPink, M.SmoothPlastic))
	end

	-- 🌫️ ჰაერში მოფარფატე ნაპერწკლები
	local sparkleZone = noCollide(part(island, "SparkleZone", Vector3.new(R * 2, 40, R * 2), CFrame.new(0, 22, 0), C.Gold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	local e = sparkles(sparkleZone, Color3.fromRGB(227, 227, 227), 30, 0.45)
	e.Lifetime = NumberRange.new(5, 9)
	e.Speed = NumberRange.new(0.3, 1)
	e.Color = ColorSequence.new(Color3.fromRGB(227, 227, 227), Color3.fromRGB(191, 191, 191))
end

---------------------------------------------------------------------------
-- ⛲ ცენტრი: შადრევანი + ჰოლოგრამა
---------------------------------------------------------------------------
local function buildCenter(lobby: Instance)
	local center = folder(lobby, "Center")
	cylinder(center, "BasinOuter", 2.4, 34, CFrame.new(0, 1.2, 0), C.Marble, M.Marble)
	noCollide(cylinder(center, "BasinGlow", 0.3, 34.6, CFrame.new(0, 2.3, 0), C.NeonBlue, M.SmoothPlastic))
	local water = cylinder(center, "Water", 0.6, 30, CFrame.new(0, 2.1, 0), C.Water, M.Glass)
	water.Transparency = 0.35
	water.Reflectance = 0.2
	cylinder(center, "Pillar", 9, 4.5, CFrame.new(0, 6.5, 0), C.Marble, M.Marble)
	cylinder(center, "PillarGold", 0.8, 5.4, CFrame.new(0, 3, 0), C.Gold, M.SmoothPlastic)
	cylinder(center, "Bowl", 1.4, 14, CFrame.new(0, 11.4, 0), C.Marble, M.Marble)
	noCollide(cylinder(center, "BowlGlow", 0.3, 14.4, CFrame.new(0, 12.1, 0), C.Gold, M.SmoothPlastic))
	local spout = noCollide(part(center, "Spout", Vector3.new(1, 1, 1), CFrame.new(0, 12.6, 0), C.Water, M.Glass))
	spout.Transparency = 1
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spray.Color = ColorSequence.new(Color3.fromRGB(215, 215, 215))
	spray.LightEmission = 0.8
	spray.Rate = 60
	spray.Lifetime = NumberRange.new(1.2, 1.8)
	spray.Speed = NumberRange.new(10, 14)
	spray.SpreadAngle = Vector2.new(25, 25)
	spray.Acceleration = Vector3.new(0, -18, 0)
	spray.Size = NumberSequence.new(0.5, 0.15)
	spray.Transparency = NumberSequence.new(0.2, 1)
	spray.EmissionDirection = Enum.NormalId.Top
	spray.Parent = spout
	light(spout, C.NeonBlue, 30, 1.5)

	-- 🌀 ჰოლოგრამის რგოლები (კლიენტი ატრიალებს)
	local ring1 = ring(center, "HoloRing1", Vector3.new(0, 26, 0), 15, 36, 0.6, 0.6, C.NeonPurple)
	tag(ring1, "Spin", { SpinSpeed = 20 })
	local ring2 = ring(center, "HoloRing2", Vector3.new(0, 31, 0), 11, 28, 0.5, 0.5, C.NeonBlue)
	tag(ring2, "Spin", { SpinSpeed = -30 })

	-- 👑 გიგანტური მეფე და დამკა
	local king = decorPiece(center, "King", "Classic", 4, CFrame.new(-9, 16, 0))
	for _, p in king:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	tag(king, "Spin", { SpinSpeed = 35 })
	tag(king, "Bob", { BobHeight = 1.5, BobSpeed = 1.1 })
	local dame = decorPiece(center, "Dame", "Classic", 4.5, CFrame.new(9, 17, 0), 2)
	for _, p in dame:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	tag(dame, "Spin", { SpinSpeed = -35 })
	tag(dame, "Bob", { BobHeight = 1.5, BobSpeed = 1.3 })

	-- ✨ ლოგო-ჰოლოგრამა
	local anchor = noCollide(part(center, "HoloLogo", Vector3.new(1, 1, 1), CFrame.new(0, 36, 0), C.Gold, M.SmoothPlastic))
	anchor.Transparency = 1
	local bb = Instance.new("BillboardGui")
	bb.Name = "Logo"
	bb.Size = UDim2.new(34, 0, 15, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 600
	bb.Adornee = anchor
	bb.Parent = anchor
	local l1 = label(bb, "Chess", "CHESS", UDim2.fromScale(1, 0.38), UDim2.fromScale(0, 0))
	gradient(l1, Color3.fromRGB(255, 255, 255), Color3.fromRGB(155, 155, 155))
	stroke(l1, Color3.fromRGB(21, 21, 21), 4)
	local l2 = label(bb, "VS", "VS", UDim2.fromScale(0.3, 0.24), UDim2.fromScale(0.35, 0.37))
	gradient(l2, Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))
	stroke(l2, Color3.fromRGB(21, 21, 21), 4)
	local l3 = label(bb, "Checkers", "CHECKERS!", UDim2.fromScale(1, 0.38), UDim2.fromScale(0, 0.6))
	gradient(l3, Color3.fromRGB(240, 240, 240), Color3.fromRGB(125, 125, 125))
	stroke(l3, Color3.fromRGB(21, 21, 21), 4)
	tag(anchor, "Bob", { BobHeight = 1, BobSpeed = 0.8 })
	sparkles(anchor, Color3.fromRGB(228, 228, 228), 12, 0.8)
end

---------------------------------------------------------------------------
-- 💺 მაგიდა (ლობიც და არენაც)
-- tableCF: მაგიდის ცენტრი იატაკის დონეზე. ლოკალური +Z = ჭადრაკის სკამი, -Z = შაშის სკამი
---------------------------------------------------------------------------
local function chair(parent: Instance, side: string, cf: CFrame)
	local color = if side == "Chess" then C.Chess else C.Checkers
	local seat = Instance.new("Seat")
	seat.Name = side .. "Seat"
	seat.Size = Vector3.new(3, 0.6, 3)
	seat.CFrame = cf * CFrame.new(0, 1.7, 0)
	seat.Color = color
	seat.Material = M.SmoothPlastic
	seat.Anchored = true
	seat.TopSurface = Enum.SurfaceType.Smooth
	seat.BottomSurface = Enum.SurfaceType.Smooth
	seat:SetAttribute("Side", side)
	seat.Parent = parent
	-- საზურგე და ფეხები
	part(parent, "Back", Vector3.new(3, 3.2, 0.5), cf * CFrame.new(0, 3.4, 1.35), color, M.SmoothPlastic)
	noCollide(part(parent, "BackGlow", Vector3.new(3.1, 0.25, 0.6), cf * CFrame.new(0, 5.05, 1.35), C.Gold, M.SmoothPlastic))
	for _, off in { Vector3.new(-1.2, 0.7, -1.2), Vector3.new(1.2, 0.7, -1.2), Vector3.new(-1.2, 0.7, 1.2), Vector3.new(1.2, 0.7, 1.2) } do
		part(parent, "Leg", Vector3.new(0.35, 1.4, 0.35), cf * CFrame.new(off), C.Indigo, M.SmoothPlastic)
	end
	local sitPrompt = prompt(seat, "Sit", "Sit", if side == "Chess" then "👑 Royal Court (Chess)" else "Checker Swarm (Checkers)", 9)
	sitPrompt:SetAttribute("Side", side)
	return seat
end

function LobbyBuilder.BuildTable(parent: Instance, name: string, tableCF: CFrame, tableId: string, kind: string)
	local t = model(parent, name)
	t:SetAttribute("TableId", tableId)
	t:SetAttribute("Kind", kind)

	cylinder(t, "Platform", 0.5, 27, tableCF * CFrame.new(0, 0.25, 0), C.Indigo, M.SmoothPlastic)
	noCollide(cylinder(t, "PlatformGlow", 0.14, 27.6, tableCF * CFrame.new(0, 0.1, 0), C.NeonPurple, M.SmoothPlastic))
	cylinder(t, "Pedestal", 2.0, 3, tableCF * CFrame.new(0, 1.5, 0), C.Gold, M.SmoothPlastic)

	local top = BOARD.TopY
	part(t, "TableTrim", Vector3.new(19.6, 0.3, 19.6), tableCF * CFrame.new(0, top - 0.85, 0), C.Gold, M.SmoothPlastic)
	part(t, "TableTop", Vector3.new(19, 0.7, 19), tableCF * CFrame.new(0, top - 0.35, 0), Color3.fromRGB(41, 41, 41), M.SmoothPlastic)

	-- დეკორატიული დაფა (მატჩის დროს კლიენტი მალავს და ხატავს ნამდვილს)
	local decor = model(t, "DecorBoard")
	local ts = BOARD.TileSize
	for row = 1, 8 do
		for col = 1, 8 do
			local x = (col - 4.5) * ts
			local z = -(row - 4.5) * ts
			local dark = (row + col) % 2 == 0
			noCollide(part(decor, "Tile", Vector3.new(ts, 0.08, ts), tableCF * CFrame.new(x, top + 0.04, z),
				if dark then C.TileDark else C.TileLight, M.SmoothPlastic))
		end
	end

	local anchor = noCollide(part(t, "BoardAnchor", Vector3.new(ts * 8, 0.1, ts * 8), tableCF * CFrame.new(0, top, 0), C.Gold, M.SmoothPlastic))
	anchor.Transparency = 1

	chair(t, "Chess", tableCF * CFrame.new(0, 0, 12.5))
	chair(t, "Checkers", tableCF * CFrame.new(0, 0, -12.5) * CFrame.Angles(0, math.pi, 0))

	-- ფანრები
	for _, x in { -12.5, 12.5 } do
		cylinder(t, "LampPole", 7, 0.5, tableCF * CFrame.new(x, 3.5, 0), C.Indigo, M.SmoothPlastic)
		local bulb = ballPart(t, "LampBulb", 1.4, (tableCF * CFrame.new(x, 7.4, 0)).Position, C.Warm, M.SmoothPlastic)
		noCollide(bulb)
		light(bulb, C.Warm, 18, 1.2)
	end

	-- სტატუსი
	local statusPoint = noCollide(part(t, "StatusPoint", Vector3.new(1, 1, 1), tableCF * CFrame.new(0, 11.5, 0), C.Gold, M.SmoothPlastic))
	statusPoint.Transparency = 1
	local bb = billboard(statusPoint, if kind == "Lobby" then "TABLE " .. tableId else "ARENA", "Sit down to play!", 12, 4.2,
		Color3.fromRGB(249, 249, 249), Color3.fromRGB(182, 182, 182))
	bb.Name = "Status"

	local watch = prompt(statusPoint, "Watch", "Watch", "LIVE match", 26)
	watch.Enabled = false
	watch.Name = "WatchPrompt"
	watch.UIOffset = Vector2.new(0, 0)

	return t
end

local function buildTables(lobby: Instance)
	local tables = folder(lobby, "Tables")
	local list = {}
	for i = 1, LOBBY.TableCount do
		local a = math.rad((i - 0.5) * (360 / LOBBY.TableCount))
		local pos = Vector3.new(math.cos(a) * LOBBY.TableRadius, 0, math.sin(a) * LOBBY.TableRadius)
		-- -Z (შაშის მხარე) ცენტრისკენ
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		table.insert(list, LobbyBuilder.BuildTable(tables, "Table" .. i, cf, tostring(i), "Lobby"))
	end
	return list
end

---------------------------------------------------------------------------
-- ⚡ Quick Match პორტალი
---------------------------------------------------------------------------
local function arch(parent: Instance, cf: CFrame, width: number, height: number, color: Color3, pillar: number)
	part(parent, "PillarL", Vector3.new(pillar, height, pillar), cf * CFrame.new(-width / 2, height / 2, 0), C.Marble, M.Marble)
	part(parent, "PillarR", Vector3.new(pillar, height, pillar), cf * CFrame.new(width / 2, height / 2, 0), C.Marble, M.Marble)
	part(parent, "Beam", Vector3.new(width + pillar, pillar, pillar), cf * CFrame.new(0, height + pillar / 2, 0), C.Marble, M.Marble)
	noCollide(part(parent, "GlowL", Vector3.new(pillar + 0.2, height, 0.3), cf * CFrame.new(-width / 2, height / 2, -pillar / 2), color, M.SmoothPlastic))
	noCollide(part(parent, "GlowR", Vector3.new(pillar + 0.2, height, 0.3), cf * CFrame.new(width / 2, height / 2, -pillar / 2), color, M.SmoothPlastic))
	noCollide(part(parent, "GlowTop", Vector3.new(width + pillar, 0.4, pillar + 0.2), cf * CFrame.new(0, height + pillar, 0), color, M.SmoothPlastic))
	local door = part(parent, "Door", Vector3.new(width - pillar, height - 0.5, 0.4), cf * CFrame.new(0, (height - 0.5) / 2, 0), color, M.ForceField)
	door.CanCollide = false
	local e = sparkles(door, color, 25, 0.6)
	e.Speed = NumberRange.new(0.2, 1)
	light(door, color, 22, 2)
	return door
end

local function buildPortal(lobby: Instance)
	local portal = model(lobby, "QuickMatchPortal")
	local pos = LOBBY.PortalPosition
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	cylinder(portal, "Base", 1, 30, cf * CFrame.new(0, 0.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(cylinder(portal, "BaseGlow", 0.2, 30.6, cf * CFrame.new(0, 0.2, 0), C.NeonPurple, M.SmoothPlastic))
	local door = arch(portal, cf * CFrame.new(0, 1, 0), 18, 20, C.NeonPurple, 3)
	prompt(door, "QuickMatch", "Find Match", "⚡ Quick Match 1v1", 16)
	local signPoint = noCollide(part(portal, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 27, 0), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "⚡ QUICK MATCH", "1v1 vs real players", 22, 6.5, Color3.fromRGB(221, 221, 221), Color3.fromRGB(137, 137, 137))
	tag(signPoint, "Bob", { BobHeight = 0.6, BobSpeed = 1 })
end

---------------------------------------------------------------------------
-- 🤖 Bot Arena — 4 კარი
---------------------------------------------------------------------------
local function buildBotArena(lobby: Instance)
	local arena = model(lobby, "BotArena")
	local z = LOBBY.BotArenaZ
	local base = CFrame.lookAt(Vector3.new(0, 0, z), Vector3.new(0, 0, 0))
	part(arena, "Stage", Vector3.new(84, 1, 16), base * CFrame.new(0, 0.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(part(arena, "StageGlow", Vector3.new(84.6, 0.2, 16.6), base * CFrame.new(0, 0.15, 0), C.NeonBlue, M.SmoothPlastic))

	local xs = { 30, 10, -10, -30 }
	for i, levelId in BotConfig.Order do
		local level = BotConfig.Levels[levelId]
		local color = Color3.fromHex(level.Color)
		local doorModel = model(arena, "Door" .. levelId)
		local cf = base * CFrame.new(xs[i], 1, 0)
		local door = arch(doorModel, cf, 11, 13, color, 2)
		local p = prompt(door, "BotDoor", "Play", level.Emoji .. " " .. level.Name .. " (" .. level.Label .. ")", 12)
		p:SetAttribute("Level", levelId)
		local signPoint = noCollide(part(doorModel, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 18.5, 0), C.Gold, M.SmoothPlastic))
		signPoint.Transparency = 1
		billboard(signPoint, level.Emoji .. " " .. level.Label, level.Name, 9, 4.2, Color3.new(1, 1, 1), color)
		if level.RequiresUnlock then
			local lock = model(doorModel, "Lock")
			part(lock, "LockBody", Vector3.new(3, 2.6, 1), cf * CFrame.new(0, 6, -0.6), C.Gold, M.SmoothPlastic)
			local shackle = part(lock, "LockShackle", Vector3.new(0.5, 2.6, 2.4), cf * CFrame.new(0, 7.6, -0.6) * CFrame.Angles(0, math.rad(90), 0), C.Marble, M.Metal, Enum.PartType.Cylinder)
			shackle.CanCollide = false
			doorModel:SetAttribute("Locked", true)
		end
	end

	local signPoint = noCollide(part(arena, "SignPoint", Vector3.new(1, 1, 1), base * CFrame.new(0, 26, 0), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "🤖 AI ARENA", "Challenge 4 AI rivals", 26, 7, Color3.fromRGB(230, 230, 230), Color3.fromRGB(145, 145, 145))
	tag(signPoint, "Bob", { BobHeight = 0.6, BobSpeed = 0.9 })
end

---------------------------------------------------------------------------
-- 🛒 მაღაზია + მცველი ქანდაკებები
---------------------------------------------------------------------------
-- 🗿 მცველი ქანდაკებები (მაღაზიის ორივე მხარეს): ოქროს მეფე და ბროლის დამკა, განათებულ კვარცხლბეკზე
local function buildGuardian(parent: Instance, cf: CFrame, kind: string, skin: string, stack: number, color: Color3)
	local g = model(parent, "Guardian" .. kind)
	cylinder(g, "Pedestal", 1.6, 6.4, cf * CFrame.new(0, 0.8, 0), C.Indigo, M.SmoothPlastic)
	cylinder(g, "PedestalTop", 0.3, 6.8, cf * CFrame.new(0, 1.65, 0), C.Gold, M.SmoothPlastic)
	noCollide(cylinder(g, "PedestalGlow", 0.14, 7, cf * CFrame.new(0, 0.12, 0), color, M.SmoothPlastic))
	noCollide(cylinder(g, "PedestalLine", 0.1, 6.5, cf * CFrame.new(0, 1.1, 0), color, M.SmoothPlastic))
	local statue = decorPiece(g, kind, skin, if kind == "King" then 2.4 else 2.8, cf * CFrame.new(0, 1.8, 0), stack)
	for _, p in statue:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	local halo = ring(g, "Halo", (cf * CFrame.new(0, 2.4, 0)).Position, 3.6, 24, 0.22, 0.22, color)
	tag(halo, "Spin", { SpinSpeed = 35 })
	local lamp = noCollide(part(g, "Lamp", Vector3.new(0.2, 0.2, 0.2), cf * CFrame.new(0, 14, -3) * CFrame.Angles(math.rad(-75), 0, 0), color, M.SmoothPlastic))
	lamp.Transparency = 1
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Front
	spot.Angle = 40
	spot.Range = 18
	spot.Brightness = 3
	spot.Color = color:Lerp(Color3.new(1, 1, 1), 0.5)
	spot.Parent = lamp
	return g
end

local function buildShop(lobby: Instance)
	local shop = model(lobby, "Shop")
	local pos = LOBBY.ShopPosition
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	part(shop, "Floor", Vector3.new(26, 0.6, 16), cf * CFrame.new(0, 0.3, 0), C.Indigo, M.SmoothPlastic)
	part(shop, "Counter", Vector3.new(16, 3.6, 3.5), cf * CFrame.new(0, 2.4, -2), C.Marble, M.Marble)
	noCollide(part(shop, "CounterGlow", Vector3.new(16.2, 0.3, 3.7), cf * CFrame.new(0, 4.25, -2), C.Gold, M.SmoothPlastic))
	for _, x in { -8, 8 } do
		part(shop, "Post", Vector3.new(0.8, 10, 0.8), cf * CFrame.new(x, 5.6, 2.5), C.Gold, M.SmoothPlastic)
		part(shop, "PostFront", Vector3.new(0.8, 10, 0.8), cf * CFrame.new(x, 5.6, -4.5), C.Gold, M.SmoothPlastic)
	end
	for i = -3, 3 do
		local color = if i % 2 == 0 then C.Checkers else Color3.new(1, 1, 1)
		part(shop, "Awning", Vector3.new(2.4, 0.4, 9), cf * CFrame.new(i * 2.4, 10.9, -1) * CFrame.Angles(math.rad(-12), 0, 0), color, M.SmoothPlastic)
	end
	local counter = shop:FindFirstChild("Counter") :: BasePart
	prompt(counter, "Shop", "Open Shop", "🛒 Skins, Boards & Emotes", 12)
	local signPoint = noCollide(part(shop, "SignPoint", Vector3.new(1, 1, 1), cf * CFrame.new(0, 15, -1), C.Gold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "🛒 SHOP", "Skins • Boards • Emotes", 16, 5.5, Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))

	buildGuardian(shop, cf * CFrame.new(-11.5, 0, -1), "King", "GoldenRoyals", 1, C.Gold)
	buildGuardian(shop, cf * CFrame.new(11.5, 0, -1), "Dame", "CrystalSwarm", 2, C.NeonBlue)
end

---------------------------------------------------------------------------
-- 🏆 ლიდერბორდები
---------------------------------------------------------------------------
local function leaderboard(parent: Instance, name: string, title: string, cf: CFrame, c1: Color3, c2: Color3)
	local board = part(parent, name, Vector3.new(14, 11, 0.8), cf * CFrame.new(0, 7.5, 0), C.Indigo, M.SmoothPlastic)
	noCollide(part(parent, name .. "Frame", Vector3.new(14.6, 11.6, 0.6), cf * CFrame.new(0, 7.5, 0.2), C.Gold, M.SmoothPlastic))
	part(parent, name .. "Leg", Vector3.new(1, 2.2, 1), cf * CFrame.new(-5, 1.1, 0), C.Gold, M.SmoothPlastic)
	part(parent, name .. "Leg2", Vector3.new(1, 2.2, 1), cf * CFrame.new(5, 1.1, 0), C.Gold, M.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(560, 440)
	gui.LightInfluence = 0
	gui.Parent = board
	local t = label(gui, "Title", title, UDim2.new(1, -20, 0, 64), UDim2.new(0, 10, 0, 8))
	gradient(t, c1, c2)
	stroke(t, Color3.fromRGB(21, 21, 21), 3)
	local list = Instance.new("Frame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -30, 1, -90)
	list.Position = UDim2.new(0, 15, 0, 80)
	list.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local placeholder = label(list, "Loading", "Loading…", UDim2.new(1, 0, 0, 36), UDim2.new(), Enum.Font.GothamBold)
	placeholder.TextColor3 = Color3.fromRGB(192, 192, 192)
	return board
end

local function buildLeaderboards(lobby: Instance)
	local lb = model(lobby, "Leaderboards")
	local pos = LOBBY.LeaderboardPosition
	local base = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	part(lb, "Floor", Vector3.new(50, 0.6, 14), base * CFrame.new(0, 0.3, 0), C.Indigo, M.SmoothPlastic)
	leaderboard(lb, "TopWins", "🏆 TOP WINS", base * CFrame.new(-16, 0.6, 0) * CFrame.Angles(0, math.rad(12), 0), Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168))
	leaderboard(lb, "TopTrophies", "🏅 TOP TROPHIES", base * CFrame.new(0, 0.6, -1.5), Color3.fromRGB(239, 239, 239), Color3.fromRGB(155, 155, 155))
	leaderboard(lb, "BestCombo", "💥 BEST COMBO", base * CFrame.new(16, 0.6, 0) * CFrame.Angles(0, math.rad(-12), 0), Color3.fromRGB(232, 232, 232), Color3.fromRGB(130, 130, 130))
	local faction = leaderboard(lb, "FactionWar", "⚔️ FACTION WAR", base * CFrame.new(0, 12, -1.5), Color3.fromRGB(191, 191, 191), Color3.fromRGB(139, 139, 139))
	faction.Size = Vector3.new(22, 7, 0.8)
	local frame = lb:FindFirstChild("FactionWarFrame") :: BasePart
	frame.Size = Vector3.new(22.6, 7.6, 0.6)
	local legs = { lb:FindFirstChild("FactionWarLeg"), lb:FindFirstChild("FactionWarLeg2") }
	for _, l in legs do
		if l then
			l:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- 🎁 Daily სკივრი, 🎟️ Codes, ფანრები, Jump Pad-ები, დეკორი
---------------------------------------------------------------------------
local function buildSpawnArea(lobby: Instance)
	local area = model(lobby, "SpawnArea")
	local sp = LOBBY.SpawnPosition

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Shape = Enum.PartType.Cylinder
	spawn.Size = Vector3.new(0.4, 12, 12)
	spawn.CFrame = CFrame.new(sp.X, 0.2, sp.Z) * UPRIGHT
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = C.NeonPurple
	spawn.Material = M.SmoothPlastic
	spawn.Transparency = 0.35
	spawn.CanCollide = false
	spawn.Parent = area
	-- ✂️ Daily სკივრი და Codes დაფა მოხსნილია — ორივე HUD-ის მენიუშია (🎁 DAILY, 🎟️ CODES)
end

local function buildDecor(lobby: Instance)
	local decor = folder(lobby, "Decor")
	local R = LOBBY.Radius

	-- 🏮 ფანრები
	for i = 0, 11 do
		local a = math.rad(i * 30 + 15)
		local pos = Vector3.new(math.cos(a) * (R - 8), 0, math.sin(a) * (R - 8))
		cylinder(decor, "LampPost", 10, 0.7, CFrame.new(pos + Vector3.new(0, 5, 0)), C.Indigo, M.SmoothPlastic)
		cylinder(decor, "LampCap", 0.5, 2.2, CFrame.new(pos + Vector3.new(0, 10.2, 0)), C.Gold, M.SmoothPlastic)
		local bulb = noCollide(ballPart(decor, "LampBulb", 1.8, pos + Vector3.new(0, 11.2, 0), C.Warm, M.SmoothPlastic))
		light(bulb, C.Warm, 26, 1.4)
	end

	-- 🗿 გიგანტური ფიგურები + 🎈 Jump Pad-ები (დიაგონალებზე)
	local giants = {
		{ Kind = "Rook", Angle = 45, Scale = 6 },
		{ Kind = "Knight", Angle = 135, Scale = 6 },
		{ Kind = "Dame", Angle = 225, Scale = 5, Stack = 2 },
		{ Kind = "Queen", Angle = 315, Scale = 5.5 },
	}
	for _, g in giants do
		local a = math.rad(g.Angle)
		local pos = Vector3.new(math.cos(a) * (R - 18), 0, math.sin(a) * (R - 18))
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		decorPiece(decor, g.Kind, "Classic", g.Scale, cf, g.Stack)
	end
end

---------------------------------------------------------------------------
-- 👑 VIP Lounge (მცურავი კუნძული პორტალის უკან) + შესასვლელი Pad ლობიში
---------------------------------------------------------------------------
local function buildVIP(lobby: Instance)
	local vipGold = Color3.fromRGB(205, 205, 205)
	-- 🟡 Pad ლობიში
	local padPos = LOBBY.VIPPadPosition
	local padModel = model(lobby, "VIPPad")
	local pad = cylinder(padModel, "Pad", 0.6, 8, CFrame.new(padPos + Vector3.new(0, 0.3, 0)), vipGold, M.SmoothPlastic)
	cylinder(padModel, "Rim", 0.4, 9, CFrame.new(padPos + Vector3.new(0, 0.2, 0)), C.Marble, M.SmoothPlastic)
	sparkles(pad, vipGold, 14, 0.5)
	light(pad, vipGold, 16, 1.5)
	prompt(pad, "VIPLounge", "Enter", "👑 VIP Lounge", 10)
	local sp = noCollide(part(padModel, "SignPoint", Vector3.new(1, 1, 1), CFrame.new(padPos + Vector3.new(0, 7, 0)), vipGold, M.SmoothPlastic))
	sp.Transparency = 1
	billboard(sp, "👑 VIP LOUNGE", "VIP Club members only", 12, 4, Color3.fromRGB(249, 249, 249), vipGold)
	tag(sp, "Bob", { BobHeight = 0.5, BobSpeed = 1.2 })

	-- 🏝️ Lounge კუნძული
	local pos = LOBBY.VIPLoungePosition
	local lounge = model(lobby, "VIPLounge")
	cylinder(lounge, "Floor", 2, 64, CFrame.new(pos - Vector3.new(0, 1, 0)), Color3.fromRGB(36, 36, 36), M.Marble)
	cylinder(lounge, "Inlay", 0.1, 40, CFrame.new(pos + Vector3.new(0, 0.02, 0)), vipGold, M.Foil)
	cylinder(lounge, "Rock", 10, 56, CFrame.new(pos - Vector3.new(0, 7, 0)), C.RockDark, M.Slate)
	cylinder(lounge, "Rock2", 12, 30, CFrame.new(pos - Vector3.new(0, 16, 0)), C.Rock, M.Slate)
	ring(lounge, "Glow", pos + Vector3.new(0, 0.1, 0), 32.3, 48, 1, 0.3, vipGold)
	for i = 0, 39 do
		local a = (i + 0.5) / 40 * math.pi * 2
		local p = pos + Vector3.new(math.cos(a) * 32.8, 1.6, math.sin(a) * 32.8)
		part(lounge, "Rail", Vector3.new(2 * math.pi * 32.8 / 40 * 1.03, 3.2, 1), CFrame.lookAt(p, pos + Vector3.new(0, 1.6, 0)), vipGold, M.SmoothPlastic)
	end
	-- 🛋️ დივნები
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		local cpos = pos + Vector3.new(math.cos(a) * 24, 0, math.sin(a) * 24)
		local cf = CFrame.lookAt(cpos, pos)
		part(lounge, "Sofa", Vector3.new(8, 1.6, 3), cf * CFrame.new(0, 0.8, 0), Color3.fromRGB(70, 70, 70), M.Fabric)
		part(lounge, "SofaBack", Vector3.new(8, 2.6, 0.8), cf * CFrame.new(0, 2.1, 1.3), Color3.fromRGB(60, 60, 60), M.Fabric)
		local orb = noCollide(ballPart(lounge, "Orb", 1.6, (cf * CFrame.new(5, 3.5, 0)).Position, vipGold, M.SmoothPlastic))
		light(orb, vipGold, 20, 1.2)
	end
	-- 🗿 ოქროს ფიგურები
	decorPiece(lounge, "King", "GoldenRoyals", 3, CFrame.new(pos + Vector3.new(-14, 0, -14)) * CFrame.Angles(0, math.rad(45), 0))
	decorPiece(lounge, "Dame", "CrystalSwarm", 3, CFrame.new(pos + Vector3.new(14, 0, -14)), 2)
	local sparkleZone = noCollide(part(lounge, "SparkleZone", Vector3.new(60, 20, 60), CFrame.new(pos + Vector3.new(0, 10, 0)), vipGold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	sparkles(sparkleZone, Color3.fromRGB(228, 228, 228), 18, 0.4)
	local signPoint = noCollide(part(lounge, "SignPoint", Vector3.new(1, 1, 1), CFrame.new(pos + Vector3.new(0, 22, 0)), vipGold, M.SmoothPlastic))
	signPoint.Transparency = 1
	billboard(signPoint, "👑 VIP LOUNGE", "Thank you for supporting the game! 💖", 24, 7, Color3.fromRGB(249, 249, 249), vipGold)

	-- 🚪 გასასვლელი
	local exitPos = pos + Vector3.new(0, 0, 26)
	local exit = cylinder(lounge, "ExitPad", 0.5, 6, CFrame.new(exitPos + Vector3.new(0, 0.25, 0)), C.NeonPurple, M.SmoothPlastic)
	prompt(exit, "LeaveLounge", "Return", "🏝️ Back to the lobby", 10)

	-- 💺 ოქროს მაგიდა
	local t = LobbyBuilder.BuildTable(lounge, "VIPTable", CFrame.new(pos + Vector3.new(0, 0, -2)), "VIP", "Lobby")
	for _, d in t:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "TableTrim" or d.Name == "Pedestal" or d.Name == "BackGlow") then
			d.Color = vipGold
			d.Material = M.Foil
		end
	end
	local status = t:FindFirstChild("StatusPoint")
	local title = status and status:FindFirstChild("Status") and status.Status:FindFirstChild("Title")
	if title then
		title.Text = "👑 VIP TABLE"
	end
	return t
end

function LobbyBuilder.GetLoungeCFrame(): CFrame
	local pos = LOBBY.VIPLoungePosition
	return CFrame.lookAt(pos + Vector3.new(0, 3, 20), pos + Vector3.new(0, 3, 0))
end

---------------------------------------------------------------------------
-- 🏟️ არენა (Quick Match / Bot მატჩებისთვის)
---------------------------------------------------------------------------
function LobbyBuilder.BuildArena(index: number)
	local cfg = GameConfig.Arena
	local arenas = workspace:FindFirstChild("Arenas") or folder(workspace, "Arenas")
	local col = (index - 1) % cfg.PerRow
	local row = (index - 1) // cfg.PerRow
	local pos = cfg.Origin + Vector3.new(col * cfg.Spacing, 0, row * cfg.Spacing)

	local arena = model(arenas, "Arena" .. index)
	cylinder(arena, "Platform", 3, 64, CFrame.new(pos - Vector3.new(0, 1.5, 0)), C.TileDark, M.SmoothPlastic)
	cylinder(arena, "Rock", 10, 54, CFrame.new(pos - Vector3.new(0, 8, 0)), C.Rock, M.Slate)
	cylinder(arena, "Rock2", 10, 30, CFrame.new(pos - Vector3.new(0, 16, 0)), C.RockDark, M.Slate)
	ring(arena, "EdgeGlow", pos + Vector3.new(0, 0.05, 0), 32.2, 48, 1, 0.3, C.NeonPurple)
	local fenceSegs = 40
	for i = 0, fenceSegs - 1 do
		local a = (i + 0.5) / fenceSegs * math.pi * 2
		local p = pos + Vector3.new(math.cos(a) * 32.6, 1.6, math.sin(a) * 32.6)
		local cf = CFrame.lookAt(p, pos + Vector3.new(0, 1.6, 0))
		part(arena, "Rail", Vector3.new(2 * math.pi * 32.6 / fenceSegs * 1.03, 3.2, 1), cf, C.Marble, M.SmoothPlastic)
	end
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		local p = pos + Vector3.new(math.cos(a) * 25, 0, math.sin(a) * 25)
		cylinder(arena, "Pillar", 16, 2.4, CFrame.new(p + Vector3.new(0, 8, 0)), C.Marble, M.Marble)
		local orb = noCollide(ballPart(arena, "Orb", 3, p + Vector3.new(0, 17.5, 0), if i % 2 == 0 then C.NeonBlue else C.NeonPink, M.SmoothPlastic))
		light(orb, orb.Color, 40, 1.6)
		sparkles(orb, orb.Color, 6, 0.5)
	end
	local sparkleZone = noCollide(part(arena, "SparkleZone", Vector3.new(60, 24, 60), CFrame.new(pos + Vector3.new(0, 12, 0)), C.Gold, M.SmoothPlastic))
	sparkleZone.Transparency = 1
	sparkles(sparkleZone, Color3.fromRGB(227, 227, 227), 10, 0.35)

	local t = LobbyBuilder.BuildTable(arena, "Table", CFrame.new(pos), "A" .. index, "Arena")
	return t
end

---------------------------------------------------------------------------
-- მთავარი
---------------------------------------------------------------------------
function LobbyBuilder.Build()
	-- ძველი/სტანდარტული ობიექტების გასუფთავება (Baseplate შაბლონიდან)
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	for _, d in workspace:GetChildren() do
		if d:IsA("SpawnLocation") then
			d:Destroy()
		end
	end
	local old = workspace:FindFirstChild("Lobby")
	if old then
		old:Destroy()
	end

	pcall(function()
		workspace.FallenPartsDestroyHeight = -400
	end)

	local lobby = folder(workspace, "Lobby")
	buildIsland(lobby)
	buildCenter(lobby)
	local tables = buildTables(lobby)
	buildPortal(lobby)
	buildBotArena(lobby)
	buildShop(lobby)
	-- buildLeaderboards(lobby) -- ✂️ მოხსნილია (ზედმეტი)
	buildSpawnArea(lobby)
	buildDecor(lobby)
	table.insert(tables, buildVIP(lobby))

	LobbyBuilder.Tables = tables
	return lobby, tables
end

function LobbyBuilder.GetSpawnCFrame(): CFrame
	local sp = LOBBY.SpawnPosition
	return CFrame.lookAt(sp + Vector3.new(0, 3, 0), Vector3.new(0, 3, 0))
end

return LobbyBuilder
