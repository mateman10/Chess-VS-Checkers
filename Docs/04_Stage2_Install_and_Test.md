# 🚀 ეტაპი 2 — როგორ ჩავსვა Roblox Studio-ში და როგორ შევამოწმო

## ✅ ვარიანტი A (რეკომენდებული, ყველაზე მარტივი)

1. გახსენი ფოლდერი `Build` და ორჯერ დააწკაპუნე ფაილზე **`ChessVsCheckers.rbxlx`** → გაიხსნება Roblox Studio-ში.
   (თუ ავტომატურად არ გაიხსნა: Roblox Studio → **File → Open from File…** → აირჩიე ეს ფაილი.)
2. ზედა მენიუ: **File → Publish to Roblox As…**
   - თუ თამაში უკვე შექმენი → აირჩიე **„Chess VS Checkers!“** → **Overwrite**.
   - თუ ჯერ არ შეგიქმნია → **Create new game** → სახელი: `Chess VS Checkers!`
3. **Home → Game Settings → Security** → ✅ **Enable Studio Access to API Services** → Save.
4. (სურვილისამებრ, ლამაზი განათებისთვის) Explorer → **Lighting** → Properties → **Technology** → `Future`.

## 🔁 ვარიანტი B (თუ შენს არსებულ ფაილში გინდა ჩასმა)

1. Explorer-ში წაშალე ეტაპი 1-ის ცარიელი ფოლდერები:
   - `ReplicatedStorage → Shared`
   - `ServerScriptService → Server`
   - `StarterPlayer → StarterPlayerScripts → Client`
2. დააწკაპუნე მარჯვენა ღილაკით **ReplicatedStorage** → **Insert from File…** → `Build/Models/Shared.rbxmx`
3. მარჯვენა ღილაკი **ServerScriptService** → **Insert from File…** → `Build/Models/Server.rbxmx`
4. მარჯვენა ღილაკი **StarterPlayer → StarterPlayerScripts** → **Insert from File…** → `Build/Models/Client.rbxmx`
5. თუ Workspace-ში დგას **Baseplate** — არ ინერვიულო, თამაში თავისით წაშლის.

---

## 🧪 როგორ შევამოწმო (Studio-ში დააჭირე ▶ **Play**)

| რა უნდა ნახო | როგორ |
|---|---|
| 🏝️ მცურავი კუნძული, ჭადრაკის დაფის იატაკი, შებინდების ცა | Play-ს დაჭერისთანავე |
| ⛲ შადრევანი + მბრუნავი მეფე და დამკა + „CHESS VS CHECKERS!“ ჰოლოგრამა | შენს წინ, ცენტრში |
| 🪑 8 მაგიდა ლურჯი/წითელი სკამებით | ცენტრის გარშემო |
| ⚡ Quick Match პორტალი | ჩრდილოეთით (შადრევნის უკან). მიდი → **E** → Play ფანჯარა |
| 🤖 Bot Arena — 4 ფერადი კარი | სამხრეთით (შენს უკან). მიდი კართან → **E** |
| 🛒 მაღაზია + მასკოტები Sir Pawnsworth 🎩 და Lady Checkra 💅 | აღმოსავლეთით |
| 🏆 ლიდერბორდები | დასავლეთით (ეტაპი 4-ში შეივსება) |
| 🎈 Jump Pad-ები | მწვანე მბზინავი დისკები გიგანტურ ფიგურებთან — დადექი და აფრინდები! |
| ▶ PLAY ღილაკი | ეკრანის ქვემოთ |

### ბოტთან მატჩი
1. **▶ PLAY → 🤖 VS BOT** → აირჩიე 🐣 EASY → **PLAY VS BOT**.
2. გადაგიყვანს **არენაზე**, დაგსვამს სკამზე, მოპირდაპირედ დაჯდება **რობოტი** (ეკრანზე ცხოველის ემოჯით).
3. ნახავ **VS ეკრანს** და **კამერის ტრიალს** დაფის გარშემო.
4. ზემოთ: Army HP, ⚡ ენერგია, ვისი სვლაა, ⏱️ ტაიმერი, რაუნდი. ქვემოთ მარცხნივ — მოვლენები (BONK!, SQUISH!, DOUBLE HOP!...).
5. ⚠️ **3D დაფა ჯერ არ ჩანს** — ის ეტაპი 3-შია. ამიტომ შენს სვლაზე დააჭირე **🤖 AUTO MOVE** (სერვერი შენ ნაცვლად ჭკვიანურად ითამაშებს), რომ მატჩი ბოლომდე მიიყვანო და შედეგი ნახო.
6. მატჩის ბოლოს — **VICTORY / DEFEAT / DRAW** → ლობიში დაბრუნება.
7. 🦉 HARD ბოტის მოგების შემდეგ 🐉 EXPERT კარზე **ბოქლომი გაქრება**.

### ორ მოთამაშიანი ტესტი (Quick Match და მაგიდები)
Studio: **Test → Clients and Servers → 2 Players → Start**. გაიხსნება 2 ფანჯარა.
- **Quick Match:** ორივე ფანჯარაში **▶ PLAY → ⚡ FIND MATCH** → დაწყვილდებიან და არენაზე გადავლენ.
- **მაგიდა:** ერთი დაჯდეს ლურჯ სკამზე, მეორე — წითელზე (ან **E** სკამთან) → „Starting in 3…“ → მატჩი.
- **Spectate:** მესამე მოთამაშე LIVE მაგიდასთან → **E (Watch)**.
- **რიგში ლოდინი 20 წამი** → გამოჩნდება შეთავაზება „Play vs 🦊 Foxy Bot while you wait?“

### 🤖 ბოტების ავტომატური ტესტი (არასავალდებულო)
`ReplicatedStorage → Shared → Config → GameConfig` → `DebugSelfTestInStudio = true` → Play → Output-ში დაიწერება ბოტი-ბოტის წინააღმდეგ მატჩის შედეგი.

---

## ❗ თუ რამე არ მუშაობს
1. გახსენი **View → Output**.
2. გადაუღე სქრინშოტი ან დააკოპირე **წითელი** ტექსტი და მომწერე — მაშინვე გავასწორებ.

> ℹ️ Studio-ში შეიძლება გამოჩნდეს ყვითელი გაფრთხილებები (მაგ. ხმებზე) — ეს ნორმალურია, თამაშს არ აფერხებს.
