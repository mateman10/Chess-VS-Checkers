--[[
	AbilityConfig — Chess VS Checkers!
	Type: "Quick" = სვლამდე, სვლას არ ცვლის | "Action" = სვლის ნაცვლად
	Ultimate = true → 8 ⚡, მატჩში მაქს. BalanceConfig.UltimateMaxUses-ჯერ, სვლაში 1-ჯერ
]]

local AbilityConfig = {}

AbilityConfig.Abilities = {
	-------------------------------------------------- 👑 ROYAL COURT
	RoyalGuard = {
		Side = "Chess", Cost = 4, Type = "Quick", Ultimate = false, Icon = "🛡️",
		Name = "Royal Guard",
		Description = "Give one of your pieces a shield (max 2 HP). 3 uses per match.",
		MaxUses = 3,
		Unlock = nil,
	},
	CastleSwap = {
		Side = "Chess", Cost = 3, Type = "Action", Ultimate = false, Icon = "💣",
		Name = "Cannon Shot",
		Description = "Capture any checker — and the checkers right beside it.",
		Range = 2,
		Unlock = nil,
	},
	Reinforcements = {
		Side = "Chess", Cost = 4, Type = "Action", Ultimate = false, Icon = "♟️",
		Name = "Reinforcements",
		Description = "3 new Pawns join your army.",
		MaxUses = 3,
		Unlock = nil,
	},
	GrandTactic = {
		Side = "Chess", Cost = 0, Type = "Quick", Ultimate = true, Icon = "⭐",
		Name = "Triple Strike",
		Description = "Make 3 moves this turn with different pieces.",
		Unlock = nil,
	},
	BishopBlink = {
		Side = "Chess", Cost = 3, Type = "Action", Ultimate = false, Icon = "🔮",
		Name = "Bishop Blink",
		Description = "A Bishop teleports to an empty square of the same color within 3 squares.",
		Range = 3,
		Unlock = { Level = 5, Coins = 500 },
	},
	RoyalFreeze = {
		Side = "Chess", Cost = 4, Type = "Quick", Ultimate = false, Icon = "❄️",
		Name = "Ice Wall",
		Description = "Freeze a checker and all checkers around it for 2 turns.",
		Unlock = { Level = 10, Coins = 750 },
	},
	QueensStorm = {
		Side = "Chess", Cost = 8, Type = "Action", Ultimate = true, Icon = "🌪️",
		Name = "Queen's Storm",
		Description = "Move your Queen. Every capture lets her move again (up to 3).",
		Unlock = { Level = 15, Coins = 1500 },
	},

	-------------------------------------------------- 🔴 CHECKER SWARM
	Dash = {
		Side = "Checkers", Cost = 2, Type = "Action", Ultimate = false, Icon = "⚡",
		Name = "Charge",
		Description = "A checker charges up to 3 squares diagonally forward.",
		Unlock = nil,
	},
	StackUp = {
		Side = "Checkers", Cost = 3, Type = "Action", Ultimate = false, Icon = "🏰",
		Name = "Stack Up",
		Description = "Stack a checker on a neighbouring checker to build a Tower (2 HP).",
		Unlock = nil,
	},
	BounceBack = {
		Side = "Checkers", Cost = 4, Type = "Action", Ultimate = false, Icon = "♻️",
		Name = "Respawn x3",
		Description = "Up to 3 captured checkers return on your back row.",
		MaxUses = 3,
		Unlock = nil,
	},
	KingMe = {
		Side = "Checkers", Cost = 0, Type = "Quick", Ultimate = true, Icon = "👑",
		Name = "Double Crown",
		Description = "Crown a checker — and your most advanced checker too.",
		Unlock = nil,
	},
	SwapHop = {
		Side = "Checkers", Cost = 3, Type = "Action", Ultimate = false, Icon = "💣",
		Name = "Swarm Bomb",
		Description = "A checker explodes and captures every chess piece next to it (not the King).",
		Range = 3,
		Unlock = { Level = 5, Coins = 500 },
	},
	StickyGoo = {
		Side = "Checkers", Cost = 4, Type = "Quick", Ultimate = false, Icon = "🕸️",
		Name = "Tar Trap",
		Description = "Trap an empty square for 3 rounds. Chess pieces that enter get stuck.",
		Unlock = { Level = 10, Coins = 750 },
	},
	RainbowRush = {
		Side = "Checkers", Cost = 8, Type = "Action", Ultimate = true, Icon = "⏩",
		Name = "Swarm Surge",
		Description = "All your checkers step 1 square forward at once.",
		Unlock = { Level = 15, Coins = 1500 },
	},
}

-- 🎲 სპეციალური ტაქტიკები: თითო მხარეს 5 — მატჩის დასაწყისში შემთხვევით 1 ამოგივა (მატჩში 1-ჯერ)
AbilityConfig.SpecialPool = {
	Chess = { "GrandTactic", "CastleSwap", "Reinforcements", "RoyalFreeze", "QueensStorm" },
	Checkers = { "KingMe", "Dash", "BounceBack", "SwapHop", "RainbowRush" },
}

AbilityConfig.DefaultLoadout = {
	Chess = { "GrandTactic" },
	Checkers = { "KingMe" },
}

-- სლოტები: 1-3 ჩვეულებრივი, 4 = Ultimate
AbilityConfig.SlotCount = 1 -- 🎯 მარტივი წესები: თითო გუნდს 1 სპეციალური სვლა

-- ამოწმებს არის თუ არა Loadout სწორი (სერვერი იყენებს)
function AbilityConfig.IsValidLoadout(side, loadout)
	if type(loadout) ~= "table" or #loadout ~= AbilityConfig.SlotCount then
		return false
	end
	local seen = {}
	for slot, id in ipairs(loadout) do
		local def = AbilityConfig.Abilities[id]
		if not def or def.Side ~= side or seen[id] then
			return false
		end
		if (slot == AbilityConfig.SlotCount) ~= def.Ultimate then
			return false
		end
		seen[id] = true
	end
	return true
end

return AbilityConfig
