--[[
	CodesService — Chess VS Checkers!
	🎟️ პრომო კოდების გააქტიურება (CodesConfig). თითო მოთამაშეზე — ერთხელ.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CodesConfig = require(Shared.Config.CodesConfig)

local Services = script.Parent
local RemoteService = require(Services.RemoteService)
local DataService = require(Services.DataService)
local EconomyService = require(Services.EconomyService)

local CodesService = {}

local function expired(def): boolean
	if not def.Expires then
		return false
	end
	local y, m, d = string.match(def.Expires, "^(%d+)-(%d+)-(%d+)$")
	if not y then
		return false
	end
	local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 23, min = 59, sec = 59 })
	return os.time() > t
end

function CodesService.Init()
	RemoteService.Get("RedeemCode").OnServerInvoke = function(player, code)
		if type(code) ~= "string" or #code > 40 or not RemoteService.RateLimit(player, "Code", 1.5) then
			return { Ok = false, Message = "Slow down!" }
		end
		local data = DataService.Get(player)
		if not data then
			return { Ok = false, Message = "Loading… try again." }
		end
		local key = string.upper((string.gsub(code, "%s", "")))
		local def = CodesConfig[key]
		if not def then
			return { Ok = false, Message = "❌ Invalid code." }
		end
		if expired(def) then
			return { Ok = false, Message = "⌛ This code has expired." }
		end
		if data.RedeemedCodes[key] then
			return { Ok = false, Message = "✅ You already used this code." }
		end
		data.RedeemedCodes[key] = os.time()
		EconomyService.AddCurrency(player, def.Coins, def.Gems)
		local parts = {}
		if def.Coins then
			table.insert(parts, "+" .. def.Coins .. " 💰")
		end
		if def.Gems then
			table.insert(parts, "+" .. def.Gems .. " 💎")
		end
		return { Ok = true, Message = "🎉 Code redeemed! " .. table.concat(parts, " ") }
	end
end

return CodesService
