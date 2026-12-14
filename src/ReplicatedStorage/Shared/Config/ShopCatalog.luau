--[[
	ShopCatalog — Chess VS Checkers!
	მაღაზიის ყველა ნივთი: ფასი (💰 Coins ან 💎 Gems), იშვიათობა, რომელი Game Pass აძლევს.
	Pass = "RoyalSkins" → ნივთი მხოლოდ Game Pass-ით მიიღება.
	Unlock = { Type = "...", Value = n } → მიიღწევა თამაშით (მიღწევა / თასები / ჯგუფი).
	ShopCatalog.OwnedFor(...) ითვლის რა აქვს მოთამაშეს (სერვერი და კლიენტი ერთნაირად).
]]

local Shared = script.Parent.Parent
local AbilityConfig = require(Shared.Config.AbilityConfig)

local ShopCatalog = {}

ShopCatalog.Rarities = {
	Common = { Color = "#8e8e92", Order = 1 },
	Rare = { Color = "#b4b4b8", Order = 2 },
	Epic = { Color = "#d6d6da", Order = 3 },
	Legendary = { Color = "#ffffff", Order = 4 },
}

ShopCatalog.Categories = {
	{ Id = "ChessSkins", Name = "Chess Skins", Icon = "👑", Equip = "ChessSkin" },
	{ Id = "CheckerSkins", Name = "Checker Skins", Icon = "", Equip = "CheckerSkin" },
	{ Id = "Boards", Name = "Boards", Icon = "🟫", Equip = "Board" },
	{ Id = "BonkEffects", Name = "Bonk Effects", Icon = "💥", Equip = "BonkEffect" },
	{ Id = "Dances", Name = "Victory Dances", Icon = "💃", Equip = "Dance" },
	{ Id = "Emotes", Name = "Emotes", Icon = "😀", Equip = nil },
	{ Id = "Titles", Name = "Titles", Icon = "🏷️", Equip = "Title" },
	{ Id = "Boosters", Name = "Boosters", Icon = "⚗️", Equip = nil, Consumable = true },
}

