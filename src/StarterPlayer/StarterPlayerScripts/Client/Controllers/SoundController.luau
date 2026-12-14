--[[
	SoundController — Chess VS Checkers!
	• Play(name, position?, pitch?) — ეფექტი ერთი „Sound Sprite“ ფაილიდან (PlaybackRegion)
	   position-ით = 3D ხმა დაფაზე
	• Jingle(name) — მოკლე მელოდია (J_Victory, J_Crown ...)
	• ლობის მუსიკა; მატჩის დროს უფრო ჩუმად
	ID-ები: ReplicatedStorage → Shared → Config → SoundConfig (SpriteId, MusicId)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SoundConfig = require(Shared.Config.SoundConfig)

local SoundController = {}
SoundController.Volume = 1

local folder: Folder
local music: Sound? = nil
local enabled = false
local spriteId = ""
local musicId = ""

-- 🔎 Studio-ში შემოტანილი (Asset Manager → გადათრეული) ხმების ავტომატური პოვნა სახელით
local function findImported(keys)
	for _, container in { SoundService, game:GetService("ReplicatedStorage"), workspace } do
		for _, d in container:GetDescendants() do
			if d:IsA("Sound") and d.SoundId ~= "" and not d:IsDescendantOf(folder) then
				local name = string.lower((string.gsub(d.Name, "[%s%-]", "_")))
				for _, k in keys do
					if string.find(name, k, 1, true) then
						d.Playing = false
						return d.SoundId
					end
				end
			end
		end
	end
	return ""
end
local lastPlayed = {}

local function makeSound(name: string, parent: Instance, pitch: number?)
	local region = SoundConfig.Sprite[name]
	if not region then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = spriteId
	s.Volume = (SoundConfig.Volumes[name] or 0.5) * SoundController.Volume
	s.PlaybackSpeed = (pitch or 1) * (if string.sub(name, 1, 2) == "J_" then 1 else (0.97 + math.random() * 0.06))
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(region.Start, region.Start + region.Length)
	s.RollOffMinDistance = 40
	s.RollOffMaxDistance = 250
	s.Parent = parent
	return s, region.Length
end

function SoundController.Init()
	folder = Instance.new("Folder")
	folder.Name = "CvCSounds"
	folder.Parent = SoundService
	task.spawn(function()
		-- ჯერ SoundConfig-ის ID, თუ ცარიელია — ვეძებთ Studio-ში შემოტანილ "CvC_SFX" / "CvC_Music" ხმებს (10 წამამდე)
		local t0 = os.clock()
		repeat
			spriteId = if SoundConfig.SpriteId ~= "" then SoundConfig.SpriteId else findImported({ "cvc_sfx", "cvcsfx" })
			musicId = if SoundConfig.MusicId ~= "" then SoundConfig.MusicId else findImported({ "cvc_music", "cvcmusic" })
			if spriteId == "" or musicId == "" then
				task.wait(1)
			end
		until (spriteId ~= "" and musicId ~= "") or os.clock() - t0 > 10
		SoundController.StartAudio()
	end)
end

function SoundController.StartAudio()
	enabled = spriteId ~= ""
	if not enabled then
		warn("[Sounds] No sound file found → effects are muted. Import Assets/Audio/CvC_SFX.wav into Studio (see Docs/08_Sounds_Upload.md).")
	else
		task.spawn(function()
			local probe = Instance.new("Sound")
			probe.SoundId = spriteId
			pcall(function()
				ContentProvider:PreloadAsync({ probe })
			end)
		end)
	end
	if musicId ~= "" and not music then
		music = Instance.new("Sound")
		music.Name = "LobbyMusic"
		music.SoundId = musicId
		music.Volume = SoundConfig.MusicVolume
		music.Looped = true
		music.Parent = SoundService
		music:Play()
		if SoundController.RefreshMusic then
			SoundController.RefreshMusic()
		end
	end
end

function SoundController.Play(name: string, position: Vector3?, pitch: number?)
	if not enabled or not folder or SoundController.Volume <= 0 then
		return
	end
	-- ერთი და იგივე ხმა ძალიან ხშირად არ ჟღერდეს (ყურს არ აწუხებს)
	local now = os.clock()
	if lastPlayed[name] and now - lastPlayed[name] < 0.05 then
		return
	end
	lastPlayed[name] = now
	if position then
		local holder = Instance.new("Part")
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(0.2, 0.2, 0.2)
		holder.Position = position
		holder.Parent = workspace
		local s, length = makeSound(name, holder, pitch)
		if s then
			s:Play()
			Debris:AddItem(holder, length / s.PlaybackSpeed + 0.5)
		else
			holder:Destroy()
		end
	else
		local s, length = makeSound(name, folder, pitch)
		if s then
			s:Play()
			Debris:AddItem(s, length / s.PlaybackSpeed + 0.5)
		end
	end
end

function SoundController.Jingle(name: string)
	SoundController.Play("J_" .. name)
end

local musicLevel, ducked = 0.5, false
local function applyMusic()
	if music then
		music.Volume = SoundConfig.MusicVolume * 2 * musicLevel * (if ducked then 0.35 else 1)
	end
end

function SoundController.SetMusicVolume(v: number)
	musicLevel = v
	applyMusic()
end

function SoundController.SetMusicDucked(on: boolean)
	ducked = on
	applyMusic()
end

SoundController.RefreshMusic = applyMusic

return SoundController
