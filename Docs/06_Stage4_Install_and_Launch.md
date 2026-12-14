# 🚀 ეტაპი 4 — ჩასმა ერთი ჩასმით, Game Pass-ები, შენახვა და გაშვება

## ⚡ ჩასმა
> ✅ **რეკომენდებული:** პლაგინი ერთი ღილაკით — იხ. **`07_Install_With_Plugin.md`** (Command Bar დიდ ფაილს ვერ იტანს).

### Command Bar-ით (ძველი გზა)

1. გახსენი Roblox Studio → შენი თამაში „Chess VS Checkers!“.
2. ზედა მენიუ **View** → ჩართე **Command Bar** და **Output**.
3. გახსენი ფაილი **`Build/Installer/INSTALL_ALL.lua`** (Notepad-ით) → **Ctrl+A** → **Ctrl+C**.
4. დააწკაპუნე Command Bar-ზე (ეკრანის ქვემოთ) → **Ctrl+V** → **Enter**.
5. Output-ში დაიწერება: **`✅ Chess VS Checkers! — ALL installed (63 scripts)`**.
6. **File → Publish to Roblox**.

> 🐢 თუ Studio ჩასმისას გაიჭედა (ფაილი დიდია — 560 KB), გამოიყენე პატარა ნაწილები იმავე ფოლდერიდან, რიგრიგობით:
> `INSTALL_PART_01_of_18.lua` → Enter → `INSTALL_PART_02_of_18.lua` → Enter → … → `INSTALL_PART_18_of_18.lua`.
> თითოეული ნაწილის შემდეგ Output-ში ჩანს `✅ … PART N/18 installed`.

სკრიპტი არსებულ ფაილებს **ანახლებს** და ახლებს ქმნის — სხვა რამეს Workspace-ში არ ეხება. შეცდომის შემთხვევაში **Ctrl+Z** აბრუნებს.

(ალტერნატივა: `Build/ChessVsCheckers.rbxlx` ფაილის გახსნა — იხ. `04_Stage2_Install_and_Test.md`.)

---

## ✅ აუცილებელი ნაბიჯები გაშვებამდე

### 1. 💾 შენახვა (DataStore)
**Home → Game Settings → Security** → ✅ **Enable Studio Access to API Services** → Save.
(ამის გარეშე Studio-ში პროგრესი არ შეინახება. ნამდვილ სერვერზე ყოველთვის ინახება.)

### 2. 💳 Game Pass-ების ID-ები
შექმენი 5 Pass (`03_Game_Passes.md`) და ჩასვი მათი ID-ები:
**ReplicatedStorage → Shared → Config → GamePassConfig** → `Id = 0`-ის ნაცვლად შენი ციფრები.
> ✉️ ან უბრალოდ მომწერე 5 ID — ჩავსვამ `src`-ში და ახალ INSTALL ფაილს ავაწყობ, რომ შემდეგ განახლებებზე არ დაიკარგოს.

### 3. 👥 Roblox Group (სურვილისამებრ)
**GameConfig → `GroupId = 0`** → შენი ჯგუფის ID. ჯგუფის წევრები მიიღებენ **300 🪙 + ტიტულს „Fan“**.

### 4. 🎟️ პრომო კოდები
**Config → CodesConfig**: `RELEASE` (250 🪙), `CHECKMATE` (150 🪙), `KINGME` (5 💎), `CRUSH` (100 🪙). ახალი კოდი = ახალი ხაზი.

---

## 🧪 როგორ შევამოწმო Studio-ში

