--[[
	ShopService — Chess VS Checkers!
	🛒 მაღაზია (სერვერი ამოწმებს ყველაფერს — კლიენტს არ ვენდობით):
	  ShopRequest:InvokeServer({ Action = "Buy",        Category, Id })
	  ShopRequest:InvokeServer({ Action = "Equip",      Category, Id })
	  ShopRequest:InvokeServer({ Action = "BuyAbility", Id })
	  SetLoadout:InvokeServer({ Side, Loadout = { id1, id2, id3, ult } })
	ასევე აწვდის MatchService-ს: სკინებს, ემოციებს, Loadout-ს და Booster-ებს.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared.Config.ShopCatalog)
local AbilityConfig = require(Shared.Config.AbilityConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local ShopService = {}

local function result(ok: boolean, message: string)
	return { Ok = ok, Message = message }
end

local function ownedNow(player: Player, category: string, id: string): boolean
	local snap = DataService.Snapshot(player)
	return snap ~= nil and snap.Owned[category] ~= nil and snap.Owned[category][id] == true
end

local function buy(player: Player, category: string, id: string)
	local data = DataService.Get(player)
	local item = ShopCatalog.Get(category, id)
	if not data or not item then
		return result(false, "Item not found.")
	end
	if item.Pass then
		return result(false, "This item comes with a Game Pass.")
	end
	if item.Unlock or not item.Price then
		return result(false, "This item can't be bought — earn it by playing!")
	end
	local isBooster = category == "Boosters"
	if not isBooster and ownedNow(player, category, id) then
		return result(false, "You already own this!")
	end
	if not EconomyService.Spend(player, item.Currency, item.Price) then
		return result(false, if item.Currency == "Gems" then "Not enough 💎 Gems!" else "Not enough 💰 Coins!")
	end
	if isBooster then
		data.Boosters[id] = (data.Boosters[id] or 0) + 1
	else
		data.Owned[category][id] = true
	end
	DataService.Changed(player)
	return result(true, "✅ Bought " .. item.Name .. "!")
end

local function equip(player: Player, category: string, id: string)
	local data = DataService.Get(player)
	local cat = ShopCatalog.GetCategory(category)
	if not data or not cat or not cat.Equip then
		return result(false, "Can't equip that.")
	end
	if not ownedNow(player, category, id) then
		return result(false, "You don't own this yet.")
	end
	data.Equipped[cat.Equip] = id
	DataService.Changed(player)
	return result(true, "✅ Equipped!")
end

local function buyAbility(player: Player, id: string)
	local data = DataService.Get(player)
	local def = AbilityConfig.Abilities[id]
	if not data or not def or not def.Unlock then
		return result(false, "Ability not found.")
	end
	if ownedNow(player, "Abilities", id) then
		return result(false, "Already unlocked!")
	end
	if not EconomyService.Spend(player, "Coins", def.Unlock.Coins) then
		return result(false, "Not enough 💰 Coins!")
	end
	data.Owned.Abilities[id] = true
	DataService.Changed(player)
	return result(true, "⚡ " .. def.Name .. " unlocked!")
end

-- ⚗️ Booster-ების ხარჯვა (MatchService იძახებს): აბრუნებს რაც რეალურად დაიხარჯა
function ShopService.ConsumeBoosters(player: Player, wanted)
	local data = DataService.Get(player)
	local used = {}
	if not data or type(wanted) ~= "table" then
		return used
	end
	for id, want in wanted do
		if want == true and type(id) == "string" and (data.Boosters[id] or 0) > 0 then
			data.Boosters[id] -= 1
			used[id] = true
		end
	end
	if next(used) then
		DataService.Changed(player)
	end
	return used
end

function ShopService.Init(deps)
	local MatchService = deps.MatchService

	RemoteService.Get("ShopRequest").OnServerInvoke = function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Shop", 0.3) then
			return result(false, "Slow down!")
		end
		local action = payload.Action
		local category, id = tostring(payload.Category), tostring(payload.Id)
		if action == "Buy" then
			return buy(player, category, id)
		elseif action == "Equip" then
			return equip(player, category, id)
		elseif action == "BuyAbility" then
			return buyAbility(player, id)
		end
		return result(false, "Unknown action.")
	end

	RemoteService.Get("SetLoadout").OnServerInvoke = function(player, payload)
		if type(payload) ~= "table" or not RemoteService.RateLimit(player, "Loadout", 0.3) then
			return result(false, "Slow down!")
		end
		local side = payload.Side
		local loadout = payload.Loadout
		if (side ~= "Chess" and side ~= "Checkers") or type(loadout) ~= "table" then
			return result(false, "Invalid loadout.")
		end
		local clean = {}
		for i = 1, AbilityConfig.SlotCount do
			clean[i] = tostring(loadout[i])
		end
		if not DataService.ValidLoadout(player, side, clean) then
			return result(false, "Pick 3 abilities + 1 Ultimate that you own.")
		end
		local data = DataService.Get(player)
		data.Loadout[side] = clean
		DataService.Changed(player)
		return result(true, "✅ Loadout saved!")
	end

	-- MatchService-ის „კაკვები“
	MatchService.LoadoutProvider = function(player, side)
		local data = DataService.Get(player)
		return data and data.Loadout[side]
	end
	MatchService.CosmeticsProvider = function(player)
		local data = DataService.Get(player)
		if not data then
			return nil
		end
		local e = data.Equipped
		local function valid(category, id, fallback)
			return if ownedNow(player, category, id) then id else fallback
		end
		return {
			PieceSkin = {
				Chess = valid("ChessSkins", e.ChessSkin, "Classic"),
				Checkers = valid("CheckerSkins", e.CheckerSkin, "Classic"),
			},
			Board = valid("Boards", e.Board, "ClassicWood"),
			BonkEffect = valid("BonkEffects", e.BonkEffect, "Stars"),
			Dance = valid("Dances", e.Dance, "Spin"),
		}
	end
	MatchService.EmoteValidator = function(player, emote)
		return ownedNow(player, "Emotes", emote)
	end
	MatchService.BoosterConsumer = ShopService.ConsumeBoosters
end

return ShopService
