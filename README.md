# Namoz — Windows Desktop Vidjeti

Windows ish stoli uchun **PowerShell + WPF** va **VBScript** asosida yaratilgan yengil, tashqi kutubxonalarsiz namoz vaqtlari vidjeti.

[screenshot.png]

## Asosiy imkoniyatlar

- **Avtomatik hisoblash usuli (`Get-MethodForCountry`):** 30 dan ortiq davlat nomlari (inglizcha, ruscha, o‘zbekcha lotin/kirill) bo‘yicha Aladhan API `method` kodini (`1`–`23`, standart holatda `3` — MWL) avtomatik tanlaydi.
- **Kesh va oflayn rejim:** Vaqtlar `cache.json` ga saqlanadi (sana, shahar va davlat mos kelsa, API ga qayta so‘rov yubormaydi). Internet bo‘lmasa, pastki panel yashildan (`#1F8A5C`) sariqqa (`#E8A845`) o‘tib, `Интернет йўқ` yozuvini ko‘rsatadi va sanagichni yashiradi.
- **Aniq sanagich (countdown):**
  - `Қуёш` (Sunrise) ro‘yxatda ko‘rinadi, lekin faol namoz va sanagich hisoblashda chetlab o‘tiladi.
  - Xuftondan keyin ertangi Bomdod uchun `+1 kun` bilan sanagich ishlaydi.
  - `DispatcherTimer` har soniyada sana almashganini tekshirib, yarim tunda vaqtlarni avtomatik yangilaydi.
- **Barqaror ishlash:** `Global\PrayerTimesWidgetSingleton_abu_y` Mutex orqali vidjet bir vaqtning o‘zida ikki marta ochilmaydi. API so‘rovlarida TLS 1.2 va 15 soniyalik timeout qo‘yilgan.
- **Minimal va qulay interfeys:** Ramkasiz shaffof oyna, `Nunito` shrifti, raqamlar siljimaydigan `Tabular` rejimi, soyali dizayn va maxsus tugma shablonlari. Asosiy va sozlamalar oynalari sudraladigan (*draggable*); oxirgi joylashuv `config.json` da saqlanadi (birinchi ochilganda ekranning o‘ng-yuqori burchagida, 20 px chekka bilan turadi).
- **Yashirin ishga tushish:** `start.vbs` konsol oynasisiz ishga tushiradi; PowerShell xatolari o‘rnatma papkasidagi `startup.log` fayliga yoziladi.

## O‘rnatish va o‘chirish

1. **O‘rnatish / yangilash:** `install.ps1` ni ishga tushiring.
   - GitHub API orqali `main` ning joriy commit SHA sini aniqlaydi, aynan shu SHA manzilidagi arxivni yuklab olib, `%USERPROFILE%\PrayerWidget` papkasiga o‘rnatadi. Mavjud o‘rnatmani almashtirishdan oldin tasdiq so‘raydi.
   - Qayta o‘rnatishda `config.json` va `.git` papkasi saqlanib qoladi, eski `cache.json` tozalanadi.
   - Ish stoli (*Desktop*) va *Startup* papkasida `Namoz.lnk` yorliqlarini yaratadi.
2. **O‘chirish:** `uninstall.ps1` jarayonni to‘xtatadi, `Namoz.lnk` (hamda eski `Namoz vaqtlari.lnk`) yorliqlarini va `%USERPROFILE%\PrayerWidget` papkasini butunlay o‘chiradi.

## Sozlamalar (`config.json`)

- **Shahar va davlat:** sozlamalar oynasida **inglizcha** kiriting (masalan: `Tashkent` / `Uzbekistan`, `Cairo` / `Egypt`). Standart qiymatlar: `Cairo` / `Egypt`.
- **`Сақлаш`** bosilganda eski `cache.json` o‘chiriladi va yangi shahar vaqtlari darhol yuklanadi.
- **Til:** `config.json` da `Lang` maydoni mavjud; hozircha o‘zbek kirill (`uz`) interfeysi qo‘shilgan.

## Fayllar tuzilmasi

| Fayl | Vazifasi |
| --- | --- |
| `widget.ps1` | Asosiy WPF vidjet, Aladhan API, kesh, sanagich va sozlamalar oynasi |
| `start.vbs` | PowerShell skriptini konsol oynasisiz ishga tushiruvchi yorliq |
| `install.ps1` | Yuklab olish, yangilash, Desktop va Startup yorliqlarini yaratish |
| `uninstall.ps1` | Vidjet va barcha yorliqlarni tozalab o‘chirish |
| `make-icon.ps1` | Tashqi dastursiz WPF `DrawingVisual` bilan `namoz.ico` (`48/64/128/256 px`) yaratish |
| `make-screenshot.ps1` | `cache.json` yoki Qohira namuna vaqtlaridan `screenshot.png` generatsiya qilish |
| `fonts/` | `Nunito.ttf` shrifti va `OFL.txt` litsenziyasi |

## Litsenziya

Loyiha `LICENSE` faylida ko‘rsatilgan litsenziya asosida tarqatiladi. Shrift: `fonts/OFL.txt`.