ShopCatalog.Items = {
	ChessSkins = {
		{ Id = "Classic", Name = "Ivory", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "NeonCyber", Name = "Gunmetal", Rarity = "Rare", Price = 750, Currency = "Coins" },
		{ Id = "CandyPop", Name = "Obsidian", Rarity = "Rare", Price = 1000, Currency = "Coins" },
		{ Id = "RoboRoyals", Name = "Iron Guard", Rarity = "Epic", Price = 1500, Currency = "Coins" },
		{ Id = "GalaxyRoyals", Name = "Granite", Rarity = "Legendary", Price = 120, Currency = "Gems" },
		{ Id = "GoldenRoyals", Name = "Royal Bronze", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	CheckerSkins = {
		{ Id = "Classic", Name = "Ebony", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "JellyDrops", Name = "Slate", Rarity = "Rare", Price = 750, Currency = "Coins" },
		{ Id = "DonutSquad", Name = "Bronze Legion", Rarity = "Rare", Price = 1000, Currency = "Coins" },
		{ Id = "LavaLamp", Name = "Mahogany", Rarity = "Epic", Price = 1500, Currency = "Coins" },
		{ Id = "CosmicDiscs", Name = "Carbon", Rarity = "Legendary", Price = 120, Currency = "Gems" },
		{ Id = "CrystalSwarm", Name = "Iron Shield", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	Boards = {
		{ Id = "ClassicWood", Name = "Classic Wood", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "NeonGrid", Name = "Tournament", Rarity = "Rare", Price = 600, Currency = "Coins" },
		{ Id = "CandyLand", Name = "Midnight Slate", Rarity = "Rare", Price = 900, Currency = "Coins" },
		{ Id = "IceKingdom", Name = "Marble", Rarity = "Epic", Price = 1200, Currency = "Coins" },
		{ Id = "Galaxy", Name = "Granite", Rarity = "Legendary", Price = 100, Currency = "Gems" },
		{ Id = "RoyalGold", Name = "Royal Walnut", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	BonkEffects = {
		{ Id = "Stars", Name = "Stars", Emoji = "⭐", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Confetti", Name = "Sparks", Emoji = "💥", Rarity = "Rare", Price = 400, Currency = "Coins" },
		{ Id = "Bubbles", Name = "Smoke", Emoji = "💨", Rarity = "Rare", Price = 500, Currency = "Coins" },
		{ Id = "Rainbow", Name = "Shockwave", Emoji = "💫", Rarity = "Epic", Price = 800, Currency = "Coins" },
		{ Id = "Fireworks", Name = "Thunder", Emoji = "⚡", Rarity = "Legendary", Price = 60, Currency = "Gems" },
		{ Id = "GoldenBonk", Name = "Royal Strike", Emoji = "👑", Rarity = "Legendary", Pass = "RoyalSkins" },
	},
	Dances = {
		{ Id = "Spin", Name = "Spin", Emoji = "🌀", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Bounce", Name = "Salute", Emoji = "🎖️", Rarity = "Rare", Price = 500, Currency = "Coins" },
		{ Id = "Moonwalk", Name = "Victory Lap", Emoji = "🏃", Rarity = "Epic", Price = 900, Currency = "Coins" },
		{ Id = "Conga", Name = "War March", Emoji = "🥁", Rarity = "Legendary", Price = 60, Currency = "Gems" },
	},
	Emotes = {
		{ Id = "GG", Name = "GG", Emoji = "🤝", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "ThumbsUp", Name = "Thumbs Up", Emoji = "👍", Rarity = "Common", Price = 0, Currency = "Coins", Default = true },
		{ Id = "Wow", Name = "Wow!", Emoji = "😮", Rarity = "Common", Price = 150, Currency = "Coins" },
		{ Id = "Oops", Name = "Oops!", Emoji = "😬", Rarity = "Common", Price = 150, Currency = "Coins" },
		{ Id = "Hmm", Name = "Hmm…", Emoji = "🤔", Rarity = "Rare", Price = 200, Currency = "Coins" },
		{ Id = "Cool", Name = "Cool", Emoji = "😎", Rarity = "Rare", Price = 250, Currency = "Coins" },
		{ Id = "PartyHorn", Name = "Party Horn", Emoji = "🎺", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Disco", Name = "Disco", Emoji = "🕺", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "LOL", Name = "LOL", Emoji = "😂", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "MindBlown", Name = "Mind Blown", Emoji = "🤯", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Flex", Name = "Flex", Emoji = "💪", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "TooEasy", Name = "Too Easy", Emoji = "😏", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Clutch", Name = "Clutch", Emoji = "🎯", Rarity = "Epic", Pass = "EmoteParty" },
		{ Id = "Hype", Name = "Hype", Emoji = "🎉", Rarity = "Epic", Pass = "EmoteParty" },
	},
	Titles = {
		{ Id = "Rookie", Name = "Rookie", Emoji = "🌱", Rarity = "Common", Default = true },
		{ Id = "HopMaster", Name = "Tactician", Emoji = "💡", Rarity = "Rare", Unlock = { Type = "Level", Value = 10, Text = "Reach level 10" } },
		{ Id = "ComboKing", Name = "Combo King", Emoji = "🔥", Rarity = "Epic", Unlock = { Type = "BestCombo", Value = 4, Text = "Make a MEGA COMBO (4 hops)" } },
		{ Id = "BotSlayer", Name = "AI Breaker", Emoji = "💠", Rarity = "Epic", Unlock = { Type = "BeatExpert", Value = 1, Text = "Beat OMEGA (Expert AI)" } },
		{ Id = "Grandmaster", Name = "Grandmaster", Emoji = "👑", Rarity = "Legendary", Unlock = { Type = "Trophies", Value = 2000, Text = "Reach 2000 trophies" } },
		{ Id = "Fan", Name = "Fan", Emoji = "💖", Rarity = "Rare", Unlock = { Type = "Group", Value = 1, Text = "Join our Roblox group" } },
		{ Id = "FactionChampion", Name = "Faction Champion", Emoji = "⚔️", Rarity = "Legendary", Unlock = { Type = "Earned", Value = 1, Text = "Win a weekly Faction War" } },
		{ Id = "Breaker", Name = "Breaker", Emoji = "🚀", Rarity = "Rare", Unlock = { Type = "Earned", Value = 1, Text = "Season Pass tier 10" } },
		{ Id = "Strategist", Name = "Strategist", Emoji = "🧠", Rarity = "Epic", Unlock = { Type = "Earned", Value = 1, Text = "Season Pass tier 20" } },
		{ Id = "Season1", Name = "Season 1 Champion", Emoji = "🏁", Rarity = "Legendary", Unlock = { Type = "Earned", Value = 1, Text = "Finish Season 1 Pass" } },
		{ Id = "VIP", Name = "VIP", Emoji = "✨", Rarity = "Legendary", Pass = "VIP" },
		{ Id = "PartyHost", Name = "Party Host", Emoji = "🎊", Rarity = "Epic", Pass = "PartyHost" },
	},
	Boosters = {
		{ Id = "Undo", Name = "Undo", Emoji = "↩️", Rarity = "Rare", Price = 40, Currency = "Coins", Description = "Take back your last move (Bot matches)" },
		{ Id = "Hint", Name = "Hint", Emoji = "💡", Rarity = "Rare", Price = 30, Currency = "Coins", Description = "Shows the best move (Bot matches)" },
	},
}

-- სწრაფი ძებნა
local index = {}
for category, list in ShopCatalog.Items do
	index[category] = {}
	for _, item in list do
		index[category][item.Id] = item
	end
end

function ShopCatalog.Get(category: string, id: string)
	return index[category] and index[category][id] or nil
end

function ShopCatalog.GetCategory(categoryId: string)
	for _, c in ShopCatalog.Categories do
		if c.Id == categoryId then
			return c
		end
	end
	return nil
end

function ShopCatalog.EmoteEmoji(id: string): string
	local item = ShopCatalog.Get("Emotes", id)
	return item and item.Emoji or id
end

-- ინდივიდუალური ნივთის ფლობა
-- ctx = { Owned = profile.Owned, Passes = { VIP = true, ... }, Level, Trophies, Stats, Group = bool }
function ShopCatalog.IsOwned(ctx, category: string, id: string): boolean
	local item = ShopCatalog.Get(category, id)
	if not item then
		return false
	end
	if item.Default then
		return true
	end
	if item.Pass then
		return ctx.Passes and ctx.Passes[item.Pass] == true
	end
	local owned = ctx.Owned and ctx.Owned[category]
	if owned and owned[id] then
		return true
	end
	local u = item.Unlock
	if u then
		if u.Type == "Level" then
			return (ctx.Level or 1) >= u.Value
		elseif u.Type == "Trophies" then
			return (ctx.Trophies or 0) >= u.Value
		elseif u.Type == "BestCombo" then
			return ctx.Stats and (ctx.Stats.BestCombo or 0) >= u.Value or false
		elseif u.Type == "BeatExpert" then
			return ctx.Stats and ctx.Stats.BotWins and (ctx.Stats.BotWins.Expert or 0) >= u.Value or false
		elseif u.Type == "Group" then
			return ctx.Group == true
		end
	end
	return false
end

-- ყველაფერი, რაც მოთამაშეს აქვს: { [category] = { [id] = true } }
function ShopCatalog.OwnedFor(ctx)
	local result = {}
	for category, list in ShopCatalog.Items do
		if category ~= "Boosters" then
			result[category] = {}
			for _, item in list do
				if ShopCatalog.IsOwned(ctx, category, item.Id) then
					result[category][item.Id] = true
				end
			end
		end
	end
	-- ⚡ უნარები
	result.Abilities = {}
	for id, def in AbilityConfig.Abilities do
		local u = def.Unlock
		if not u or (ctx.Level or 1) >= u.Level or (ctx.Owned and ctx.Owned.Abilities and ctx.Owned.Abilities[id]) then
			result.Abilities[id] = true
		end
	end
	return result
end

return ShopCatalog
