--[[
	PieceFactory — Chess VS Checkers!
	3D ფიგურების აწყობა Part-ებიდან (SmoothPlastic + Neon აქცენტები), სკინების მიხედვით.

	PieceFactory.Build(kind, skinId?, options?) → Model
	  kind    = "King" | "Queen" | "Rook" | "Bishop" | "Knight" | "Pawn" | "Man" | "Dame"
	  options = { Stack = 1|2, Decor = bool (ანკერირებული, შეჯახებადი — ლობის დეკორაციისთვის), Scale = number }

	მოდელის PrimaryPart = "Root" (ქვედა ცენტრი). ფიგურის „წინა მხარე“ = -Z.
	ზომა გათვლილია 2-სტადიან უჯრაზე (scale 1).
]]

local PieceFactory = {}

local M = Enum.Material

PieceFactory.Skins = {
	Chess = {
		Classic = {
			Name = "Ivory",
			Shine = 0.05,
			Body = Color3.fromRGB(242, 234, 216), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(30, 70, 78), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(30, 70, 78), AccentMat = M.SmoothPlastic,
		},
		NeonCyber = {
			Name = "Gunmetal",
			Shine = 0.08,
			Body = Color3.fromRGB(72, 76, 82), BodyMat = M.Metal,
			Trim = Color3.fromRGB(24, 24, 26), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(24, 24, 26), AccentMat = M.SmoothPlastic,
		},
		CandyPop = {
			Name = "Obsidian",
			Shine = 0.1,
			Body = Color3.fromRGB(22, 22, 24), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(96, 96, 100), TrimMat = M.Metal,
			Accent = Color3.fromRGB(96, 96, 100), AccentMat = M.Metal,
		},
		RoboRoyals = {
			Name = "Iron Guard",
			Shine = 0.03,
			Body = Color3.fromRGB(104, 94, 84), BodyMat = M.CorrodedMetal,
			Trim = Color3.fromRGB(34, 32, 30), TrimMat = M.Metal,
			Accent = Color3.fromRGB(34, 32, 30), AccentMat = M.Metal,
		},
		GalaxyRoyals = {
			Name = "Granite",
			Body = Color3.fromRGB(128, 124, 118), BodyMat = M.Granite,
			Trim = Color3.fromRGB(42, 40, 38), TrimMat = M.Slate,
			Accent = Color3.fromRGB(42, 40, 38), AccentMat = M.Slate,
		},
		GoldenRoyals = {
			Name = "Royal Bronze",
			Shine = 0.06,
			Body = Color3.fromRGB(138, 96, 60), BodyMat = M.Metal,
			Trim = Color3.fromRGB(30, 26, 24), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(30, 26, 24), AccentMat = M.SmoothPlastic,
		},
	},
	Checkers = {
		Classic = {
			Name = "Ebony",
			Shine = 0.06,
			Body = Color3.fromRGB(28, 26, 26), BodyMat = M.SmoothPlastic,
			Trim = Color3.fromRGB(128, 32, 44), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(128, 32, 44), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(236, 228, 208),
		},
		JellyDrops = {
			Name = "Slate",
			Body = Color3.fromRGB(54, 58, 62), BodyMat = M.Slate,
			Trim = Color3.fromRGB(130, 134, 138), TrimMat = M.Metal,
			Accent = Color3.fromRGB(130, 134, 138), AccentMat = M.Metal,
			Crown = Color3.fromRGB(200, 200, 204),
		},
		DonutSquad = {
			Name = "Bronze Legion",
			Shine = 0.05,
			Body = Color3.fromRGB(118, 80, 48), BodyMat = M.Metal,
			Trim = Color3.fromRGB(38, 30, 24), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(38, 30, 24), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(196, 160, 116),
		},
		LavaLamp = {
			Name = "Mahogany",
			Body = Color3.fromRGB(98, 42, 30), BodyMat = M.Wood,
			Trim = Color3.fromRGB(40, 22, 16), TrimMat = M.Wood,
			Accent = Color3.fromRGB(40, 22, 16), AccentMat = M.Wood,
			Crown = Color3.fromRGB(236, 228, 208),
		},
		CosmicDiscs = {
			Name = "Carbon",
			Shine = 0.04,
			Body = Color3.fromRGB(34, 35, 38), BodyMat = M.DiamondPlate,
			Trim = Color3.fromRGB(110, 30, 36), TrimMat = M.SmoothPlastic,
			Accent = Color3.fromRGB(110, 30, 36), AccentMat = M.SmoothPlastic,
			Crown = Color3.fromRGB(220, 220, 224),
		},
		CrystalSwarm = {
			Name = "Iron Shield",
			Shine = 0.05,
			Body = Color3.fromRGB(82, 86, 90), BodyMat = M.DiamondPlate,
			Trim = Color3.fromRGB(28, 28, 30), TrimMat = M.Metal,
			Accent = Color3.fromRGB(28, 28, 30), AccentMat = M.Metal,
			Crown = Color3.fromRGB(176, 178, 182),
		},
	},
}

