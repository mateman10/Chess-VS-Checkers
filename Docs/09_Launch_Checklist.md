# ✅ თამაშის გაშვება — რა უნდა გააკეთო ხელით (v2.9.7)

ამ ნაბიჯებს სკრიპტი ვერ გააკეთებს: საჭიროა შენი Roblox ანგარიში ან ფაილების ატვირთვა.
მიჰყევი თანმიმდევრობით. ყველაფერს დაახლოებით 30–40 წუთი სჭირდება.

---

## 1. ახალი ვერსიის ჩასმა Studio-ში (5 წთ)
1. გახსენი Studio და შენი თამაში. დარწმუნდი, რომ თამაში **გაჩერებულია** (■ Stop).
2. **View** მენიუში ჩართე **Command Bar** და **Output**.
3. Notepad-ით გახსენი `Build/Installer/INSTALL_ALL.lua` → Ctrl+A → Ctrl+C → Command Bar-ში Ctrl+V → Enter.
4. ბოლოს Output-ში უნდა დაიწეროს: `v2.9.7 — ALL installed (65 scripts)`.
5. დააჭირე **Play**-ს და შეამოწმე, რომ ეკრანის ქვედა-მარცხენა კუთხეში **v2.9.7** წერია.

## 2. ხმები (2 წთ) — Docs/08_Sounds_Upload.md
1. **Window → Asset Manager → Import** და აირჩიე `Assets\Audio\CvC_SFX.wav` და `CvC_Music.wav`.
2. ორივე გადაათრიე Explorer-ში, **SoundService**-ზე. სახელები არ შეცვალო.

## 3. DataStore-ის ჩართვა (1 წთ) — **აუცილებელია!**
ამის გარეშე მოთამაშეების მონეტები და ნივთები არ შეინახება.
1. **File → Game Settings → Security**.
2. ჩართე **Enable Studio Access to API Services**.
3. დააჭირე **Save**-ს.

## 4. Game Pass-ები (10 წთ) — Docs/03_Game_Passes.md
1. Studio-ში: **File → Publish to Roblox** (თამაში ჯერ უნდა გამოქვეყნდეს).
2. გადადი create.roblox.com-ზე → **Creations** → შენი თამაში → **Monetization** → **Passes** → **Create a Pass**.
3. თითოეულ პასს ატვირთე იკონი `Assets\GamePasses`-დან. მერე: **Sales → Item for Sale** და ჩაწერე ფასი:

| პასი | იკონი | ფასი |
|---|---|---|
| VIP Club | 01_VIP_Club.png | 49 R$ |
| Double Coins | 02_Double_Coins.png | 39 R$ |
| Emote Party | 03_Emote_Party.png | 19 R$ |
| Royal Skins Pack | 04_Royal_Skins.png | 29 R$ |
| Party Host | 05_Party_Host.png | 25 R$ |

4. ✅ ID-ები უკვე ჩაწერილია კოდში (v2.9.7).

## 5. ლოგო, სურათი და აღწერა (5 წთ)
1. create.roblox.com → შენი თამაში → **Places → Start Place**.
2. **Place Icon** → `Assets\Logo\GameIcon_512.png`.
3. **Thumbnails** → `Assets\Logo\Thumbnail_1920x1080.png`. ძველი სურათი წაშალე.
4. **Basic Info**:
   - სახელი: **Chess VS Checkers!**
   - აღწერა: დააკოპირე `Docs\Roblox_Description_COPY.txt`-დან.
   - ჟანრი: **Strategy**.
5. **Save**.

## 6. ასაკობრივი კითხვარი (3 წთ) — **აუცილებელია** საჯაროდ გასაშვებად
1. create.roblox.com → შენი თამაში → **Audience → Maturity & Compliance** (ან **Experience Questionnaire**).
2. უპასუხე სიმართლით: ძალადობა არ არის, სისხლი არ არის, ჩატი სტანდარტულია. თამაში მიიღებს რეიტინგს „Minimal“ / „All Ages“.

## 7. პარამეტრები (2 წთ)
create.roblox.com → შენი თამაში → **Places → Configure**:
- **Max Players**: 12.
- **Devices**: მონიშნე Computer, Phone და Tablet.
- **Genre**: Strategy.

## 8. გამოქვეყნება (1 წთ)
1. Studio → **File → Publish to Roblox**.
2. create.roblox.com → შენი თამაში → **Privacy: Public**.
3. თამაში ჩართე roblox.com-დან და შეამოწმე: ბოტთან თამაში, მაღაზია, ხმები.

---

## (არასავალდებულო) კიდევ რა შეიძლება
- **Group**: თუ Roblox Group გაქვს, მისი ID გამომიგზავნე. წევრობისთვის მოთამაშე მიიღებს 300 🪙-ს და ტიტულს.
- **პრომო კოდები** (სოციალურ ქსელებში გასავრცელებლად): `RELEASE` (250 🪙), `CHECKMATE` (150 🪙), `KINGME` (5 💎), `CRUSH` (100 🪙).
- **რეკლამა**: create.roblox.com → **Ads Manager** → Sponsored Experience. შეიძლება დაბალი ბიუჯეტით (მაგ. 100–300 R$).

## ❓ თუ რამე არ მუშაობს
**View → Output**-ში წითლად დაწერილი ტექსტი დააკოპირე და გამომიგზავნე.
