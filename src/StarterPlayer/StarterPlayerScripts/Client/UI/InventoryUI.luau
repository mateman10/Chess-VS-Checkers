--[[
	InventoryUI — Chess VS Checkers!
	🎒 შენი ნივთები: სკინების / დაფის / ეფექტის / ცეკვის / ტიტულის აღჭურვა,
	⚡ Loadout — რომელი 3 უნარი + 1 Ultimate წაიღო მატჩში (ჭადრაკისა და შაშისთვის).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)

local UI = script.Parent
local Client = UI.Parent
local UIKit = require(UI.UIKit)
local Notifications = require(UI.Notifications)
local ShopUI = require(UI.ShopUI)
local ProfileController = require(Client:WaitForChild("Controllers"):WaitForChild("ProfileController"))

local InventoryUI = {}

local win
local tabs
local scroll: ScrollingFrame
local loadoutFrame: Frame
local currentTab = "ChessSkins"
local draft = nil -- { Chess = {...}, Checkers = {...} }

local TAB_DEFS = {
	{ Id = "ChessSkins", Text = "👑 Chess Skins" },
	{ Id = "CheckerSkins", Text = "Checker Skins" },
	{ Id = "Boards", Text = "🟫 Boards" },
	{ Id = "BonkEffects", Text = "💥 Bonk FX" },
	{ Id = "Dances", Text = "💃 Dances" },
	{ Id = "Titles", Text = "🏷️ Titles" },
	{ Id = "Emotes", Text = "😀 Emotes" },
}

---------------------------------------------------------------------------
-- ⚡ Loadout რედაქტორი
---------------------------------------------------------------------------
local function ensureDraft()
	local data = ProfileController.Get()
	if not data then
		return
	end
	draft = draft or {
		Chess = table.clone(data.Loadout.Chess),
		Checkers = table.clone(data.Loadout.Checkers),
	}
end

local function toggle(side: string, id: string)
	local def = AbilityConfig.Abilities[id]
	local l = draft[side]
	if def.Ultimate then
		l[4] = id
	else
		local index = table.find({ l[1], l[2], l[3] }, id)
		if index then
			Notifications.Toast("Pick another ability to replace it — you need 3!", "Info", 2)
			return
		end
		-- ძველი ყველაზე პირველი გადის, ახალი ბოლოში
		l[1], l[2], l[3] = l[2], l[3], id
	end
end

local function renderLoadout()
	loadoutFrame:ClearAllChildren()
	ensureDraft()
	if not draft then
		return
	end
	UIKit.List(loadoutFrame, 14, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	for i, side in { "Chess", "Checkers" } do
		local col = UIKit.Panel({
			Name = side,
			Size = UDim2.fromOffset(440, 470),
			AnchorPoint = Vector2.zero,
			Position = UDim2.new(),
			Gradient = { UIKit.Colors[side]:Lerp(Color3.new(0, 0, 0), 0.55), UIKit.Colors[side .. "Dark"]:Lerp(Color3.new(0, 0, 0), 0.7) },
			StrokeColor = UIKit.Colors[side],
			LayoutOrder = i,
			Parent = loadoutFrame,
		})
		UIKit.Label({ Text = (if side == "Chess" then "👑 CHESS" else "CHECKERS") .. " LOADOUT", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 8), MaxTextSize = 26, Parent = col })
		UIKit.Label({ Text = "Pick 3 abilities + 1 ⭐ Ultimate. Click to equip.", Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 42), Font = UIKit.Theme.Fonts.Body, Color = UIKit.Colors.TextDim, MaxTextSize = 15, Parent = col })
		local list = UIKit.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -130), Position = UDim2.fromOffset(10, 68), Parent = col })
		UIKit.List(list, 6)
		local order = 0
		for _, ult in { false, true } do
			for id, def in AbilityConfig.Abilities do
				if def.Side == side and def.Ultimate == ult then
					order += 1
					local owned = ProfileController.Owns("Abilities", id)
					local equipped = table.find(draft[side], id) ~= nil
					local b = UIKit.Button({
						Name = id,
						Text = string.format("%s %s  ⚡%d%s%s", def.Icon, def.Name, def.Cost, if ult then "  ⭐ULT" else "", if equipped then "  ✅" elseif not owned then "  🔒" else ""),
						Size = UDim2.new(1, 0, 0, 40),
						Gradient = if equipped then (if ult then "Gold" else "Green") else "Panel",
						LayoutOrder = order,
						MaxTextSize = 17,
						OnClick = function()
							if not owned then
								Notifications.Toast("🔒 Unlock it in 🛒 Shop → ⚡ Abilities (or reach level " .. def.Unlock.Level .. ")", "Info", 3)
								return
							end
							toggle(side, id)
							renderLoadout()
						end,
						Parent = list,
					})
					if not owned then
						b.Instance.BackgroundTransparency = 0.4
					end
				end
			end
		end
		UIKit.Button({
			Text = "💾 SAVE",
			Size = UDim2.new(1, -40, 0, 48),
			Position = UDim2.new(0, 20, 1, -58),
			Gradient = "Green",
			MaxTextSize = 22,
			OnClick = function()
				local r = ProfileController.Invoke("SetLoadout", { Side = side, Loadout = draft[side] })
				Notifications.Toast(r.Message or "", if r.Ok then "Success" else "Error", 2.5)
			end,
			Parent = col,
		})
	end