| რა | როგორ |
|---|---|
| 🎓 მისასალმებელი სლაიდები | პირველ Play-ზე ავტომატურად → ბოლოს „Play Tutorial Match“ → +100 🪙 |
| 🪙💎⭐🏆 ზედა ზოლი | Coins, Gems, დონე + XP ზოლი, Trophies + რანგი |
| მარცხენა მენიუ | 🛒 SHOP · 🎒 ITEMS · 📜 QUESTS · 🎁 DAILY · 🎟️ CODES · ⚔️ FACTION · ⚙️ SETTINGS |
| 🛒 მაღაზია | 3D Preview სკინებზე, დაფებზე. იყიდე → 🎒 ITEMS → EQUIP → მატჩში ნახავ |
| ⚡ Loadout | 🎒 ITEMS → ⚡ Loadout → აირჩიე 3 უნარი + 1 Ultimate → SAVE |
| 🧪 Boosters | იყიდე მაღაზიაში → ▶ PLAY → 🤖 VS BOT → ჩართე ⚡/🛡️. მატჩში: 💡 HINT და ↩️ UNDO |
| 🎉 Party | ▶ PLAY → 🎉 PARTY (ჰოსტისთვის Party Host Pass) |
| 👑 VIP Lounge | ოქროს Pad Quick Match პორტალთან |
| 🏆 ლიდერბორდები | ლობის დასავლეთით (ახლდება 2 წუთში ერთხელ) |
| 💳 Pass-ების ტესტი | **GameConfig → `StudioGrantAllPasses = true`** → Studio-ში ყველა Pass „გაქვს“. ⚠️ გამოქვეყნებამდე დააბრუნე `false` (ნამდვილ სერვერზე ისედაც არ მოქმედებს) |
| ჯილდოები | მოიგე მატჩი → შედეგის ეკრანზე 🪙 / ⭐ / 🏆 + ბონუსები (დღის პირველი მოგება, Win Streak, VIP, x2) |

---

## 📋 რა შედის ეტაპი 4-ში
- **DataStore:** უსაფრთხო შენახვა (pcall, 4 მცდელობა, UpdateAsync, Session Lock, autosave ყოველ 2 წუთში, BindToClose)
- **ეკონომიკა:** ჯილდოები რეჟიმის მიხედვით, დონეები (ყოველ 5 დონეზე 💎), Trophies და რანგები, Win Streak, მეგობრის ბონუსი, ბოტის დღიური ლიმიტი, leaderstats
- **Game Passes:** VIP (+20%, Lounge, ოქროს Nameplate, ჩატის ტეგი, ყოველდღიური ბონუსი) · Double Coins · Emote Party · Royal Skins · Party Host
- **მაღაზია და ინვენტარი:** 6+6 სკინი, 6 დაფა, 6 BONK ეფექტი, 4 ცეკვა, 14 ემოცია, 9 ტიტული, 4 Booster, 6 უნარი
- **Quests** (3 დღიური + 1 კვირის), **Daily** (7 დღე), **Codes**, **⚔️ Faction War**, **🏆 ლიდერბორდები**, **🏷️ Nameplate-ები**, **🎓 Tutorial**, **⚙️ Settings**

## ⚠️ რაც ჯერ არ არის (გულწრფელად)
- **Gem Packs (Developer Products)** — Gems ახლა მხოლოდ თამაშით მოიპოვება. თუ გინდა 💎-ის გაყიდვა Robux-ზე, მომწერე.
- **Piece Mastery** (GDD §17.3) — ჯერ არ არის დამატებული.
- **Console / გეიმპადი** — ტესტირებული არ არის.
- ხმები ჩაშენებული Roblox ხმებია — უკეთესისთვის იხ. `05_Stage3_Play_and_Test.md` → „ხმების გაუმჯობესება“.

## 🚀 გაშვების ჩეკლისტი
1. ✅ Game Pass ID-ები ჩასმულია · `StudioGrantAllPasses = false` · `DebugAutoMove = false`
2. ✅ API Services ჩართულია
3. ✅ Icon და Thumbnail ატვირთულია (`Assets/Logo/`), სახელი და აღწერა (`02_Roblox_Page_Name_Description.md`)
4. ✅ Maturity Questionnaire → All Ages · Server Size 20
5. ✅ **File → Publish to Roblox** → Creator Dashboard → **Public**
6. 🎉 გააზიარე Codes-ით და TikTok-ზე Board Collapse / MEGA COMBO ვიდეოებით!

## ❗ პრობლემის შემთხვევაში
**View → Output** → წითელი ტექსტის სქრინშოტი → მომწერე.
