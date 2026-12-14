--[[
	EffectsController — Chess VS Checkers!
	ვიზუალური ეფექტები (მხოლოდ კლიენტზე):
	  • FloatText  — „BONK!“, „CRACK!“, „CRUSHED!“ ამომხტარი ტექსტი
	  • Burst      — ნაწილაკების აფეთქება: Stars, Sparkle, Poof, Energy, Swirl, Bees
	  • Confetti   — ფერადი ქაღალდები (ფიზიკით ხტუნავენ დაფაზე)
	  • Shards     — ფარის მინის ნამსხვრევები
	  • Beam       — სინათლის სვეტი (King Me!, Promotion)
	  • Fireworks  — ფეიერვერკი გამარჯვებისას
]]

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local EffectsController = {}
EffectsController.ShowTexts = false
EffectsController.Enabled = true

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"

local OUTLINE = Color3.fromRGB(21, 21, 21)
local CONFETTI_COLORS = {
	Color3.fromRGB(207, 207, 207), Color3.fromRGB(125, 125, 125), Color3.fromRGB(145, 145, 145),
	Color3.fromRGB(159, 159, 159), Color3.fromRGB(137, 137, 137), Color3.fromRGB(160, 160, 160),
}

local GRADIENTS = {
	Gold = { Color3.fromRGB(249, 249, 249), Color3.fromRGB(168, 168, 168) },
	Red = { Color3.fromRGB(240, 240, 240), Color3.fromRGB(117, 117, 117) },
	Blue = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(155, 155, 155) },
	Green = { Color3.fromRGB(241, 241, 241), Color3.fromRGB(148, 148, 148) },
	Purple = { Color3.fromRGB(230, 230, 230), Color3.fromRGB(121, 121, 121) },
	Cyan = { Color3.fromRGB(248, 248, 248), Color3.fromRGB(170, 170, 170) },
	Pink = { Color3.fromRGB(239, 239, 239), Color3.fromRGB(151, 151, 151) },
}

local folder: Folder

local function holder(position: Vector3, lifetime: number): Part
	local p = Instance.new("Part")
	p.Name = "FX"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.5, 0.5, 0.5)
	p.Position = position
	p.Parent = folder
	Debris:AddItem(p, lifetime)
	return p
end

function EffectsController.Init()
	folder = workspace:FindFirstChild("CvCEffects") or Instance.new("Folder")
	folder.Name = "CvCEffects"
	folder.Parent = workspace
end

---------------------------------------------------------------------------
-- ტექსტი
---------------------------------------------------------------------------
function EffectsController.FloatText(position: Vector3, text: string, gradient: string?, size: number?, duration: number?)
	if not EffectsController.ShowTexts then
		return -- ✂️ წარწერები დაფაზე გამორთულია: თამაშს ხელს არ უშლის
	end
	if not EffectsController.Enabled then
		return
	end
	duration = duration or 1.2
	local p = holder(position, duration + 0.2)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromScale(size or 6, (size or 6) * 0.35)
	bb.StudsOffset = Vector3.new(0, 2, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = p
	bb.Parent = p
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Rotation = math.random(-8, 8)
	label.Parent = bb
	local g = Instance.new("UIGradient")
	local c = GRADIENTS[gradient or "Gold"] or GRADIENTS.Gold
	g.Color = ColorSequence.new(c[1], c[2])
	g.Rotation = 90
	g.Parent = label
	local s = Instance.new("UIStroke")
	s.Color = OUTLINE
	s.Thickness = 3
	s.Parent = label
	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = label
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(bb, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 5, 0) }):Play()
	task.delay(duration * 0.6, function()
		TweenService:Create(label, TweenInfo.new(duration * 0.4), { TextTransparency = 1 }):Play()
		TweenService:Create(s, TweenInfo.new(duration * 0.4), { Transparency = 1 }):Play()
	end)
end

---------------------------------------------------------------------------
-- ნაწილაკები
---------------------------------------------------------------------------
local PRESETS = {
	Stars = { Texture = SPARKLE, Colors = { Color3.fromRGB(233, 233, 233), Color3.fromRGB(186, 186, 186) }, Count = 26, Speed = { 8, 16 }, Size = 0.9, Life = { 0.5, 0.9 }, Gravity = -20 },
	Sparkle = { Texture = SPARKLE, Colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(203, 203, 203) }, Count = 20, Speed = { 3, 7 }, Size = 0.6, Life = { 0.6, 1.1 }, Gravity = 2 },
	Poof = { Texture = SMOKE, Colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(218, 218, 218) }, Count = 14, Speed = { 3, 6 }, Size = 2.2, Life = { 0.5, 0.8 }, Gravity = 0 },
	Energy = { Texture = SPARKLE, Colors = { Color3.fromRGB(218, 218, 218), Color3.fromRGB(164, 164, 164) }, Count = 30, Speed = { 2, 5 }, Size = 0.7, Life = { 0.8, 1.2 }, Gravity = 10 },
	Swirl = { Texture = SPARKLE, Colors = { Color3.fromRGB(195, 195, 195), Color3.fromRGB(106, 106, 106) }, Count = 30, Speed = { 4, 8 }, Size = 0.8, Life = { 0.5, 0.9 }, Gravity = 0 },
	Bees = { Texture = SPARKLE, Colors = { Color3.fromRGB(210, 210, 210), Color3.fromRGB(155, 155, 155) }, Count = 34, Speed = { 10, 18 }, Size = 0.7, Life = { 0.4, 0.7 }, Gravity = 0 },
	Fire = { Texture = FIRE, Colors = { Color3.fromRGB(203, 203, 203), Color3.fromRGB(128, 128, 128) }, Count = 18, Speed = { 4, 8 }, Size = 1.4, Life = { 0.4, 0.7 }, Gravity = 8 },
	Goo = { Texture = SMOKE, Colors = { Color3.fromRGB(219, 219, 219), Color3.fromRGB(164, 164, 164) }, Count = 16, Speed = { 3, 6 }, Size = 1.2, Life = { 0.5, 0.9 }, Gravity = -15 },
	Ice = { Texture = SPARKLE, Colors = { Color3.fromRGB(245, 245, 245), Color3.fromRGB(200, 200, 200) }, Count = 24, Speed = { 3, 7 }, Size = 0.7, Life = { 0.6, 1 }, Gravity = -5 },
	Bubbles = { Texture = SPARKLE, Colors = { Color3.fromRGB(230, 230, 230), Color3.fromRGB(182, 182, 182) }, Count = 22, Speed = { 2, 5 }, Size = 1.4, Life = { 0.9, 1.5 }, Gravity = 6 },
	Rainbow = {
		Texture = SPARKLE,
		Sequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(118, 118, 118)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(181, 181, 181)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(224, 224, 224)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(158, 158, 158)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(135, 135, 135)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(127, 127, 127)),
		}),
		Colors = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
		Count = 36,
		Speed = { 8, 15 },
		Size = 0.9,
		Life = { 0.6, 1 },
		Gravity = -10,
	},
}

