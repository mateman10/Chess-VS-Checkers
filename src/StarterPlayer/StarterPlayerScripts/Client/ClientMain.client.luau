--[[
	ClientMain — Chess VS Checkers! კლიენტის გამშვები.
	ყველა UI და Controller მოდულს ტვირთავს, შემდეგ იძახებს Init() → Start().
	მოდული, რომელიც ჯერ არ არის დაწერილი (ცარიელი შაბლონი), უბრალოდ გამოტოვდება.
]]

local Client = script.Parent
local UI = Client:WaitForChild("UI")
local Controllers = Client:WaitForChild("Controllers")

local ORDER = {
	UI:WaitForChild("UIKit"),
	UI:WaitForChild("Notifications"),
	Controllers:WaitForChild("ProfileController"),
	Controllers:WaitForChild("SoundController"),
	Controllers:WaitForChild("EffectsController"),
	Controllers:WaitForChild("CameraController"),
	Controllers:WaitForChild("BoardRenderer"),
	Controllers:WaitForChild("InputController"),
	UI:WaitForChild("PlayMenu"),
	UI:WaitForChild("ResultsUI"),
	UI:WaitForChild("SettingsUI"),
	UI:WaitForChild("ShopUI"),
	UI:WaitForChild("InventoryUI"),
	UI:WaitForChild("QuestsUI"),
	UI:WaitForChild("DailyRewardUI"),
	UI:WaitForChild("CodesUI"),
	UI:WaitForChild("FactionUI"),
	UI:WaitForChild("HUD"),
	UI:WaitForChild("MatchHUD"),
	UI:WaitForChild("WelcomeUI"),
	Controllers:WaitForChild("LobbyController"),
}

-- სხვა მოდულები (ეტაპი 3–4), თუ არსებობს
for _, folder in { Controllers, UI } do
	for _, m in folder:GetChildren() do
		if m:IsA("ModuleScript") and not table.find(ORDER, m) then
			table.insert(ORDER, m)
		end
	end
end

local loaded = {}
for _, module in ORDER do
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" then
		table.insert(loaded, { Name = module.Name, Module = result })
	elseif not ok then
		warn("[ClientMain] " .. module.Name .. ": " .. tostring(result))
	end
end

for _, entry in loaded do
	if type(entry.Module.Init) == "function" then
		local ok, err = pcall(entry.Module.Init)
		if not ok then
			warn("[ClientMain] " .. entry.Name .. ".Init: " .. tostring(err))
		end
	end
end
for _, entry in loaded do
	if type(entry.Module.Start) == "function" then
		task.spawn(function()
			local ok, err = pcall(entry.Module.Start)
			if not ok then
				warn("[ClientMain] " .. entry.Name .. ".Start: " .. tostring(err))
			end
		end)
	end
end

print("♟️ Chess VS Checkers! client ready")
