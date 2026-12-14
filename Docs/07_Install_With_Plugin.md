# 🧩 ჩასმა პლაგინით (Command Bar-ის გარეშე)

Command Bar-ს ძალიან დიდი ტექსტი (560 KB) ვერ აიტანს — ამიტომ „არ რეაგირებს“. ეს გზა უფრო მარტივი და საიმედოა.

## ერთხელ: პლაგინის დაყენება
1. Roblox Studio → ზედა ჩანართი **PLUGINS** → დააჭირე **Plugins Folder** (გაიხსნება ფოლდერი).
2. ამ ფოლდერში ჩააგდე (გადაათრიე) ფაილი:
   **`Build/Installer/ChessVsCheckers_Installer_Plugin.rbxmx`**
3. **დახურე და თავიდან გახსენი Roblox Studio.**

## ყოველ ჯერზე: თამაშის ჩასმა / განახლება
1. გახსენი შენი თამაში Studio-ში.
2. ზედა ჩანართი **PLUGINS** → იქ გამოჩნდება ღილაკი **„Install Game“** (ჯგუფი „Chess VS Checkers!“) → დააჭირე.
3. თუ Studio იკითხავს **„Script Injection“** ნებართვას → **Allow** → ისევ დააჭირე **Install Game**.
4. Output-ში (**View → Output**) დაიწერება: **`✅ Chess VS Checkers! installed!`**
5. **File → Publish to Roblox** ✅

> ℹ️ ახალი ვერსიის შემთხვევაში უბრალოდ ძველი პლაგინის ფაილი შეცვალე ახლით (იგივე ფოლდერში) და Studio თავიდან გახსენი.

---

## 🅱️ სხვა გზა (პლაგინის გარეშე, 100% საიმედო)
1. Explorer-ში წაშალე: `ReplicatedStorage → Shared`, `ServerScriptService → Server`, `StarterPlayer → StarterPlayerScripts → Client` (თუ არსებობს).
2. მარჯვენა ღილაკი **ReplicatedStorage** → **Insert from File…** → `Build/Models/Shared.rbxmx`
3. მარჯვენა ღილაკი **ServerScriptService** → **Insert from File…** → `Build/Models/Server.rbxmx`
4. მარჯვენა ღილაკი **StarterPlayer → StarterPlayerScripts** → **Insert from File…** → `Build/Models/Client.rbxmx`
5. **File → Publish to Roblox**

## 🅲 Command Bar (თუ მაინც გინდა)
`Build/Installer/` ფოლდერში არის **18 პატარა ნაწილი** (`INSTALL_PART_01_of_18.lua` … `18_of_18`, თითო ~35 KB).
თითოეული: გახსენი → Ctrl+A → Ctrl+C → Command Bar (**ეკრანის ქვემოთ გრძელი ველი**, არა Script-ის ფანჯარა) → Ctrl+V → **Enter** (არა ▶ Run/Play ღილაკი). დაელოდე Output-ში `✅ … PART N/18 installed` და გადადი შემდეგზე.