end

---------------------------------------------------------------------------
-- ნივთები
---------------------------------------------------------------------------
local function render()
	if not win or not win.IsOpen() then
		return
	end
	table.clear(ShopUI.Spinners)
	for _, c in scroll:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	scroll.Visible = currentTab ~= "Loadout"
	loadoutFrame.Visible = currentTab == "Loadout"
	if currentTab == "Loadout" then
		renderLoadout()
		return
	end
	local count = 0
	for i, item in ShopCatalog.Items[currentTab] or {} do
		if ProfileController.Owns(currentTab, item.Id) then
			count += 1
			ShopUI.BuildCard(scroll, currentTab, item, "Inventory", i)
		elseif currentTab == "Titles" and item.Unlock then
			count += 1
			ShopUI.BuildCard(scroll, currentTab, item, "Shop", 100 + i)
		end
	end
	if count == 0 then
		UIKit.Label({ Text = "Nothing here yet — visit the 🛒 Shop!", Size = UDim2.fromOffset(500, 40), Font = UIKit.Theme.Fonts.Bold, Parent = scroll })
	end
end

function InventoryUI.Init()
	win = UIKit.Window("Inventory", "🎒 MY ITEMS", Vector2.new(960, 600), "Purple")
	tabs = UIKit.Tabs(win.Content, TAB_DEFS, function(id)
		currentTab = id
		render()
	end, 150)
	scroll = UIKit.Scroll(win.Content, UDim2.new(1, 0, 1, -62), UDim2.fromOffset(0, 60))
	UIKit.New("UIGridLayout", {
		CellSize = UDim2.fromOffset(176, 232),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = scroll,
	})
	UIKit.Padding(scroll, 6)
	loadoutFrame = UIKit.New("Frame", { Name = "Loadout", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -62), Position = UDim2.fromOffset(0, 60), Visible = false, Parent = win.Content })

	win.OnOpen = function()
		draft = nil
		tabs.Select(currentTab)
	end
	ProfileController.Changed:Connect(function()
		if win.IsOpen() and currentTab ~= "Loadout" then
			render()
		end
	end)
	RunService.RenderStepped:Connect(function()
		if not win.IsOpen() then
			return
		end
		local angle = os.clock() * 0.8
		for _, s in ShopUI.Spinners do
			if s.Model.Parent then
				s.Model:PivotTo(s.Base * CFrame.Angles(0, angle, 0))
			end
		end
	end)
end

function InventoryUI.Open(tab: string?)
	if tab then
		currentTab = tab
	end
	win.Open()
end

return InventoryUI
