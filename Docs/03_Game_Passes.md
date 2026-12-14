# 💳 Game Passes — რა შექმნა, რა სახელით და როგორ დააკავშირო

> 5 Pass, ჯამში **161 R$**. არც ერთი არ აძლევს უპირატესობას PvP მატჩში (არა Pay-to-Win).
> აიკონები მზადაა: `Assets/GamePasses/*.png` (512×512). Roblox Pass-ის აიკონს **წრედ ჭრის** — ყველა აიკონი ისეა დახატული, რომ მთავარი ნაწილი წრეში ჩანდეს.

---

## სია (შექმენი ზუსტად ამ სახელებით)

### 1) 👑 VIP Club — **49 R$**
- **აიკონი:** `Assets/GamePasses/01_VIP_Club.png`
- **Name:** `VIP Club`
- **Description (დააკოპირე):**
```
👑 Join the VIP Club!
✨ Golden VIP chat tag and nameplate
🛋️ Access to the VIP Lounge in the lobby
🪑 Golden VIP table
🪙 +20% Coins from every match
🎁 Daily VIP chest: +50 Coins and +1 Gem
```
- **კოდის Key:** `VIP`

### 2) 🪙 Double Coins — **39 R$**
- **აიკონი:** `Assets/GamePasses/02_Double_Coins.png`
- **Name:** `Double Coins`
- **Description:**
```
🪙 Earn 2X Coins forever!
Doubles Coins from matches, quests and daily rewards.
Unlock skins, boards and emotes twice as fast! 🚀
```
- **კოდის Key:** `DoubleCoins`

### 3) 🎉 Emote Party — **19 R$**
- **აიკონი:** `Assets/GamePasses/03_Emote_Party.png`
- **Name:** `Emote Party`
- **Description:**
```
🎉 8 exclusive animated emotes with funny sounds!
🎺 Party Horn · 🕺 Disco · 😂 LOL · 🤯 Mind Blown
💪 Flex · 😏 Too Easy · 🎯 Clutch · 🥳 Hype
Show your opponent how you really feel!
```
- **კოდის Key:** `EmoteParty`

### 4) 💎 Royal Skins Pack — **29 R$**
- **აიკონი:** `Assets/GamePasses/04_Royal_Skins.png`
- **Name:** `Royal Skins Pack`
- **Description:**
```
💎 4 exclusive Legendary items:
👑 Golden Royals – chess skin
💠 Crystal Swarm – checkers skin
🟨 Royal Gold – board theme
✨ Golden Bonk – capture effect
Cosmetic only – look legendary on every board!
```
- **კოდის Key:** `RoyalSkins`

### 5) 🎊 Party Host — **25 R$**
- **აიკონი:** `Assets/GamePasses/05_Party_Host.png`
- **Name:** `Party Host`
- **Description:**
```
🎊 Host Party tables with YOUR rules!
⏱️ Choose the turn timer
❓ Turn Mystery Boxes on or off
⚡ Set the starting energy
💥 Turn Board Collapse on or off
Friends join your table for FREE! 🎉
```
- **კოდის Key:** `PartyHost`

---

## როგორ შექმნა (ნაბიჯ-ნაბიჯ)

1. გადი **create.roblox.com** → **Dashboard** → **Creations** → აირჩიე შენი თამაში „Chess VS Checkers!“.
2. მარცხნივ: **Monetization** → **Passes** → **Create a Pass**.
3. ატვირთე აიკონი (PNG), ჩაწერე **Name** და **Description** ზემოდან → **Create Pass**.
4. დააჭირე შექმნილ Pass-ს → მარცხნივ **Sales** → ჩართე **Item for Sale** → ჩაწერე **ფასი** → **Save Changes**.
5. Pass-ის **ID** დააკოპირე: Pass-ის ბარათზე **⋯ → Copy Asset ID** (ან ბრაუზერის მისამართიდან — ციფრები).
6. გაიმეორე 5-ივე Pass-ისთვის.

---

## როგორ დააკავშირო თამაშთან

Explorer-ში: **ReplicatedStorage → Shared → Config → GamePassConfig** (ეს ფაილი Setup სკრიპტმა უკვე შექმნა).
გახსენი და `0`-ების ნაცვლად ჩასვი შენი ID-ები:

```lua
local GamePassConfig = {
	VIP         = { Id = 0, Name = "VIP Club",         Price = 99 },
	DoubleCoins = { Id = 0, Name = "Double Coins",     Price = 79 },
	EmoteParty  = { Id = 0, Name = "Emote Party",      Price = 49 },
	RoyalSkins  = { Id = 0, Name = "Royal Skins Pack", Price = 69 },
	PartyHost   = { Id = 0, Name = "Party Host",       Price = 59 },
}
```

მაგალითი: თუ VIP Club-ის ID არის `123456789`, მაშინ: `VIP = { Id = 123456789, ... }`.

> ✅ ან უბრალოდ მომწერე 5 ID ასე: „VIP = …, DoubleCoins = …“ — და ეტაპი 4-ში მე თვითონ ჩავსვამ კოდში.

---

## სურვილისამებრ (მოგვიანებით): Developer Products
Pass-ები ერთჯერადი ყიდვაა. თუ შემოსავლის გაზრდა გინდა, ეტაპი 4-ში შეიძლება დავამატოთ **Gem Packs** (Developer Products, მრავალჯერადი): 💎 50 = 25 R$, 💎 150 = 65 R$, 💎 400 = 149 R$. Gems მხოლოდ კოსმეტიკისთვისაა — არა Pay-to-Win.
