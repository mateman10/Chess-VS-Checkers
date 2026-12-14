# ♟️ Chess VS Checkers! ⚡ — პროექტის ფაილები

## 🚀 დაიწყე აქედან
**`Docs/07_Install_With_Plugin.md`** — ჩასმა Studio-ს პლაგინით, ერთი ღილაკით „Install Game“ (`Build/Installer/ChessVsCheckers_Installer_Plugin.rbxmx`).
ინსტრუქცია: **`Docs/06_Stage4_Install_and_Launch.md`**
(ან: **`Build/ChessVsCheckers.rbxlx`** — მზა თამაში ერთ ფაილში.)
ჩასმა: **`Docs/04_Stage2_Install_and_Test.md`** · როგორ ვითამაშო და შევამოწმო: **`Docs/05_Stage3_Play_and_Test.md`**

## 📁 ფაილები
| ფაილი | რა არის |
|---|---|
| `Build/ChessVsCheckers.rbxlx` | მთელი თამაში ერთ ფაილში (Studio-ში გასახსნელად) |
| `Build/Models/*.rbxmx` | იგივე, ნაწილებად (არსებულ ფაილში „Insert from File“-ით ჩასასმელად) |
| `src/` | ყველა სკრიპტის წყარო (იგივე სტრუქტურით, რაც Explorer-ში) |
| `Docs/01_Game_Design_Document.md` | სრული დიზაინი: წესები, ბალანსი, უნარები, ეკონომიკა, მაღაზია, Explorer |
| `Docs/02_Roblox_Page_Name_Description.md` | სახელი, აღწერა, Roblox-ის პარამეტრები |
| `Docs/Roblox_Description_COPY.txt` | აღწერა — პირდაპირ დასაკოპირებლად |
| `Docs/03_Game_Passes.md` | 5 Game Pass: სახელები, აღწერები, ფასები, დაკავშირება |
| `Docs/04_Stage2_Install_and_Test.md` | როგორ ჩავსვა Studio-ში |
| `Docs/05_Stage3_Play_and_Test.md` | ეტაპი 3: მართვა, რას ნახავ, შემოწმება, ბალანსის სტატისტიკა |
| `Docs/06_Stage4_Install_and_Launch.md` | ეტაპი 4: ერთი სკრიპტით ჩასმა, Game Pass-ები, შენახვა, გაშვების ჩეკლისტი |
| `Build/Installer/*.lua` | Command Bar-ის ინსტალერი (ერთი დიდი ან 6 ნაწილად) |
| `Tools/Build/build_installer.py` | ინსტალერის აწყობა `src/`-დან |
| `Docs/08_Sounds_Upload.md` | 🎵 ახალი ხმების და მუსიკის ატვირთვა |
| `Assets/Audio/` | ორიგინალური ხმები (CvC_SFX.wav, CvC_Music.wav, preview/) |
| `Tools/Audio/make_sounds.py` | ხმების გენერატორი |
| `Assets/Logo/*.png` | თამაშის აიკონი (ლოგო) და Thumbnail |
| `Assets/GamePasses/*.png` | 5 Game Pass-ის აიკონი |
| `Tools/Build/build_place.py` | `src/`-დან `Build/` ფაილების აწყობა |
| `Tools/Test/*` | წესებისა და ბოტების ავტომატური ტესტები, ბალანსის ექსპერიმენტები |
| `Tools/Art/generate_art.py` | სურათების გენერატორი |
| `Tools/01_Setup_Explorer_Structure.lua` | ეტაპი 1-ის ცარიელი სტრუქტურა (აღარ გჭირდება — `Build/` ჩაანაცვლა) |

## სტატუსი
ეტაპი 1 ✅ · ეტაპი 2 ✅ · ეტაპი 3 ✅ · ეტაპი 4 ✅ — თამაში მზადაა ტესტირებისა და გამოქვეყნებისთვის
