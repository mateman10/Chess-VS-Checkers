--[[
	TableService — Chess VS Checkers!
	სათამაშო მაგიდები: ლობის 8 მაგიდა + არენები (Quick Match / Bot მატჩებისთვის).
	  • სკამზე დაჯდომა (ProximityPrompt ან უბრალოდ შეხება)
	  • როცა ორივე სკამი დაკავებულია → 3 წამიანი ათვლა → TableReady სიგნალი
	  • მოთამაშეების დასმა / ლობიში დაბრუნება
	  • ბოტის რობოტი-ავატარი სკამზე
	  • სტატუსის დაფა მაგიდის თავზე + „Watch“ (Spectate) ღილაკი
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local BotConfig = require(Shared.Config.BotConfig)
local Signal = require(Shared.Util.Signal)

local Services = script.Parent
local LobbyBuilder = require(Services.LobbyBuilder)
local RemoteService = require(Services.RemoteService)

local TableService = {}
TableService.Tables = {} -- [id] = record
TableService.TableReady = Signal.new() -- (record, chessPlayer, checkersPlayer)
TableService.WatchRequested = Signal.new() -- (player, record)
TableService.PlayerSat = Signal.new() -- (player, record, side)

-- Main აყენებს: function(player): boolean — არის თუ არა მოთამაშე მატჩში
TableService.IsPlayerBusy = function(_player)
	return false
end

local SIDES = { "Chess", "Checkers" }
local arenaCount = 0
local savedJump = {}

---------------------------------------------------------------------------
-- სტატუსი
---------------------------------------------------------------------------
local function setStatus(record, text: string)
	local point = record.Model:FindFirstChild("StatusPoint")
	local gui = point and point:FindFirstChild("Status")
	local sub = gui and gui:FindFirstChild("Subtitle")
	if sub then
		sub.Text = text
	end
end

local function broadcastTables()
	local list = {}
	for _, r in TableService.Tables do
		if r.Kind == "Lobby" then
			table.insert(list, {
				Id = r.Id,
				Chess = r.Occupants.Chess and r.Occupants.Chess.DisplayName or nil,
				Checkers = r.Occupants.Checkers and r.Occupants.Checkers.DisplayName or nil,
				Live = r.MatchId ~= nil,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.Id < b.Id
	end)
	RemoteService.Get("TableStatus"):FireAllClients({ Tables = list })
end

local function refresh(record)
	local watch = record.Model:FindFirstChild("StatusPoint") and record.Model.StatusPoint:FindFirstChild("WatchPrompt")
	for _, side in SIDES do
		local seat = record.Seats[side]
		local p = seat:FindFirstChild("Prompt")
		if p then
			p.Enabled = record.Kind == "Lobby" and record.MatchId == nil and seat.Occupant == nil
		end
		seat.Disabled = record.Kind ~= "Lobby" and record.MatchId == nil
	end
	if watch then
		watch.Enabled = record.Kind == "Lobby" and record.MatchId ~= nil
	end

	if record.MatchId then
		setStatus(record, "LIVE — press E to watch!")
	elseif record.Countdown then
		setStatus(record, "Starting in " .. record.Countdown .. "…")
	elseif record.Kind == "Lobby" then
		local chess, checkers = record.Occupants.Chess, record.Occupants.Checkers
		if chess and not checkers then
			setStatus(record, "👑 " .. chess.DisplayName .. " waits for Checkers!")
		elseif checkers and not chess then
			setStatus(record, "" .. checkers.DisplayName .. " waits for 👑 Chess!")
		else
			setStatus(record, "Sit down to play!")
		end
	else
		setStatus(record, "Arena")
	end
	if record.Kind == "Lobby" then
		broadcastTables()
	end
end

---------------------------------------------------------------------------
-- ხტომის ბლოკი (მატჩის დროს მოთამაშე სკამიდან ვერ ადგება)
---------------------------------------------------------------------------
local function lockJump(humanoid: Humanoid, locked: boolean)
	if locked then
		if not savedJump[humanoid] then
			savedJump[humanoid] = { humanoid.JumpPower, humanoid.JumpHeight }
		end
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
	else
		local saved = savedJump[humanoid]
		if saved then
			humanoid.JumpPower = saved[1]
			humanoid.JumpHeight = saved[2]
			savedJump[humanoid] = nil
		else
			humanoid.JumpPower = 50
			humanoid.JumpHeight = 7.2
		end
	end
end

local function getHumanoid(player: Player): Humanoid?
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

---------------------------------------------------------------------------
-- ათვლა
---------------------------------------------------------------------------
local function bothSeated(record)
	local a, b = record.Occupants.Chess, record.Occupants.Checkers
	if not a or not b or a == b then
		return false
	end
	local ha, hb = getHumanoid(a), getHumanoid(b)
	return ha ~= nil and hb ~= nil and record.Seats.Chess.Occupant == ha and record.Seats.Checkers.Occupant == hb
end

local function tryCountdown(record)
	if record.Kind ~= "Lobby" or record.MatchId or record.Countdown or not bothSeated(record) then
		return
	end
	task.spawn(function()
		for i = GameConfig.Match.TableCountdown, 1, -1 do
			record.Countdown = i
			refresh(record)
			task.wait(1)
			if not bothSeated(record) or record.MatchId then
				record.Countdown = nil
				refresh(record)
				return
			end
		end
		record.Countdown = nil
		local chess, checkers = record.Occupants.Chess, record.Occupants.Checkers
		if TableService.IsPlayerBusy(chess) or TableService.IsPlayerBusy(checkers) then
			refresh(record)
			return
		end
		TableService.TableReady:Fire(record, chess, checkers)
	end)
end

---------------------------------------------------------------------------
-- რეგისტრაცია
---------------------------------------------------------------------------
local function register(model: Model)
	local record = {
		Id = model:GetAttribute("TableId"),
		Kind = model:GetAttribute("Kind"),
		Model = model,
		Anchor = model:FindFirstChild("BoardAnchor"),
		Seats = {
			Chess = model:FindFirstChild("ChessSeat"),
			Checkers = model:FindFirstChild("CheckersSeat"),
		},
		Occupants = {},
		MatchId = nil,
		Countdown = nil,
		InUse = false,
		BotModel = nil,
	}
	TableService.Tables[record.Id] = record

	for _, side in SIDES do
		local seat: Seat = record.Seats[side]
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local hum = seat.Occupant
			local player = hum and Players:GetPlayerFromCharacter(hum.Parent) or nil

			if record.MatchId then
				-- მატჩის დროს: თუ მონაწილე წამოდგა, ისევ ვსვამთ
				local expected = record.Occupants[side]
				if expected and player ~= expected then
					task.delay(0.2, function()
						if record.MatchId and record.Occupants[side] == expected and expected.Parent then
							local h = getHumanoid(expected)
							if h and seat.Occupant == nil then
								seat:Sit(h)
							end
						end
					end)
				end
				if player and player ~= expected and hum then
					hum.Sit = false
				end
				return
			end

			if player and TableService.IsPlayerBusy(player) then
				hum.Sit = false
				return
			end
			if player then
				-- იგივე მოთამაშე მეორე სკამიდან გადმოჯდა
				for _, other in SIDES do
					if other ~= side and record.Occupants[other] == player then
						record.Occupants[other] = nil
					end
				end
				TableService.PlayerSat:Fire(player, record, side)
			end
			record.Occupants[side] = player
			refresh(record)
			tryCountdown(record)
		end)

		local p = seat:FindFirstChild("Prompt")
		if p then
			p.Triggered:Connect(function(player)
				if record.MatchId or seat.Occupant or TableService.IsPlayerBusy(player) then
					return
				end
				local hum = getHumanoid(player)
				if hum and hum.Health > 0 then
					if hum.SeatPart then
						hum.Sit = false
						task.wait(0.1)
					end
					seat:Sit(hum)
				end
			end)
		end
	end

	local watch = model:FindFirstChild("StatusPoint") and model.StatusPoint:FindFirstChild("WatchPrompt")
	if watch then
		watch.Triggered:Connect(function(player)
			if record.MatchId then
				TableService.WatchRequested:Fire(player, record)
			end
		end)
	end

	refresh(record)
	return record
end

function TableService.Init(lobbyTables)
	for _, model in lobbyTables do
		register(model)
	end
	Players.PlayerRemoving:Connect(function(player)
		for _, r in TableService.Tables do
			for _, side in SIDES do
				if r.Occupants[side] == player and not r.MatchId then
					r.Occupants[side] = nil
					refresh(r)
				end
			end
		end
	end)
	Players.PlayerAdded:Connect(function()
		task.delay(2, broadcastTables)
	end)
end

---------------------------------------------------------------------------
-- არენები
---------------------------------------------------------------------------
function TableService.AcquireArena()
	for _, r in TableService.Tables do
		if r.Kind == "Arena" and not r.InUse then
			r.InUse = true
			return r
		end
	end
	if arenaCount >= GameConfig.Arena.Max then
		return nil
	end
	arenaCount += 1
	local model = LobbyBuilder.BuildArena(arenaCount)
	local record = register(model)
	record.InUse = true
	return record
end

-- მოთამაშე აღარ ითვლება ამ მაგიდის მონაწილედ (მაგ. ახალ მატჩზე გადავიდა)
function TableService.ForgetOccupant(record, player: Player)
	for _, side in SIDES do
		if record.Occupants[side] == player then
			record.Occupants[side] = nil
		end
	end
end

function TableService.MarkInMatch(record, matchId)
	record.MatchId = matchId
	record.InUse = true
	refresh(record)
end

function TableService.Release(record)
	record.MatchId = nil
	record.InUse = false
	record.Countdown = nil
	TableService.RemoveBot(record)
	for _, side in SIDES do
		local p = record.Occupants[side]
		local seat = record.Seats[side]
		if not (p and seat.Occupant and getHumanoid(p) == seat.Occupant) then
			record.Occupants[side] = nil
		end
	end
	if record.Kind == "Arena" then
		record.Occupants = {}
	end
	refresh(record)
end

---------------------------------------------------------------------------
-- მოთამაშეების დასმა / დაბრუნება
---------------------------------------------------------------------------
function TableService.SeatPlayer(player: Player, record, side: string)
	record.Occupants[side] = player
	local seat: Seat = record.Seats[side]
	task.spawn(function()
		for _ = 1, 20 do
			local hum = getHumanoid(player)
			local char = player.Character
			if hum and char and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart") then
				if seat.Occupant == hum then
					lockJump(hum, true)
					break
				end
				if hum.SeatPart and hum.SeatPart ~= seat then
					hum.Sit = false
					task.wait(0.1)
				end
				seat.Disabled = false
				char:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
				task.wait(0.05)
				seat:Sit(hum)
				task.wait(0.15)
				if seat.Occupant == hum then
					lockJump(hum, true)
					break
				end
			end
			task.wait(0.25)
		end
	end)
end

function TableService.Unseat(player: Player)
	local hum = getHumanoid(player)
	if hum then
		lockJump(hum, false)
		if hum.SeatPart then
			hum.Sit = false
		end
	end
end

function TableService.ReturnToLobby(player: Player)
	TableService.Unseat(player)
	task.delay(0.1, function()
		local char = player.Character
		if char then
			local offset = Vector3.new(math.random(-4, 4), 0, math.random(-3, 3))
			char:PivotTo(LobbyBuilder.GetSpawnCFrame() + offset)
		end
	end)
end

function TableService.StandUpAtTable(player: Player, record, side: string)
	TableService.Unseat(player)
	task.delay(0.15, function()
		local char = player.Character
		local seat = record.Seats[side]
		if char and seat then
			char:PivotTo(seat.CFrame * CFrame.new(0, 3, 4.5))
		end
	end)
end

---------------------------------------------------------------------------
-- 🤖 ბოტის რობოტი-ავატარი
---------------------------------------------------------------------------
local function botPart(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 🎭 4 უნიკალური AI პერსონაჟი („ცოცხალი“ ჭადრაკის ავტომატები)
--   NOVA  — მეგობრული ფაიფურის დროიდი (სპილოს ძვალი + ზღვისფერი ვიზორი, ანტენა)
--   VOLT  — საათის მექანიზმის დუელისტი (ფოლადი + სპილენძის გერები, ცილინდრი-ქუდი, მონოკლი)
--   BLAZE — შავი რაინდი (ჯავშანი, მხედრის ჩაფხუტი, ღვინისფერი ბუმბული და მოსასხამი)
--   OMEGA — დიდოსტატი (ობსიდიანი, სპილოს ძვლის ნიღაბი, მეფის გვირგვინი, რგოლი)
local BOT_STYLES = {
	Easy = { Body = Color3.fromRGB(236, 230, 216), Plate = Color3.fromRGB(205, 198, 182), Dark = Color3.fromRGB(46, 52, 54), Head = "Droid" },
	Medium = { Body = Color3.fromRGB(150, 154, 160), Plate = Color3.fromRGB(110, 114, 120), Dark = Color3.fromRGB(42, 40, 38), Head = "Clockwork" },
	Hard = { Body = Color3.fromRGB(38, 36, 38), Plate = Color3.fromRGB(70, 68, 72), Dark = Color3.fromRGB(16, 15, 16), Head = "Knight" },
	Expert = { Body = Color3.fromRGB(22, 20, 22), Plate = Color3.fromRGB(236, 228, 208), Dark = Color3.fromRGB(10, 10, 10), Head = "Grandmaster" },
}

function TableService.PlaceBot(record, side: string, levelId: string)
	TableService.RemoveBot(record)
	local level = BotConfig.Levels[levelId]
	local accent = Color3.fromHex(level.Color)
	local st = BOT_STYLES[levelId] or BOT_STYLES.Easy
	local seat: Seat = record.Seats[side]
	local base = seat.CFrame * CFrame.new(0, 0.3, 0.2)
	local SP, MT, GL = Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Glass
	local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder
	local UPC = CFrame.Angles(0, 0, math.rad(90)) -- ცილინდრი ვერტიკალურად
	local FWD = CFrame.Angles(0, math.rad(90), 0) -- ცილინდრი წინ (დისკი მკერდზე)

	local m = Instance.new("Model")
	m.Name = "BotAvatar"
	-- 🦾 სხეული (საერთო სილუეტი, სხვადასხვა მასალით)
	botPart(m, "Torso", Vector3.new(2.1, 2.3, 1.3), base * CFrame.new(0, 1.75, 0.2), st.Body, SP)
	botPart(m, "Waist", Vector3.new(0.5, 1.7, 1.7), base * CFrame.new(0, 0.7, 0.2) * UPC, st.Dark, SP, CYL)
	botPart(m, "ChestPlate", Vector3.new(1.7, 1.2, 0.2), base * CFrame.new(0, 2.15, -0.5), st.Plate, if levelId == "Medium" then MT else SP)
	for _, x in { -1.3, 1.3 } do
		botPart(m, "Shoulder", Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(x, 2.75, 0.15), st.Plate, SP, BALL)
		botPart(m, "Arm", Vector3.new(0.48, 1.55, 0.48), base * CFrame.new(x, 1.95, -0.35) * CFrame.Angles(math.rad(42), 0, 0), st.Body, SP)
		botPart(m, "Hand", Vector3.new(0.55, 0.42, 0.62), base * CFrame.new(x * 0.85, 1.3, -1.05), st.Dark, SP)
	end
	botPart(m, "Neck", Vector3.new(0.35, 0.55, 0.55), base * CFrame.new(0, 3.1, 0.15) * UPC, st.Dark, SP, CYL)

	local head: BasePart
	local visorGlow: BasePart
	if st.Head == "Droid" then
		-- 🤖 NOVA
		head = botPart(m, "Head", Vector3.new(1.55, 1.55, 1.55), base * CFrame.new(0, 3.85, 0.1), st.Body, SP, BALL)
		botPart(m, "Visor", Vector3.new(1.25, 0.55, 0.3), base * CFrame.new(0, 3.9, -0.6), st.Dark, GL)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.95, 0.14, 0.32), base * CFrame.new(0, 3.9, -0.62), accent, SP)
		botPart(m, "Antenna", Vector3.new(0.6, 0.08, 0.08), base * CFrame.new(0, 4.85, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "AntennaTip", Vector3.new(0.26, 0.26, 0.26), base * CFrame.new(0, 5.2, 0.1), accent, SP, BALL)
		botPart(m, "Heart", Vector3.new(0.12, 0.5, 0.5), base * CFrame.new(0, 2.15, -0.62) * FWD, accent, SP, CYL)
		for _, x in { -0.8, 0.8 } do
			botPart(m, "Ear", Vector3.new(0.2, 0.55, 0.55), base * CFrame.new(x, 3.85, 0.1), st.Plate, SP, CYL)
		end
	elseif st.Head == "Clockwork" then
		-- ⚙️ VOLT
		head = botPart(m, "Head", Vector3.new(1.45, 1.3, 1.35), base * CFrame.new(0, 3.75, 0.1), st.Body, MT)
		botPart(m, "HatBrim", Vector3.new(0.12, 1.9, 1.9), base * CFrame.new(0, 4.46, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "Hat", Vector3.new(1.05, 1.15, 1.15), base * CFrame.new(0, 5.0, 0.1) * UPC, st.Dark, SP, CYL)
		botPart(m, "HatBand", Vector3.new(0.18, 1.18, 1.18), base * CFrame.new(0, 4.62, 0.1) * UPC, accent, MT, CYL)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.28, 0.28, 0.28), base * CFrame.new(-0.32, 3.85, -0.62), accent, SP, BALL)
		botPart(m, "Eye2", Vector3.new(0.28, 0.28, 0.28), base * CFrame.new(0.32, 3.85, -0.62), accent, SP, BALL)
		botPart(m, "Monocle", Vector3.new(0.06, 0.5, 0.5), base * CFrame.new(0.32, 3.85, -0.72) * FWD, accent, MT, CYL)
		botPart(m, "Mouth", Vector3.new(0.7, 0.08, 0.08), base * CFrame.new(0, 3.45, -0.68), st.Dark, SP)
		for k, g in { { -0.35, 2.3, 0.62 }, { 0.32, 1.95, 0.48 }, { 0.05, 1.65, 0.36 } } do
			botPart(m, "Gear" .. k, Vector3.new(0.1, g[3], g[3]), base * CFrame.new(g[1], g[2], -0.62) * FWD, accent, MT, CYL)
		end
	elseif st.Head == "Knight" then
		-- 🐴 BLAZE
		head = botPart(m, "Head", Vector3.new(1.3, 1.5, 1.4), base * CFrame.new(0, 3.9, 0.15), st.Body, MT)
		botPart(m, "Snout", Vector3.new(0.9, 0.7, 0.9), base * CFrame.new(0, 3.55, -0.65) * CFrame.Angles(math.rad(18), 0, 0), st.Body, MT)
		botPart(m, "Visor", Vector3.new(1.05, 0.16, 0.12), base * CFrame.new(0, 4.05, -0.72), st.Dark, SP)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.8, 0.07, 0.14), base * CFrame.new(0, 4.05, -0.74), accent, SP)
		botPart(m, "Plume", Vector3.new(0.26, 0.6, 1.7), base * CFrame.new(0, 4.85, 0.35) * CFrame.Angles(math.rad(-12), 0, 0), accent, Enum.Material.Fabric)
		for _, x in { -0.42, 0.42 } do
			local ear = botPart(m, "Ear", Vector3.new(0.18, 0.5, 0.3), base * CFrame.new(x, 4.75, -0.05), st.Body, MT)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Wedge
			mesh.Parent = ear
		end
		botPart(m, "Cape", Vector3.new(2.3, 2.8, 0.12), base * CFrame.new(0, 1.7, 0.95) * CFrame.Angles(math.rad(-6), 0, 0), accent:Lerp(Color3.new(0, 0, 0), 0.35), Enum.Material.Fabric)
	else
		-- 👑 OMEGA
		head = botPart(m, "Head", Vector3.new(1.4, 1.65, 1.4), base * CFrame.new(0, 3.9, 0.12), st.Body, SP)
		botPart(m, "Mask", Vector3.new(1.15, 1.25, 0.2), base * CFrame.new(0, 3.88, -0.56), st.Plate, SP)
		botPart(m, "Visor", Vector3.new(0.95, 0.18, 0.08), base * CFrame.new(0, 4.02, -0.68), st.Dark, SP)
		visorGlow = botPart(m, "VisorGlow", Vector3.new(0.7, 0.06, 0.1), base * CFrame.new(0, 4.02, -0.71), Color3.fromRGB(70, 150, 140), SP)
		botPart(m, "CrownBand", Vector3.new(0.3, 1.45, 1.45), base * CFrame.new(0, 4.82, 0.12) * UPC, st.Plate, SP, CYL)
		for k = 0, 5 do
			local a = math.rad(k * 60)
			botPart(m, "CrownSpike", Vector3.new(0.2, 0.4, 0.2), base * CFrame.new(math.cos(a) * 0.62, 5.1, 0.12 + math.sin(a) * 0.62), st.Plate, SP)
		end
		botPart(m, "CrossV", Vector3.new(0.16, 0.6, 0.16), base * CFrame.new(0, 5.35, 0.12), st.Plate, SP)
		botPart(m, "CrossH", Vector3.new(0.44, 0.14, 0.16), base * CFrame.new(0, 5.42, 0.12), st.Plate, SP)
		local halo = botPart(m, "Halo", Vector3.new(0.06, 2.4, 2.4), base * CFrame.new(0, 4.4, 0.75) * FWD, st.Plate, SP, CYL)
		halo.Transparency = 0.55
		for r = 0, 2 do
			for c = 0, 3 do
				local lightSq = (r + c) % 2 == 0
				botPart(m, "Square", Vector3.new(0.36, 0.36, 0.06), base * CFrame.new(-0.54 + c * 0.36, 2.5 - r * 0.36, -0.62), if lightSq then st.Plate else st.Dark, SP)
			end
		end
	end
	local glowLight = Instance.new("PointLight")
	glowLight.Color = visorGlow.Color
	glowLight.Range = 7
	glowLight.Brightness = 0.8
	glowLight.Parent = visorGlow
	visorGlow:SetAttribute("BaseColor", visorGlow.Color:ToHex())
	local color = accent

	-- სახელი
	local tagGui = Instance.new("BillboardGui")
	tagGui.Name = "NameTag"
	tagGui.Size = UDim2.new(7, 0, 1.3, 0)
	tagGui.StudsOffset = Vector3.new(0, 2.9, 0)
	tagGui.LightInfluence = 0
	tagGui.Adornee = head
	tagGui.Parent = head
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.fromScale(1, 1)
	name.Font = Enum.Font.GothamBlack
	name.TextScaled = true
	name.TextColor3 = color
	name.Text = level.Emoji .. " " .. level.Name .. "  ·  AI"
	name.Parent = tagGui
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(11, 11, 11)
	s.Parent = name

	-- რეაქცია (😮 / 😎) — მცირე ხნით ჩნდება თავს ზემოთ
	local reaction = Instance.new("BillboardGui")
	reaction.Name = "Reaction"
	reaction.Size = UDim2.new(2.4, 0, 2.4, 0)
	reaction.StudsOffset = Vector3.new(1.6, 1.6, 0)
	reaction.LightInfluence = 0
	reaction.Enabled = false
	reaction.Adornee = head
	reaction.Parent = head
	local emoji = Instance.new("TextLabel")
	emoji.Name = "Emoji"
	emoji.BackgroundTransparency = 1
	emoji.Size = UDim2.fromScale(1, 1)
	emoji.TextScaled = true
	emoji.Font = Enum.Font.GothamBold
	emoji.Text = ""
	emoji.Parent = reaction

	m.Parent = record.Model
	CollectionService:AddTag(m, "Bob")
	m:SetAttribute("BobHeight", 0.12)
	m:SetAttribute("BobSpeed", 1.6)
	record.BotModel = m
	record.BotLevel = levelId
	return m
end

function TableService.SetBotFace(record, emoji: string)
	local m = record.BotModel
	local head = m and m:FindFirstChild("Head")
	local reaction = head and head:FindFirstChild("Reaction")
	if not reaction then
		return
	end
	local level = record.BotLevel and BotConfig.Levels[record.BotLevel]
	local visor = m:FindFirstChild("VisorGlow")
	if level and emoji == level.Emoji then
		reaction.Enabled = false
		if visor then
			visor.Color = Color3.fromHex(visor:GetAttribute("BaseColor") or level.Color)
		end
		return
	end
	reaction.Emoji.Text = emoji
	reaction.Enabled = true
	if visor then
		visor.Color = Color3.new(1, 1, 1)
	end
end

function TableService.RemoveBot(record)
	if record.BotModel then
		record.BotModel:Destroy()
		record.BotModel = nil
	end
	record.BotLevel = nil
end

return TableService
