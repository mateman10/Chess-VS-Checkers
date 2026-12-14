--[[
	SoundConfig — Chess VS Checkers!

	🎵 თამაშის ყველა ხმა ორიგინალურია (შექმნილია Tools/Audio/make_sounds.py-ით) და ორ ფაილშია:
	   Assets/Audio/CvC_SFX.wav    — ყველა ეფექტი ერთ ფაილში
	   Assets/Audio/CvC_Music.wav  — ლობის მუსიკა (უწყვეტი ციკლი)

	✅ უმარტივესი: Studio → Asset Manager → Import → ორივე ფაილი → გადაათრიე SoundService-ში.
	   თამაში თავად იპოვის Sound-ებს სახელით „CvC_SFX“ და „CvC_Music“ (ID-ის ჩაწერა არ გჭირდება).
	   (ან ჩაწერე ID ხელით: SpriteId = "rbxassetid://ციფრები", MusicId = "rbxassetid://ციფრები")
	სანამ ხმები არ არის შემოტანილი, თამაში ჩუმადაა. იხ. Docs/08_Sounds_Upload.md
]]

local SoundConfig = {}

SoundConfig.SpriteId = "" -- (არასავალდებულო) CvC_SFX.wav-ის ID
SoundConfig.MusicId = "" -- (არასავალდებულო) CvC_Music.wav-ის ID
SoundConfig.MusicVolume = 0.3

-- თითოეული ეფექტის ხმამაღლობა (0–1)
SoundConfig.Volumes = {
	UIClick = 0.45, UIHover = 0.2, Notify = 0.45, MatchFound = 0.6, JumpPad = 0.55,
	Select = 0.5, Move = 0.75, Hop = 0.55, Land = 0.6, Bonk = 0.8, Crack = 0.6, Squish = 0.7,
	Boing = 0.65, Teleport = 0.55, Slide = 0.45, Goo = 0.6, Freeze = 0.55, Collapse = 0.85,
	Tick = 0.4, Error = 0.45,
	J_YourTurn = 0.5, J_Ability = 0.55, J_Ultimate = 0.7, J_Crown = 0.65, J_Crystal = 0.5,
	J_Combo = 0.6, J_Victory = 0.75, J_Defeat = 0.6, J_Draw = 0.55,
}

-- ხმის ადგილები ფაილში (ავტომატური)
SoundConfig.Sprite = require(script.Parent.SoundSprite)

return SoundConfig