local CHESS_KINDS = { King = true, Queen = true, Rook = true, Bishop = true, Knight = true, Pawn = true }

---------------------------------------------------------------------------
-- დამხმარეები
---------------------------------------------------------------------------
local function newPart(model: Model, root: BasePart, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	local w = Instance.new("WeldConstraint")
	w.Part0 = root
	w.Part1 = p
	w.Parent = p
	return p
end

local UP = CFrame.Angles(0, 0, math.rad(90))

local function cyl(model, root, name, height, diameter, y, color, material)
	return newPart(model, root, name, Vector3.new(height, diameter, diameter), CFrame.new(0, y, 0) * UP, color, material, Enum.PartType.Cylinder)
end

local function ball(model, root, name, diameter, pos: Vector3, color, material)
	return newPart(model, root, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function ellipsoid(model, root, name, size: Vector3, cf: CFrame, color, material)
	local p = newPart(model, root, name, size, cf, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- ფუძე: ფართო ძირი + თხელი ფერადი ზოლი + საფეხური
local function chessBase(model, root, s, width)
	cyl(model, root, "Base", 0.22, width, 0.11, s.Body, s.BodyMat)
	cyl(model, root, "BaseTrim", 0.07, width + 0.03, 0.255, s.Trim, s.TrimMat)
	cyl(model, root, "BaseStep", 0.16, width * 0.8, 0.37, s.Body, s.BodyMat)
end

-- ელიფსოიდი ვერტიკალურად (მრგვალი, გლუვი ფორმებისთვის)
local function bulb(model, root, name, w: number, h: number, y: number, color, material)
	return ellipsoid(model, root, name, Vector3.new(w, h, w), CFrame.new(0, y, 0), color, material)
end

---------------------------------------------------------------------------
-- ♟️ ჭადრაკის ფიგურები (გლუვი, კლასიკური „სტაუნტონის“ სტილი)
-- სიმაღლეები: პაიკი 2.0 · ეტლი 2.5 · მხედარი 2.5 · კუ 3.1 · ლაზიერი 3.2 · მეფე 3.8
---------------------------------------------------------------------------
local Builders = {}

function Builders.Pawn(model, root, s)
	chessBase(model, root, s, 1.3)
	bulb(model, root, "Stem", 0.66, 1.15, 0.86, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 0.86, 1.3, s.Trim, s.TrimMat)
	cyl(model, root, "Neck", 0.08, 0.6, 1.38, s.Body, s.BodyMat)
	ball(model, root, "Head", 0.74, Vector3.new(0, 1.66, 0), s.Body, s.BodyMat)
end

function Builders.Rook(model, root, s)
	chessBase(model, root, s, 1.45)
	cyl(model, root, "Tower", 0.95, 0.98, 0.92, s.Body, s.BodyMat)
	cyl(model, root, "TowerTop", 0.45, 0.9, 1.6, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 1.1, 1.86, s.Trim, s.TrimMat)
	cyl(model, root, "Top", 0.38, 1.18, 2.09, s.Body, s.BodyMat)
	cyl(model, root, "Hollow", 0.03, 0.66, 2.285, s.Trim, s.TrimMat)
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		newPart(model, root, "Merlon", Vector3.new(0.34, 0.28, 0.34),
			CFrame.new(math.cos(a) * 0.4, 2.42, math.sin(a) * 0.4) * CFrame.Angles(0, -a, 0), s.Body, s.BodyMat)
	end
end

function Builders.Knight(model, root, s)
	chessBase(model, root, s, 1.45)
	cyl(model, root, "Body", 0.42, 0.9, 0.66, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.08, 1.0, 0.9, s.Trim, s.TrimMat)
	-- კისერი და თავი (წინ = -Z)
	newPart(model, root, "Neck", Vector3.new(0.62, 1.1, 0.8), CFrame.new(0, 1.42, 0.1) * CFrame.Angles(math.rad(-12), 0, 0), s.Body, s.BodyMat)
	newPart(model, root, "Head", Vector3.new(0.6, 0.5, 0.95), CFrame.new(0, 1.9, -0.32) * CFrame.Angles(math.rad(24), 0, 0), s.Body, s.BodyMat)
	ellipsoid(model, root, "Muzzle", Vector3.new(0.52, 0.4, 0.5), CFrame.new(0, 1.7, -0.72), s.Body, s.BodyMat)
	newPart(model, root, "Mane", Vector3.new(0.18, 1.2, 0.26), CFrame.new(0, 1.62, 0.5) * CFrame.Angles(math.rad(-14), 0, 0), s.Trim, s.TrimMat)
	for _, x in { -0.18, 0.18 } do
		local ear = newPart(model, root, "Ear", Vector3.new(0.12, 0.3, 0.2), CFrame.new(x, 2.28, 0.02), s.Body, s.BodyMat)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Parent = ear
		ball(model, root, "Eye", 0.11, Vector3.new(x * 1.65, 2.0, -0.3), Color3.fromRGB(20, 20, 20), M.SmoothPlastic)
	end
end

function Builders.Bishop(model, root, s)
	chessBase(model, root, s, 1.45)
	bulb(model, root, "Stem", 0.72, 1.7, 1.15, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.09, 0.96, 1.86, s.Trim, s.TrimMat)
	cyl(model, root, "Neck", 0.1, 0.62, 1.95, s.Body, s.BodyMat)
	bulb(model, root, "Mitre", 0.82, 1.1, 2.48, s.Body, s.BodyMat)
	newPart(model, root, "Slit", Vector3.new(0.08, 0.5, 0.86), CFrame.new(0, 2.58, 0) * CFrame.Angles(0, 0, math.rad(35)), s.Trim, s.TrimMat)
	ball(model, root, "Tip", 0.24, Vector3.new(0, 3.06, 0), s.Body, s.BodyMat)
end

function Builders.Queen(model, root, s)
	chessBase(model, root, s, 1.6)
	bulb(model, root, "Stem", 0.8, 2.0, 1.25, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.09, 1.04, 2.16, s.Trim, s.TrimMat)
	cyl(model, root, "Cup", 0.22, 0.8, 2.3, s.Body, s.BodyMat)
	cyl(model, root, "CupTop", 0.16, 0.98, 2.48, s.Body, s.BodyMat)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		ball(model, root, "Coronet", 0.2, Vector3.new(math.cos(a) * 0.44, 2.66, math.sin(a) * 0.44), s.Body, s.BodyMat)
	end
	bulb(model, root, "Dome", 0.66, 0.42, 2.62, s.Body, s.BodyMat)
	ball(model, root, "Top", 0.26, Vector3.new(0, 2.95, 0), s.Trim, s.TrimMat)
end

function Builders.King(model, root, s)
	chessBase(model, root, s, 1.65)
	bulb(model, root, "Stem", 0.86, 2.2, 1.35, s.Body, s.BodyMat)
	cyl(model, root, "Collar", 0.1, 1.1, 2.36, s.Trim, s.TrimMat)
	cyl(model, root, "Cup", 0.24, 0.84, 2.52, s.Body, s.BodyMat)
	cyl(model, root, "CupTop", 0.16, 1.02, 2.71, s.Body, s.BodyMat)
	bulb(model, root, "Dome", 0.84, 0.5, 2.8, s.Body, s.BodyMat)
	newPart(model, root, "CrossV", Vector3.new(0.22, 0.78, 0.22), CFrame.new(0, 3.38, 0), s.Trim, s.TrimMat)
	newPart(model, root, "CrossH", Vector3.new(0.6, 0.2, 0.22), CFrame.new(0, 3.46, 0), s.Trim, s.TrimMat)
end

---------------------------------------------------------------------------
-- 🔴 შაშის ქვები
---------------------------------------------------------------------------
local DISC_H = 0.42

local function checkerDisc(model, root, s, y0, index)
	local suffix = tostring(index)
	cyl(model, root, "Disc" .. suffix, DISC_H, 1.7, y0 + DISC_H / 2, s.Body, s.BodyMat)
	cyl(model, root, "DiscGlow" .. suffix, 0.07, 1.73, y0 + DISC_H / 2, s.Accent, s.AccentMat)
	cyl(model, root, "DiscTop" .. suffix, 0.04, 1.3, y0 + DISC_H + 0.01, s.Crown or s.Trim, s.TrimMat)
	cyl(model, root, "DiscTopIn" .. suffix, 0.045, 1.14, y0 + DISC_H + 0.012, s.Body, s.BodyMat)
	cyl(model, root, "DiscInner" .. suffix, 0.05, 0.62, y0 + DISC_H + 0.02, s.Body, s.BodyMat)
end

local function dameCrown(model, root, s, y0)
	local crownColor = s.Crown or Color3.fromRGB(210, 210, 214)
	cyl(model, root, "CrownBand", 0.2, 0.92, y0 + 0.1, crownColor, M.SmoothPlastic)
	for i = 0, 4 do
		local a = math.rad(i * 72)
		local x, z = math.cos(a) * 0.38, math.sin(a) * 0.38
		newPart(model, root, "CrownSpike", Vector3.new(0.16, 0.34, 0.16), CFrame.new(x, y0 + 0.36, z) * CFrame.Angles(0, -a, 0), crownColor, M.SmoothPlastic)
		ball(model, root, "CrownGem", 0.13, Vector3.new(x, y0 + 0.56, z), s.Accent, s.AccentMat or M.SmoothPlastic)
	end
end

local function buildChecker(model, root, s, kind, stack)
	for i = 1, stack do
		checkerDisc(model, root, s, (i - 1) * (DISC_H + 0.02), i)
	end
	if kind == "Dame" then
		dameCrown(model, root, s, stack * (DISC_H + 0.02) + 0.02)
	end
end

---------------------------------------------------------------------------
-- საჯარო API
---------------------------------------------------------------------------
function PieceFactory.GetSkin(side: string, skinId: string?)
	local list = PieceFactory.Skins[side]
	return list[skinId or "Classic"] or list.Classic
end

function PieceFactory.Build(kind: string, skinId: string?, options)
	options = options or {}
	local side = if CHESS_KINDS[kind] then "Chess" else "Checkers"
	local skin = PieceFactory.GetSkin(side, skinId)

	local model = Instance.new("Model")
	model.Name = kind
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Side", side)

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.CFrame = CFrame.new(0, 0, 0)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Parent = model
	model.PrimaryPart = root

	if side == "Chess" then
		Builders[kind](model, root, skin)
	else
		buildChecker(model, root, skin, kind, options.Stack or 1)
	end

	-- ✨ ოდნავ პრიალა (ნამდვილი ფიგურების მსგავსად)
	if skin.Shine then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d ~= root then
				d.Reflectance = skin.Shine
			end
		end
	end

	if options.Decor then
		for _, d in model:GetDescendants() do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.Massless = false
				d.CanCollide = d.Name ~= "Root"
				d.CanTouch = false
				d.CanQuery = false
			end
		end
	end

	if options.Scale and options.Scale ~= 1 then
		model:ScaleTo(options.Scale)
	end
	return model
end

return PieceFactory