function EffectsController.Burst(position: Vector3, kind: string, scale: number?)
	if not EffectsController.Enabled then
		return
	end
	local preset = PRESETS[kind] or PRESETS.Stars
	scale = scale or 1
	local p = holder(position, preset.Life[2] + 0.5)
	local e = Instance.new("ParticleEmitter")
	e.Texture = preset.Texture
	e.Color = preset.Sequence or ColorSequence.new(preset.Colors[1], preset.Colors[2])
	e.LightEmission = 0.8
	e.LightInfluence = 0
	e.Rate = 0
	e.Lifetime = NumberRange.new(preset.Life[1], preset.Life[2])
	e.Speed = NumberRange.new(preset.Speed[1] * scale, preset.Speed[2] * scale)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, preset.Gravity, 0)
	e.Drag = 2
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-200, 200)
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, preset.Size * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new(0, 1)
	e.Parent = p
	e:Emit(math.floor(preset.Count * scale))
end

-- 🎉 ფერადი კონფეტი (ფიზიკით)
function EffectsController.Confetti(position: Vector3, count: number?, power: number?)
	if not EffectsController.Enabled then
		return
	end
	power = power or 1
	for i = 1, count or 24 do
		local c = Instance.new("Part")
		c.Name = "Confetti"
		c.Size = Vector3.new(0.35, 0.05, 0.22)
		c.Color = CONFETTI_COLORS[(i % #CONFETTI_COLORS) + 1]
		c.Material = Enum.Material.SmoothPlastic
		c.CanQuery = false
		c.CanTouch = false
		c.CanCollide = true
		c.Massless = true
		c.CFrame = CFrame.new(position) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		c.Parent = folder
		local dir = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5).Unit
		c.AssemblyLinearVelocity = dir * math.random(6, 14) * power + Vector3.new(0, math.random(16, 26) * power, 0)
		c.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), math.random(-20, 20), math.random(-20, 20))
		Debris:AddItem(c, 3 + math.random())
	end
end

-- 🛡️ მინის ნამსხვრევები
function EffectsController.Shards(position: Vector3, color: Color3?)
	if not EffectsController.Enabled then
		return
	end
	for _ = 1, 12 do
		local s = Instance.new("Part")
		s.Name = "Shard"
		s.Size = Vector3.new(0.3, 0.3, 0.06)
		s.Color = color or Color3.fromRGB(194, 194, 194)
		s.Material = Enum.Material.SmoothPlastic
		s.Transparency = 0.2
		s.CanQuery = false
		s.CanTouch = false
		s.CanCollide = false
		s.CFrame = CFrame.new(position + Vector3.new(0, 1.2, 0)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		s.Parent = folder
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5).Unit
		s.AssemblyLinearVelocity = dir * math.random(10, 18)
		s.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), math.random(-15, 15), 0)
		TweenService:Create(s, TweenInfo.new(0.8), { Transparency = 1 }):Play()
		Debris:AddItem(s, 0.9)
	end
end

-- ✨ სინათლის სვეტი
function EffectsController.Beam(position: Vector3, color: Color3, height: number?)
	if not EffectsController.Enabled then
		return
	end
	height = height or 14
	local b = Instance.new("Part")
	b.Name = "Beam"
	b.Shape = Enum.PartType.Cylinder
	b.Size = Vector3.new(height, 1.6, 1.6)
	b.CFrame = CFrame.new(position + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	b.Material = Enum.Material.SmoothPlastic
	b.Color = color
	b.Transparency = 0.25
	b.Anchored = true
	b.CanCollide = false
	b.CanQuery = false
	b.CanTouch = false
	b.Parent = folder
	TweenService:Create(b, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
		Size = Vector3.new(height, 0.1, 0.1),
	}):Play()
	Debris:AddItem(b, 1)
end

-- 🎆 ფეიერვერკი
function EffectsController.Fireworks(center: Vector3, count: number?)
	if not EffectsController.Enabled then
		return
	end
	task.spawn(function()
		for i = 1, count or 6 do
			local pos = center + Vector3.new(math.random(-10, 10), 10 + math.random(0, 8), math.random(-10, 10))
			EffectsController.Burst(pos, if i % 2 == 0 then "Stars" else "Swirl", 1.6)
			EffectsController.Burst(pos, "Sparkle", 1.4)
			task.wait(0.25 + math.random() * 0.2)
		end
	end)
end

return EffectsController
