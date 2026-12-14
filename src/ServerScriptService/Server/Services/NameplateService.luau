--[[
	NameplateService — Chess VS Checkers!
	🏷️ სახელის დაფა თავზე: სახელი, ტიტული, ⭐ დონე, ⚔️ ფრაქცია, 🏆 რანგი. VIP-ს — ოქროს.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local EconomyConfig = require(Shared.Config.EconomyConfig)

local Services = script.Parent
local DataService = require(Services.DataService)
local GamePassService = require(Services.GamePassService)

local NameplateService = {}

local function build(player: Player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local data = DataService.Get(player)
	if not head or not data then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local gui = head:FindFirstChild("CvCNameplate")
	if not gui then
		gui = Instance.new("BillboardGui")
		gui.Name = "CvCNameplate"
		gui.Size = UDim2.new(7, 0, 2.2, 0)
		gui.StudsOffset = Vector3.new(0, 2.6, 0)
		gui.MaxDistance = 90
		gui.LightInfluence = 0
		gui.Adornee = head
		gui.Parent = head
		for _, def in { { "NameLabel", 0, 0.55 }, { "SubLabel", 0.55, 0.45 } } do
			local l = Instance.new("TextLabel")
			l.Name = def[1]
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(1, def[3])
			l.Position = UDim2.fromScale(0, def[2])
			l.Font = if def[1] == "NameLabel" then Enum.Font.GothamBlack else Enum.Font.GothamBold
			l.TextScaled = true
			l.TextColor3 = Color3.new(1, 1, 1)
			l.Parent = gui
			local s = Instance.new("UIStroke")
			s.Thickness = 2
			s.Color = Color3.fromRGB(21, 21, 21)
			s.Parent = l
		end
	end
	local nameLabel = gui:FindFirstChild("NameLabel") :: TextLabel
	local subLabel = gui:FindFirstChild("SubLabel") :: TextLabel
	local vip = GamePassService.Owns(player, "VIP")
	local faction = player:GetAttribute("Faction")
	local factionEmoji = "" -- ფრაქციის ნიშნები მოხსნილია (სუფთა სახელი)
	nameLabel.Text = factionEmoji .. player.DisplayName .. (if vip then " ✨" else "")
	nameLabel.TextColor3 = if vip then Color3.fromRGB(211, 211, 211) else Color3.new(1, 1, 1)
	local title = ShopCatalog.Get("Titles", data.Equipped.Title)
	-- 🏷️ ტიტული (თუ აქვს) + დონე. რანგის მედალი (🥉) მოხსნილია
	subLabel.Text = if title then string.format("%s %s · ⭐ Lv %d", title.Emoji, title.Name, data.Level) else string.format("⭐ Lv %d", data.Level)
	subLabel.TextColor3 = if vip then Color3.fromRGB(238, 238, 238) else Color3.fromRGB(212, 212, 212)
end

function NameplateService.Refresh(player: Player)
	pcall(build, player)
end

function NameplateService.Init()
	local function hook(player: Player)
		player.CharacterAdded:Connect(function(char)
			char:WaitForChild("Head", 10)
			task.wait(0.5)
			NameplateService.Refresh(player)
		end)
		if player.Character then
			NameplateService.Refresh(player)
		end
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in Players:GetPlayers() do
		hook(p)
	end
	DataService.Loaded:Connect(function(player)
		NameplateService.Refresh(player)
	end)
	-- ცვლილებებზე (ტიტული, დონე, ფრაქცია...) — მსუბუქი ციკლი
	task.spawn(function()
		while true do
			task.wait(5)
			for _, p in Players:GetPlayers() do
				NameplateService.Refresh(p)
			end
		end
	end)
end

return NameplateService
