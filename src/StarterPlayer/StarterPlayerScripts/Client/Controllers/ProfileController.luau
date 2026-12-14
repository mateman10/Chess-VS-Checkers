--[[
	ProfileController — Chess VS Checkers!
	კლიენტზე მოთამაშის პროფილი (Coins, Gems, დონე, ნივთები, დავალებები...).
	სერვერი აგზავნის ProfileUpdated-ს ყოველ ცვლილებაზე → Changed სიგნალი → UI ახლდება.
	ასევე: Faction War-ის ანგარიში და ღია Party-ების სია.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Signal = require(Shared.Util.Signal)

local ProfileController = {}
ProfileController.Data = nil
ProfileController.Changed = Signal.new() -- (data, previous)
ProfileController.Faction = nil
ProfileController.FactionChanged = Signal.new()
ProfileController.Parties = {}
ProfileController.PartiesChanged = Signal.new()

local function remote(name: string)
	return Shared:WaitForChild("Remotes"):WaitForChild(name)
end

local function set(data)
	if type(data) ~= "table" then
		return
	end
	local previous = ProfileController.Data
	ProfileController.Data = data
	ProfileController.Changed:Fire(data, previous)
end

function ProfileController.Init()
	remote("ProfileUpdated").OnClientEvent:Connect(set)
	remote("FactionStatus").OnClientEvent:Connect(function(status)
		ProfileController.Faction = status
		ProfileController.FactionChanged:Fire(status)
	end)
	remote("PartyList").OnClientEvent:Connect(function(payload)
		ProfileController.Parties = payload and payload.Parties or {}
		ProfileController.PartiesChanged:Fire(ProfileController.Parties)
	end)
	task.spawn(function()
		local ok, data = pcall(function()
			return remote("GetProfile"):InvokeServer()
		end)
		if ok and data and not ProfileController.Data then
			set(data)
		end
	end)
end

function ProfileController.Get()
	return ProfileController.Data
end

-- მოუწოდებს fn-ს ახლავე (თუ მონაცემი უკვე არის) და ყოველ ცვლილებაზე
function ProfileController.Observe(fn)
	if ProfileController.Data then
		task.spawn(fn, ProfileController.Data)
	end
	return ProfileController.Changed:Connect(fn)
end

function ProfileController.Owns(category: string, id: string): boolean
	local d = ProfileController.Data
	return d ~= nil and d.Owned[category] ~= nil and d.Owned[category][id] == true
end

function ProfileController.HasPass(key: string): boolean
	local d = ProfileController.Data
	return d ~= nil and d.Passes ~= nil and d.Passes[key] == true
end

function ProfileController.Invoke(name: string, payload)
	local ok, result = pcall(function()
		return remote(name):InvokeServer(payload)
	end)
	if ok then
		return result
	end
	return { Ok = false, Message = "Connection problem — try again." }
end

return ProfileController
